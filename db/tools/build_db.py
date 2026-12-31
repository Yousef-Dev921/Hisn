#!/usr/bin/env python3
"""Build hisn-db.json from a folder of Apple advisories. No network, stdlib only.

usage: python3 -I build_db.py <advisory folder> [-o out.json] [--generated YYYY-MM-DD]

Reads a_<id>.html + list.json (and kev.json, if there), ../parts.json (relative to this file), then
../webkit-evidence.json and ../overrides.json when they exist, and from ../ioc.json which kits
the scan knows. Same input gives byte-identical output.
Advisory text is untrusted: it is only matched with regexes, never executed.
"""
import collections
import datetime
import html
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import explain  # noqa: E402

DB = os.path.dirname(HERE)
LEVELS = "1234"  # HISN_LEVELS in shared/hisn_policy.h
# `general`: a part or a compiler is off, but nothing shows that this affects the bug. It is not counted as mitigated.
STATUS = ("none", "detect", "general", "reduced", "repaired", "blocked")
SURFACES = ("web", "image", "media", "font", "message", "kernel", "driver", "sandbox",
            "service", "app", "wireless", "physical", "other")
MITS = ("WEB_JIT_OPT_OFF", "WEB_JIT_OFF", "WEB_WASM_OFF", "WEB_WEBGL_OFF", "WEB_WEBAUDIO_OFF",
        "WEB_WEBRTC_OFF", "WEB_LDM_NATIVE", "IMG_TYPE_ALLOWLIST", "IMG_VERIFY_WEBP",
        "IMG_VERIFY_DNG", "WEB_XSLT_OFF", "SCAN_IOC", "SCAN_PROC",
        "MSG_RARE_PREVIEW_OFF", "NET_TLS_LEAF",
        "WEB_PDF_OFF", "WEB_EXTRAS_OFF", "NET_BROTLI", "TEXT_GLYPHS", "WEB_ANIMATION", "WEB_HISTORY", "WEB_COLOR", "BACKUP_FILES", "BACKUP_RESTORE_OFF", "MSG_RESEND", "LOCK_USB",
        "MODEL_PREVIEW_OFF", "LOCK_SCREEN_OFF", "AIRDROP_ASK")

NOTE = ("A CVE fixed in iOS N is presumed open on earlier versions. Apple does not say when a bug was "
        "introduced, so an earlier version may not contain it.")

# CVEs that published reports name as used in these campaigns. Such a CVE counts as exploited.
# Coruna: https://cloud.google.com/blog/topics/threat-intelligence/coruna-powerful-ios-exploit-kit
# DarkSword: https://cloud.google.com/blog/topics/threat-intelligence/darksword-ios-exploit-chain
# Triangulation: https://securelist.com/operation-triangulation-the-last-hardware-mystery/111669/
CORUNA = "2021-30952 2022-48503 2023-43000 2023-43010 2024-23222 2023-32409 2023-32434 2023-41974 2023-38606 2024-23225 2024-23296"
DARKSWORD = "2025-31277 2025-43529 2026-20700 2025-14174 2025-43510 2025-43520"
TRIANGULATION = "2023-32434 2023-32435 2023-38606 2023-41990"
CAMPAIGNS = {}
for _n, _l in (("coruna", CORUNA), ("darksword", DARKSWORD), ("triangulation", TRIANGULATION)):
    for _c in _l.split():
        CAMPAIGNS.setdefault("CVE-" + _c, []).append(_n)


def scanned():
    """Campaigns that `hisnctl scan` can find: those with a path, file hash or process name of their own in ioc.json."""
    with open(os.path.join(DB, "ioc.json"), encoding="utf8") as f:
        ioc = json.load(f)
    return {e["src"] for k in ("sha256", "paths", "processes") for e in ioc[k] if not e.get("legit")}


SCANNED = scanned()

WEBP = {"CVE-2023-4863", "CVE-2023-41064"}
DNG = {"CVE-2025-43300"}
# Formats that the image allow-list rejects in the covered apps (measured on iOS 16.5).
BLOCKED_FORMATS = re.compile(r"\b(open)?exr\b|jpeg ?2000|\bjp2\b|\bpsd\b|photoshop|\bicns\b|\btga\b|targa|\bktx\b|"
                             r"\bastc\b|\bpvr\b|\bpict\b|\bsgi\b|radiance|\bpbm\b", re.I)


# Apple spells some components in two ways; the second spelling is used, so that a search finds all of them.
ALIAS = {"QuickLook": "Quick Look", "SoftwareUpdate": "Software Update", "Watch app": "Watch App", "File Provider": "FileProvider"}


# ---------------------------------------------------------------- versions
def vkey(v):
    """'16.7.10' -> (16, 7, 10, 0). Raises ValueError on anything else."""
    if not re.fullmatch(r"\d{1,3}(\.\d{1,3}){0,3}", v):
        raise ValueError("bad version %r" % (v,))
    p = [int(x) for x in v.split(".")]
    return tuple(p + [0] * (4 - len(p)))


def affected(cve, version):
    """Return open | presumed-open | fixed | unknown | absent for one db record.

    open           this major has a fix and the device is older than it
    presumed-open  only newer majors have a listed fix
    fixed          the device is at or past the fix for its major, or an older
                   major got the fix in its main line (x.0 - x.6)
    unknown        only a maintenance branch (x.7+) of an older major lists a fix
    absent         the code with the bug does not exist, or Apple keeps it switched off, up to this version
    Both "open" and "presumed-open" are presumptions: Apple does not say when a
    bug was introduced, so they mean "no fix installed", not "proven vulnerable".
    """
    d = vkey(version)
    if "absent" in cve and d <= vkey(cve["absent"]):
        return "absent"
    fix = {int(k): vkey(v) for k, v in cve["fix"].items()}
    if d[0] in fix:
        return "fixed" if d >= fix[d[0]] else "open"
    if any(m > d[0] for m in fix):
        return "presumed-open"
    if any(v[1] < 7 for v in fix.values()):
        return "fixed"
    return "unknown"


# ---------------------------------------------------------------- parsing
def strip(s):
    return re.sub(r"\s+", " ", html.unescape(re.sub(r"<[^>]+>", " ", s))).strip()


def parse_folder(d):
    titles = json.load(open(os.path.join(d, "list.json"), encoding="utf8"))
    sources, entries, missing = [], [], []
    for ident in sorted(titles):
        if not re.fullmatch(r"(HT)?\d{6}", ident):
            continue
        title = strip(titles[ident])
        m = re.search(r"\b(iOS|iPadOS) (\d+(?:\.\d+)*)(?: \(([a-z])\))?", title)
        if not m:
            continue
        ipad, ver, rsr = m.group(1) == "iPadOS", m.group(2), m.group(3)
        try:
            with open(os.path.join(d, "a_%s.html" % ident), encoding="utf8", errors="replace") as f:
                t = f.read()
        except FileNotFoundError:
            missing.append(ident)
            continue
        sources.append({"id": ident, "title": title, "ver": ver + ("(%s)" % rsr if rsr else "")})
        comp, cur, bz = None, {}, None
        # Newer pages use <h3> for the component, older ones a fully bold <p>. Bugzilla numbers can also stand in a note.
        t = re.sub(r'(?s)<div class="note[^"]*">\s*(?!<p)(.*?)</div>', r"<p>\1</p>", t)
        for tag, inner in re.findall(r"(?s)<(h[1-4]|p)\b[^>]*>(.*?)</\1>", t):
            x = strip(inner)
            if tag != "p" or re.fullmatch(r"(?s)\s*<(b|strong)\b[^>]*>.*</\1>\s*", inner):
                if "Additional recognition" in x:
                    break
                comp, cur, bz = x, {}, None
            elif x.startswith("Available for"):
                cur, bz = {}, None
            elif x.startswith("Impact:"):
                cur, bz = {"impact": x[7:].strip()}, None
            elif x.startswith("Description:"):
                cur["desc"] = x[12:].strip()
            elif re.match(r"(CVE-\d|WebKit Bugzilla)", x) and comp and cur.get("impact"):
                for tok in re.finditer(r"WebKit Bugzilla:?\s*(\d{4,7})|(CVE-\d{4}-\d{4,7})", x):
                    if tok.group(1):
                        bz = int(tok.group(1))
                    else:
                        entries.append(dict(cve=tok.group(2), comp=comp, ver=ver, rsr=rsr, ipad=ipad, src=ident,
                                            bz=bz, impact=cur["impact"], desc=cur.get("desc", "")))
    sources.sort(key=lambda s: (vkey(s["ver"].split("(")[0]), s["ver"], s["id"]))
    return sources, entries, missing


# Listed twice for one major without telling whether the first release had the whole fix, so the later one counts:
# the CVE record names only the later release (2022-46725, 2023-32437), or both.
LATER_FIX = {"CVE-2022-32929": "15", "CVE-2022-46725": "16", "CVE-2023-32437": "16", "CVE-2025-24113": "18",
             "CVE-2025-24163": "18"}

# ---------------------------------------------------------------- classification
SURFACE_RULES = [  # first match on the component name wins
    ("web", r"webkit|javascriptcore|^safari|webrtc|^angle$|web extensions|web audio|webgpu|libxslt|safe browsing|webcontentfilter"),
    ("font", r"fontparser|coretext|^icu$|textkit|uifoundation"),
    ("image", r"imageio|libwebp|webp|applejpeg|rawcamera|coregraphics|core image|colorsync|image processing|model i/o|scenekit|realitykit|libtiff|openexr|image capture|coreui|icons"),
    ("media", r"audio|coremedia|avevideo|appleavd|pro res|mediaremote|videotoolbox|corevideo|airplay|mediaexperience|av foundation|avfoundation|media session|replaykit|libflac"),
    ("message", r"^messages|imessage|imtranscoder|facetime|^mail|wallet|blastdoor|link ?presentation|identity services"),
    ("wireless", r"wi-?fi|bluetooth|baseband|cellular|telephony|airdrop|802\.1x|nearby|ultra wideband|sidecar"),
    ("kernel", r"^kernel|^xnu|^apfs$|^hfs$|^exfat$|^smb$|applemobilefileintegrity|^rtkit$|secure exclaves|^ppp$|corecrypto kernel"),
    ("driver", r"^io[a-z0-9]+|gpu|graphics driver|apple neural engine|driver|multi-touch|framebuffer|applekeystore|always-on processor|iokit|^metal$|corecapture|^agx|usb"),
    ("sandbox", r"sandbox|^tcc$|entitlement|launchservices|app protection|^privacy$"),
    ("physical", r"lock ?screen|passcode|face id|biometric|stolen device|voiceover|mobilelockdown|setup assistant|control center|^siri$|siri suggestions"),
    ("service", r"xpc|springboard|frontboard|launchd|^lib|mdnsresponder|foundation|cfnetwork|curl|heimdal|expat|sqlite|zlib|coreservices|"
                r"security|accounts|authkit|find my|cloudkit|icloud|fileprovider|storage|core|network|compression|assets|"
                r"mobile|symptom|spotlight|logging|crash|disk images|software update|accelerate|copyfile|bom|appledouble|"
                r"authentication|managed configuration|rapportd|notification|backgroundassets|devicelink|power|quick ?look|quartz|uikit|app store|time zone|dns|boringssl|file"),
    ("app", r"shortcuts|notes|photos|contacts|calendar|maps|weather|camera|books|music|game center|reminders|phone|call history|home|"
            r"accessibility|screen time|podcasts|journal|magnifier|passwords|passkeys|focus|share sheet|screenshots|store|status bar|"
            r"voice control|live captions|app intents|widget|watch|news|health|carplay|settings|clipboard|apple intelligence|arkit"),
]
SURFACE_RULES = [(s, re.compile(r, re.I)) for s, r in SURFACE_RULES]

IMPACT_RULES = [
    ("Web sandbox escape", r"break out of (the )?web content sandbox|web content sandbox"),
    ("Sandbox escape", r"(break|escape|circumvent|bypass).{0,30}sandbox|out of its sandbox"),
    # before the kernel rules: these need kernel access already and only get past a protection
    ("Security check bypass", r"bypass.{0,40}(kernel memory (mitigations|protections)|pointer authentication)"),
    ("Kernel code execution", r"kernel privileges|execute.{0,30}code in the kernel|coprocessor.{0,30}execut|execute.{0,30}coprocessor|firmware.{0,30}execut"),
    ("Kernel memory access", r"kernel (memory|state)|kernel read|write kernel"),
    ("Security check bypass", r"pointer authentication"),
    ("Code execution", r"arbitrary code|code execution|execute code"),
    ("Privilege escalation", r"elevat|(?<!with )root privileges|gain.{0,20}privileges"),
    ("Memory corruption", r"corrupt|heap corruption|memory safety|memory modification|out.of.bounds write|mapping that can be written"),
    ("Crash / denial of service", r"denial.of.service|crash|system termination|unresponsive|app termination|terminat"),
    ("Memory disclosure", r"process memory|disclos.{0,20}memory|read.{0,20}memory|leak memory|memory contents"),
    ("Cross-origin / script injection", r"cross.?(origin|site)|same origin|universal|content security policy|script"),
    ("Spoofing", r"spoof|phish|mislead|impersonat|address bar"),
    ("Lock screen / physical access", r"physical access|lock ?screen|locked (device|iphone)|passcode"),
    ("Privacy preference bypass", r"privacy preferences|bypass.{0,30}privacy|tcc"),
    ("Security check bypass", r"bypass|circumvent|gatekeeper|signature"),
    ("Network interception", r"network (traffic|position)|intercept|man-in-the-middle"),
    ("File system access", r"file system|arbitrary files|overwrite|modif\w*.{0,30}\bfiles?\b|delete files"),
    ("Data exposure", r"sensitive|(identify|enumerate).{0,40}(apps|applications)|access.{0,40}(data|information|contacts|photos|location)|leak|track|fingerprint|location|private|determine|observe|read|\bview|disclos|unencrypted|remote content"),
]
IMPACT_RULES = [(n, re.compile(r, re.I)) for n, r in IMPACT_RULES]
MEM = re.compile(r"use.after.free|out.of.bounds|type confusion|memory corruption|buffer overflow|integer overflow|"
                 r"double free|race condition|bounds check|memory (handling|management|initiali)|memory safety|input validation|correctness", re.I)
EXPLOITED = re.compile(r"exploited", re.I)


def surface_of(comp, impact):
    for s, r in SURFACE_RULES:
        if r.search(comp):
            # A lock-screen component with a bug that needs an installed app is not a physical attack.
            return "service" if s == "physical" and re.match(r"an? (malicious )?app may", impact, re.I) else s
    if re.search(r"physical access|locked device|lock screen", impact, re.I):
        return "physical"
    if re.match(r"an app may", impact, re.I):
        return "service"
    return "other"


def impact_of(impact):
    for n, r in IMPACT_RULES:
        if r.search(impact):
            return n
    return "Other"


def classify(cid, comp, impact, desc, surface, imp):
    """-> (mitigations, [level 1, level 2, ...]). The default is always none."""
    text = impact + " " + desc
    m, s = [], ["none"] * len(LEVELS)

    def up(level, status):
        for i in range(level - 1, len(LEVELS)):
            if STATUS.index(status) > STATUS.index(s[i]):
                s[i] = status

    if surface == "web":
        leak_only = imp in ("Memory disclosure", "Data exposure", "Cross-origin / script injection", "Spoofing",
                            "Security check bypass", "Privacy preference bypass", "Network interception",
                            "Web sandbox escape", "Sandbox escape", "Other")
        engine = re.search(r"webkit|javascriptcore|libxslt", comp, re.I)
        if comp.lower() == "libxslt":
            # Web pages reach libxslt only with a compiled stylesheet, and Hisn blocks all three ways to compile one.
            m.append("WEB_XSLT_OFF"); up(1, "blocked")
        elif re.search(r"webrtc", text + comp, re.I):
            m.append("WEB_WEBRTC_OFF"); up(4, "general")
        elif re.search(r"webgl|angle\b", text + " " + comp, re.I):
            m.append("WEB_WEBGL_OFF"); up(2, "general")
        elif re.search(r"web audio", text + comp, re.I):
            m.append("WEB_WEBAUDIO_OFF"); up(2, "general")
        elif engine and not leak_only and (imp in ("Code execution", "Memory corruption") or MEM.search(desc)):
            # JIT off removes the RWX region that exploits commonly use; nothing here says that this bug needs it.
            m.append("WEB_JIT_OFF"); up(3, "general")
            if re.search(r"\bjit\b|type confusion|javascriptcore", text + " " + comp, re.I):
                m.insert(0, "WEB_JIT_OPT_OFF"); up(1, "general")
            if re.search(r"webassembly|wasm", text, re.I):
                m.append("WEB_WASM_OFF")
    elif cid in WEBP:
        m += ["IMG_VERIFY_WEBP"]; up(1, "reduced")
    elif cid in DNG:
        m += ["IMG_VERIFY_DNG"]; up(1, "reduced")
    elif re.fullmatch(r"imageio|libwebp|rawcamera", comp, re.I):
        # Apple rarely names the image format. Without it, it is unknown whether the allow-list helps, so no status
        # is claimed; build() marks these records `maybe`.
        m.append("IMG_TYPE_ALLOWLIST")
        if comp.lower() == "rawcamera" or BLOCKED_FORMATS.search(text):
            up(1, "reduced")
    elif re.fullmatch(r"model i/o|realitykit|arkit", comp, re.I) and not impact.startswith("An app"):
        # iOS opens 3D models from others in Quick Look only; Hisn blocks them there. Apps that read them stay exposed.
        m.append("MODEL_PREVIEW_OFF"); up(2, "general")   # Apple does not say that a preview reaches the bug
    elif re.search(r"physical access|lock ?screen|locked device", text, re.I) and (
            re.search(r"\bsiri\b", impact, re.I) or comp.lower() in ("siri", "spotlight")):
        # Specific only where Apple names Siri, which is off then, as the way in.
        m.append("LOCK_SCREEN_OFF"); up(4, "reduced" if re.search(r"\bsiri\b", impact, re.I) else "general")
    if SCANNED & set(CAMPAIGNS.get(cid, ())):
        m += ["SCAN_IOC", "SCAN_PROC"]
        up(1, "detect")
    return m, s


# ---------------------------------------------------------------- build
def load_overrides():
    out = []
    for name in ("webkit-evidence.json", "overrides.json"):  # the manual file wins
        p = os.path.join(DB, name)
        if os.path.exists(p):
            with open(p, encoding="utf8") as f:
                out.append((name, json.load(f)))
    return out


def fix_generic(rec):
    """No writable and executable memory helps against code execution, not against a plain crash. Where the vulnerable code
    itself does not run without the JIT, the evidence says `blocked`, and that stays. Traces of a campaign in
    ioc.json can be found whatever else is known about the CVE."""
    if [x for x in rec["m"] if not x.startswith("SCAN_")] == ["WEB_JIT_OFF"] and rec["imp"].startswith("Crash") and "blocked" not in rec["s"].values():
        rec["m"].remove("WEB_JIT_OFF")
        rec["s"] = {k: "none" for k in rec["s"]}
    if any(x.startswith("SCAN_") for x in rec["m"]):
        rec["s"].update({k: "detect" for k, v in rec["s"].items() if v == "none"})


def apply_override(rec, o, name):
    """Evidence entries are always used, but low confidence or no fix commit caps them at
    `reduced`. `reduced` needs `specific`, a note on what shows that the closed path or removed technique affects this
    bug; without it the status is `general`. `repaired` is only for a CVE that a file in fixes/ corrects (test_db.py
    checks that). Manual overrides need high or medium confidence."""
    if not isinstance(o, dict) or o.get("conf") not in ("high", "medium", "low"):
        return False
    evidence = name == "webkit-evidence.json"
    if o["conf"] == "low" and not evidence:
        return False
    cap = evidence and (o["conf"] == "low" or not o.get("commit"))
    s, m = o.get("s"), o.get("m")
    if s is not None and not (isinstance(s, dict) and set(s) <= set(LEVELS) and all(v in STATUS for v in s.values())):
        print("warning: %s %s: bad status, skipped" % (name, rec["id"]), file=sys.stderr)
        return False
    if m is not None and not (isinstance(m, list) and all(x in MITS for x in m)):
        print("warning: %s %s: unknown mitigation, skipped" % (name, rec["id"]), file=sys.stderr)
        return False
    if m is not None:
        rec["m"] = list(dict.fromkeys(m + [x for x in rec["m"] if x.startswith("SCAN_")]))
    if s:
        new = {k: "reduced" if cap and s[k] in ("blocked", "repaired") else s[k] for k in sorted(s)}
        specific = o.get("specific")
        if not (isinstance(specific, str) and specific.strip()):
            new = {k: "general" if v == "reduced" else v for k, v in new.items()}
        rec["s"].update(new)
    if o.get("surface") in SURFACES:
        rec["surface"] = o["surface"]
    fix_generic(rec)
    if isinstance(o.get("why"), str):
        rec["why"] = o["why"][:240]
    if isinstance(o.get("absent"), str) and vkey(o["absent"]):
        rec["absent"] = o["absent"]
    if isinstance(o.get("aka"), str):
        rec["aka"] = o["aka"][:30]
    rec["conf"] = o["conf"]
    return True


def build(folder, generated):
    sources, entries, missing = parse_folder(folder)
    by = collections.defaultdict(list)
    for e in entries:
        e["comp"] = ALIAS.get(e["comp"], e["comp"])
        by[e["cve"]].append(e)
    cves, said = [], {}
    for cid in sorted(by, key=lambda c: tuple(int(x) for x in c.split("-")[1:])):
        es = by[cid]
        cnt = collections.Counter(e["comp"] for e in es)
        comp = min(cnt, key=lambda c: (-cnt[c], c != "RawCamera", c))  # the more exact name when both were used
        main = min((e for e in es if e["comp"] == comp), key=lambda e: (vkey(e["ver"]), e["src"]))
        said[cid] = main["impact"], main["desc"]
        fix, best, rsr = {}, {}, None
        for e in es:
            if e["rsr"]:  # a Rapid Security Response is not visible in the version number
                rsr = "%s(%s)" % (e["ver"], e["rsr"])
                continue
            k = e["ver"].split(".")[0]
            # Listed twice in one major: the earliest iPhone release counts, since Apple adds such entries to the
            # pages of releases that already had the fix. LATER_FIX names the exceptions. An iPadOS-only release counts
            # only when no iPhone release of that major has the fix.
            ver = vkey(e["ver"])
            rank = (e["ipad"], tuple(-n for n in ver) if LATER_FIX.get(cid) == k else ver)   # the lowest wins
            if k not in fix or rank < best[k]:
                fix[k], best[k] = e["ver"], rank
        if not fix:
            fix[main["ver"].split(".")[0]] = main["ver"]
        surface, imp = surface_of(comp, main["impact"]), impact_of(main["impact"])
        m, s = classify(cid, comp, main["impact"], main["desc"], surface, imp)
        rec = {"id": cid, "c": comp, "fix": {k: fix[k] for k in sorted(fix, key=int)}, "imp": imp,
               "exp": cid in CAMPAIGNS or any(EXPLOITED.search(e["impact"] + " " + e["desc"]) for e in es),
               "surface": surface, "m": m, "s": dict(zip(LEVELS, s))}
        if m == ["IMG_TYPE_ALLOWLIST"] and s[0] == "none":
            rec["maybe"] = True
        bz = [e["bz"] for e in es if e["bz"]]
        if bz:
            rec["bz"] = min(bz)
        if rsr:
            rec["rsr"] = rsr
        if cid in CAMPAIGNS:
            rec["camp"] = CAMPAIGNS[cid]
        fix_generic(rec)
        cves.append(rec)
    kev_path = os.path.join(folder, "kev.json")  # CISA Known Exploited Vulnerabilities, optional
    kev = {}
    if os.path.exists(kev_path):
        with open(kev_path, encoding="utf8") as f:
            kev = {v["cveID"] for v in json.load(f)["vulnerabilities"]}
        for r in cves:
            if r["id"] in kev:
                r["exp"] = r["kev"] = True
    parsed = {e["src"] for e in entries}
    empty = [s["id"] for s in sources if s["id"] not in parsed]
    index = {r["id"]: r for r in cves}
    with open(os.path.join(DB, "parts.json"), encoding="utf8") as f:
        parts = json.load(f)
    for name, data in load_overrides():
        n = sum(apply_override(index[c], o, name) for c, o in sorted(data.items()) if c in index)
        print("%s: %d applied of %d" % (name, n, len(data)), file=sys.stderr)
    # The facts that the explanation of a CVE is put together from. They do not change any status.
    for r in cves:
        impact, desc = said[r["id"]]
        r["part"] = explain.part_of(r["id"], r["c"], r["surface"], r["m"], parts)
        via = parts["vias"].get(r["id"], explain.via_of(impact, r["c"], r["surface"]))
        r["bug"] = parts["bugs"].get(r["id"]) or explain.bug_of(desc, impact, via == "web" and r["surface"] == "web")
        if via:
            r["via"] = via
        r["imp"] = parts["impacts"].get(r["id"]) or explain.impact_more(impact, r["imp"])
    db = {"schema": 1, "generated": generated, "note": NOTE, "sources": sources, "cves": cves}
    if missing:
        db["missing"] = missing
    if empty:
        db["empty"] = empty
    return db


def main():
    a = sys.argv[1:]
    if not a or a[0].startswith("-"):
        sys.exit(__doc__)
    out = a[a.index("-o") + 1] if "-o" in a else os.path.join(DB, "hisn-db.json")
    gen = a[a.index("--generated") + 1] if "--generated" in a else datetime.date.today().isoformat()
    db = build(a[0], gen)
    tmp = out + ".part"
    with open(tmp, "w", encoding="utf8") as f:
        # one source and one CVE per line, so that a change shows which of them it touches
        f.write(json.dumps(db, ensure_ascii=False, separators=(",", ":")).replace('},{"id":', '},\n{"id":') + "\n")
    os.replace(tmp, out)
    print("%d CVEs, %d advisories, missing: %s" % (len(db["cves"]), len(db["sources"]), db.get("missing", [])))
    print("advisories with no CVE parsed:", db.get("empty", []))


if __name__ == "__main__":
    main()

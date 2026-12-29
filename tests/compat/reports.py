#!/usr/bin/env python3
"""Reads the compatibility reports that people send (Settings > Hisn > Help Improve Hisn, or `hisnctl report`).

usage: python3 tests/compat/reports.py check [FILE]        what does this report say? Reads standard input without FILE
       python3 tests/compat/reports.py check --event FILE  the same for GitHub's description of an issue
       python3 tests/compat/reports.py warn --event FILE   the warning for an issue or comment with the private diagnostic file
       gh issue view NUMBER --json body --jq .body | python3 tests/compat/reports.py add NUMBER [--notes-read]
                                                           count the report of issue NUMBER in db/devices.json

A report is untrusted input: only known lines with known words are read, and nothing changes db/devices.json but
`add`, which a maintainer runs after reading the report. Two reports from different people without a problem confirm a
version for one processor type, and one report of a problem withdraws that. The developer's own test stays, and the
problem is shown next to it. A report with a missing file of Hisn is not counted. A confirmation belongs to the Hisn version that was tried and stays when a newer one comes. An issue with text besides the
report, in its field for problems or anywhere else, is counted only with --notes-read, after the maintainer has read it.
A report never changes the status of a CVE.
Exit codes: 0 read, 3 the report cannot be read or counted (the text says why), 2 wrong use.
"""
import json
import os
import re
import sys
import unicodedata

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
sys.path.insert(0, os.path.join(ROOT, "db", "tools"))
from make_coverage import SUPPORTED  # noqa: E402

DEVICES = os.path.join(ROOT, "db", "devices.json")
ENOUGH = 2          # reports without a problem that confirm a version
MAX_TEXT = 64 << 10
LINES = "hisn ios device jailbreak state settings unapplied works not higher missing fixes pages messages apps trouble services web-on web-off web-odd web-stopped".split()
NEEDED = "hisn ios device jailbreak state settings pages messages".split()
REASONS = {"ios", "symbols", "library", "preference"}   # why something does not work; "ios": this version does not need or have it
WHY = {"symbols": "a WebKit function was not found by name", "library": "a Hisn dylib is missing", "preference": "an iOS setting could not be changed"}
# feature of prefs/Resources/probe.html: (setting, value that turns it off, first iOS version with the switch)
OFF = {"wasm": ("web.jit", "off", "15.0"), "webgl": ("web.webgl", "0", "15.0"), "webgl2": ("web.webgl", "0", "15.0"), "webgpu": ("web.webgl", "0", "17.0"),
       "webaudio": ("web.webaudio", "0", "15.0"), "webrtc": ("web.webrtc", "0", "15.0"), "xslt": ("web.xslt", "0", "15.0"), "mathml": ("web.mathml", "0", "15.4"),
       "encoded-transform": ("web.extras", "0", "15.4"), "broadcast-channel": ("web.extras", "0", "15.4"), "offscreen-canvas": ("web.extras", "0", "15.0"),
       "suggestion-list": ("web.extras", "0", "15.0"), "speech-input": ("web.extras", "0", "15.0"), "folder-upload": ("web.extras", "0", "15.0"),
       "pdf-picture": ("media.types", "1", "16.0"), "indexeddb": ("web.native_lockdown", "1", "16.4"), "shared-worker": ("web.native_lockdown", "1", "16.0"), "webcodecs": ("web.native_lockdown", "1", "16.5")}
SEEN = {"active", "native_lockdown", "partial", "not_loaded", "rwx", "rwx_unknown", "unknown"}   # a process that shows whether Hisn works; the others only have to be opened again
EVERYWHERE = ("net.tls_leaf", "text.glyphs")   # patches that every page and app has
BUILD = {15: 19, 16: 20, 17: 21, 18: 22, 26: 23}   # iOS version: first number of its builds
REPORT = re.compile(r"^[ \t]*Hisn report (\d{1,4})[ \t]*$(.*?)^[ \t]*end[ \t]*$", re.M | re.S)
# The private diagnostic file, also quoted or listed: its first two lines, or the line with which its copy of the report starts.
# The first line alone is only a mention.
PRIVATE = re.compile(r"^\W{0,20}(?:Hisn diagnostic \d{1,4}\W*\n\W{0,20}(?:note |end lines=\d)|report Hisn report \d{1,4}\W*$)", re.M)
PRIVATE_FORM = "https://github.com/Yousef-Dev921/Hisn/security/advisories/new"
PASTED = ("it is the private diagnostic file, which must not be in a public issue. Remove it from this text, also from the "
          "earlier versions under \"edited\", and send it only through the private form: " + PRIVATE_FORM)
MARK = "<!-- hisn: private file -->"   # .github/workflows/report.yml leaves a comment that starts with it as it is
# what an issue from the compatibility form contains around the report, if nothing was typed; GitHub writes "_No response_" for an empty field
FORM = {"", "### Report", "```text", "```", "### Problems", "_No response_"}
SHORTENED = "words or lines are missing; copy the complete text again, from \"Hisn report 1\" to \"end\""


class Bad(Exception):
    pass


def vkey(v):
    return tuple((list(map(int, v.split("."))) + [0, 0])[:3])


def source(*path):
    with open(os.path.join(ROOT, *path), encoding="utf8") as f:
        return f.read()


def version_of(control):
    """The Hisn version of a control file. A revision ("1.0.0-1") is the same Hisn with newer data."""
    return re.search(r"^Version: ([\d.]+)(?:-\d+)?$", control, re.M)[1]


SUPPORT = source("shared", "hisn_support.h")
A13 = int(re.search(r"#define HISN_A13_MODEL (\d+)", SUPPORT)[1])   # the highest model number with an A12 or A13
BETA = re.search(r'#define HISN_BETA_BUILD "([^"]+)"', SUPPORT)[1]
FIXES = {key: (mitigation, int(first)) for key, mitigation, first in re.findall(r'X\(\w+,\s*"[^"]*",\s*"([^"]+)",\s*"([^"]*)",\s*(\d)', source("shared", "hisn_fixes.h"))}
VERSION = version_of(source("control"))
# (setting, value, id): with this value of the setting, the report has to say whether the protection works
PROMISED = [("web.jit", "baseline", "WEB_JIT_OPT_OFF"), ("web.jit", "off", "WEB_JIT_OFF")] + [(key, "1", m) for key, (m, _) in FIXES.items()] + \
    re.findall(r'^    \{@"([a-z._]+)",\s*\{[^}]*\},\s*@"(\w+)",\s*@"([A-Z_]+)"', source("tool", "HCore.m"), re.M)
PAGE = source("prefs", "Resources", "probe.html")
FEATURES, ORDINARY = (set(re.findall(r"(?:^  |, )'?([a-z][a-z0-9-]*)'?: (?:async )?\(\) =>", PAGE[PAGE.index("const %s = {" % name):].split("\n};")[0], re.M)) for name in ("features", "ordinary"))


def defaults(level):
    """The settings of a level, from the table in tool/HCore.m and the list of patches."""
    table = {k: re.findall(r'@"([^"]*)"', v)[level - 1] for k, v in re.findall(r'^    \{@"([a-z._]+)",\s*\{([^}]*)\}', source("tool", "HCore.m"), re.M)}
    table.update({key: "1" if level >= first else "0" for key, (_, first) in FIXES.items()})
    return table


def short(symbol):
    """The same as shortName in tool/HCore.m."""
    parts, rest = [], symbol[4:]
    while m := re.match(r"L?(\d+)", rest):
        n = int(m[1])
        parts.append(rest[m.end():m.end() + n])
        rest = rest[m.end() + n:]
    return parts[-1] if len(parts) < 2 or parts[-2] in ("WebPreferencesKey", "WebCore", "WebKit") else ".".join(parts[-2:])


def vocabulary():
    """Every word that a report can contain, by line. The answer to a report repeats only these."""
    core, verify, web = source("tool", "HCore.m"), source("tool", "HVerify.m"), FEATURES | {"none"}
    result = set(re.findall(r'@"([a-z_]+)": @"', verify)) | {"none"}
    ids = set(re.findall(r'@"([A-Z]+_[A-Z_]+)"', core)) | {m for m, _ in FIXES.values()}
    return {"settings": set(defaults(1)) | {"level", "exclude"}, "unapplied": set(defaults(1)) | {"policy", "enabled", "level", "exclude"}, "works": ids, "not": ids, "higher": ids, "fixes": set(FIXES),
            "missing": {short(n) for n in re.findall(r'"(__ZN\w+)"', source("shared", "hisn_symcache.c"))}, "trouble": set(re.findall(r'\[out addObject:@"(\w+)"\]', core)) | {"lockdown"},
            "pages": result, "messages": result, "apps": result, "web-on": web, "web-off": web, "web-odd": ORDINARY | {"none"}, "web-stopped": {"yes"},
            "state": {"on", "off", "disabled", "safe-mode", "stopped"}}


def pasted(text):
    """Is the private diagnostic file in `text`? A copy may have other spaces and line ends, and marks that do not show."""
    plain = (unicodedata.normalize("NFKC", line) for line in text.splitlines())
    return bool(PRIVATE.search("\n".join("".join(c for c in line if unicodedata.category(c) != "Cf") for line in plain)))


def warning(event):
    """What to say when a new or edited issue or comment brings the private file. "": nothing."""
    comment = event.get("comment")
    changes = event.get("changes", {})
    if event["action"] == "edited" and "body" not in changes:   # a new title: the text is as it was
        return ""
    old = changes.get("body", {}).get("from") or ""
    if pasted(old) or not pasted((comment or event["issue"])["body"] or ""):
        return ""
    where = ("**Delete [this comment](%s).** It holds the private diagnostic file, which must not be public. Editing is not enough: earlier "
             "versions stay under \"edited\"." % comment["html_url"]) if comment else (
             "**Remove the private diagnostic file from this issue.** It must not be public. Also delete the earlier versions under \"edited\".")
    return "%s\n%s Then send the file only through the private form: %s\n" % (MARK, where, PRIVATE_FORM)


def parse(text):
    """{line name: [words]} of the first report in `text`."""
    if pasted(text):
        raise Bad(PASTED)
    if len(text) > MAX_TEXT:
        raise Bad("the text is too long")
    found = REPORT.search(text.replace("\r", ""))
    if not found:
        raise Bad("the text contains no complete report. A report starts with \"Hisn report 1\" and ends with \"end\"")
    if found[1] != "1":
        raise Bad("unknown report version; update your copy of the project")
    r = {}
    for line in filter(None, (l.strip() for l in found[2].split("\n"))):
        if not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9 ._,=/+-]{0,1999}", line):
            raise Bad("a line contains invalid characters")
        name, *words = line.split()
        if name not in LINES or name in r or not words:
            raise Bad("a line is unknown, empty or duplicated")
        r[name] = words
    missing = [n for n in NEEDED if n not in r]
    if missing:
        raise Bad("lines are missing: " + ", ".join(missing))
    form = {"hisn": (r"\d+(\.\d+){1,2}",), "ios": (r"\d\d(\.\d+){1,2}", r"\d\d[A-Z]\d{1,6}[a-z]?"), "device": (r"(iPhone|iPad|iPod)\d\d?,\d\d?", r"arm64e?"),
            "jailbreak": (r"Dopamine=[0-9.]{1,32}|other",)}   # what jailbreak() in tool/HVerify.m writes
    for name, want in form.items():
        if len(r[name]) != len(want) or not all(re.fullmatch(p, w) for p, w in zip(want, r[name])):
            raise Bad("the line \"%s\" has an invalid format" % name)
    # as stateWord() in tool/HVerify.m writes it: only the crash guard names a place
    if not re.fullmatch(r"on|off|disabled|safe-mode|stopped( Hisn(Web|Media|Fix)\.dylib\+0x[0-9a-f]{1,8})?", " ".join(r["state"])):
        raise Bad("the line \"state\" has an invalid format")
    valued = {"settings", "not", "higher", "fixes", "pages", "messages", "apps"}   # their words are name=value
    for name, known in vocabulary().items():
        if any((w.split("=")[0] if name in valued else w) not in known for w in r.get(name, [])[:1 if name == "state" else None]):
            raise Bad("the line \"%s\" has an unknown word; update your copy of the project" % name)
    value = {"settings": lambda k, v: v in {"level": ("1", "2", "3", "4"), "web.jit": ("full", "baseline", "off")}.get(k, ("0", "1")) if k != "exclude" else re.fullmatch(r"[1-9]\d?", v),
             "not": lambda k, v: v in REASONS, "higher": lambda k, v: v in REASONS, "fixes": lambda k, v: re.fullmatch(r"\d{1,6}/\d{1,6}/\d{1,6}", v),
             "services": lambda k, v: k == "old" and re.fullmatch(r"[1-9]\d{0,5}", v)}
    for name in ("settings", "not", "higher", "fixes", "pages", "messages", "apps", "services"):
        words = r.get(name, [])
        if name in ("pages", "messages") and words == ["none"]:
            words = []
        good, found = value.get(name, lambda k, v: re.fullmatch(r"[1-9]\d{0,5}", v)), dict(w.split("=", 1) for w in words if "=" in w)
        if len(found) != len(words) or not all(v and good(k, v) for k, v in found.items()):
            raise Bad("the line \"%s\" has an invalid format" % name)
        r[name] = found
    if "level" not in r["settings"]:
        raise Bad("the level is missing")
    r["policy"] = {**defaults(int(r["settings"]["level"])), **r["settings"]}
    r["processes"] = {k: r[k] for k in ("pages", "messages", "apps")}
    believable(r)
    r["notes"] = noted(text)
    return r


def generation(r):
    """The number of the model: 14 for iPhone14,7."""
    return int(re.search(r"\d+", r["device"][0])[0])


def believable(r):
    """Rejects combinations that no device can have."""
    model, cpu, ios = r["device"][0], r["device"][1], vkey(r["ios"][0])
    if (generation(r) >= {"iPhone": 11, "iPad": 8, "iPod": 99}[re.match("[A-Za-z]+", model)[0]]) != (cpu == "arm64e") or (cpu == "arm64" and not model.startswith("iPad") and ios >= (17,)):
        raise Bad("device, processor and iOS version do not match")
    if BUILD.get(ios[0], int(r["ios"][1][:2])) != int(r["ios"][1][:2]):
        raise Bad("iOS version and build do not match")
    if vkey(r["hisn"][0]) > vkey(VERSION):
        raise Bad("it comes from a newer Hisn (%s) than this copy of the project (%s)" % (r["hisn"][0], VERSION))
    twice = [n for n in ("works", "web-on", "web-off", "web-odd") if len(set(r.get(n, []))) != len(r.get(n, []))]
    works = set(r.get("works", []))
    if twice or works & (set(r["not"]) | set(r["higher"])) or (set(r.get("web-on", [])) & set(r.get("web-off", []))) - {"none"}:
        raise Bad("it contains contradicting lines")


def uncounted(r):
    """Why a report cannot confirm a version, regardless of its result. None: it can."""
    if "library" in {*r["not"].values(), *r["higher"].values()}:   # a broken installation says nothing about this iOS version
        return "A file of Hisn is missing on this device, so the report cannot be counted. Reinstall Hisn and create the report again."
    ios, old = vkey(r["ios"][0]), generation(r) <= A13
    who = next((who for lo, hi, who in SUPPORTED if vkey(lo) <= ios <= vkey(hi)), None)
    if not (who == "all" or (who and old and (who == "up to A13" or r["device"][1] == "arm64e"))):
        return "Hisn does not support this iOS version on this device, so the report cannot confirm it. The results below are still useful."
    if re.fullmatch(BETA, r["ios"][1]):
        return "This is an iOS beta, so the report cannot confirm the release version."
    return None


def noted(text):
    """Does the issue say anything beside the report? People also type a problem above or below it, or change a heading."""
    return any(line.strip() not in FORM for line in REPORT.sub("", text.replace("\r", ""), count=1).split("\n"))


def shortened(r):
    """Is a line missing that Hisn always writes? Can only be checked for the current version of Hisn."""
    if r["hisn"][0] != VERSION or r["state"][0] != "on":
        return False
    said, web = set(r.get("works", [])) | set(r["not"]), set(r.get("web-on", [])) | set(r.get("web-off", []))
    return any(r["policy"][key] == value and m not in said and key not in lacking(r) for key, value, m in PROMISED) or \
        (bool(web) and "web-stopped" not in r and (web - {"none"} != FEATURES or "web-odd" not in r))


def lacking(r):
    """Settings that do not exist in this iOS version."""
    # If iOS has the switch but refused it, the report also has AIRDROP_ASK under "not".
    return ["airdrop.ask"] if "airdrop.ask" in r.get("unapplied", []) and "AIRDROP_ASK" not in {*r.get("works", []), *r["not"]} else []


def nowhere(r):
    """Patches that were not active in any running process when the report was made."""
    return sorted(k for k, (m, _) in FIXES.items() if m in r.get("works", []) and int(r["fixes"].get(k, "0/0/0").split("/")[0]) == 0)


def problems(r):
    """What does not work. The sentences contain only words from this file or known words of the report."""
    ios, p, out, on = r["ios"][0], r["policy"], [], r["state"][0] == "on"
    for m, why in sorted(r["not"].items()):
        if why != "ios":
            out.append("`%s` is not active: %s" % (m, WHY.get(why, "reason unknown")))
    for m, why in sorted(r["higher"].items()):
        out.append("`%s`, used at a higher level, would not work: %s" % (m, WHY.get(why, "reason unknown")))
    for key in sorted({"web.native_lockdown", "lock.screen", "airdrop.ask"} & set(r.get("unapplied", [])) - set(lacking(r))):
        out.append("`%s` could not be set" % key)
    for key, n in sorted(r["fixes"].items()):
        if int(n.split("/")[2]):
            out.append("the patch `%s` could not be installed in its library" % key)
    if on and SEEN & set(r["processes"]["pages"]):
        out += ["the patch `%s` is not active in any process" % k for k in nowhere(r) if k in EVERYWHERE]
    for t in r.get("trouble", []):
        out.append("failed component: `%s`" % t)
    for kind, n in r["processes"].items():
        for result in sorted(set(n) & {"not_loaded", "rwx", "unknown", "rwx_unknown"}):
            out.append("%s with the result `%s`" % (kind, result))
    for name in r.get("web-on", []) if on else []:
        key, value, since = OFF.get(name, (None, None, "0"))
        if key and p.get(key) == value and vkey(ios) >= vkey(since):
            out.append("the web feature `%s` is still available, although `%s` turns it off" % (name, key))
    out += ["web feature test: `%s` does not work" % n for n in r.get("web-odd", []) if n != "none"] if on else []
    if "web-stopped" in r and on:
        out.append("the test page crashed or was closed before it finished")
    if r["state"][0] == "stopped":
        out.append("Hisn turned itself off after repeated crashes at startup" + (" at `%s`" % r["state"][1] if len(r["state"]) > 1 else ""))
    return out


def gaps(r):
    """What is missing for the report to confirm a version."""
    out, state = [SHORTENED] if shortened(r) else [], r["state"][0]
    if state not in ("on", "stopped"):
        out.append("Hisn was not on (`%s`)" % state)
    weakest, strongest = defaults(1), defaults(4)
    weaker = sorted(k for k, v in weakest.items() if r["policy"][k] != v and (v == strongest[k] or r["policy"][k] == "full"))
    if weaker:
        out.append("some settings are weaker than level 1: " + ", ".join("`%s`" % k for k in weaker))
    if set(r.get("unapplied", [])) - {"web.native_lockdown", "lock.screen", "airdrop.ask"}:
        out.append("the last settings change was not applied yet; wait a moment and create the report again")
    for kind, app in (("pages", "a website in Safari"), ("messages", "Messages")):
        if state != "stopped" and not SEEN & set(r["processes"][kind]):
            out.append("close and reopen %s, then create the report again" % app)
    if "web-on" not in r and "web-off" not in r and "web-stopped" not in r:
        out.append("the web feature test is missing; it is only part of the report from Settings")
    if r["services"]:
        out.append("some services still use old settings; reboot userspace first")
    return out


def load():
    with open(DEVICES, encoding="utf8") as f:
        return json.load(f)


def cell(devices, r):
    """The line of this version and processor with the newest Hisn."""
    return max((d for d in devices["devices"] if d["ios"] == r["ios"][0] and d["cpu"] == r["device"][1]), key=lambda d: vkey(d["hisn"]), default=None)


def confirmed(devices, ios=None, cpu=None):
    return [d for d in devices["devices"] if d["confirmed"] and ios in (None, d["ios"]) and cpu in (None, d["cpu"])]


def describe(r, devices):
    bad, open_, known = problems(r), gaps(r), cell(devices, r)
    w = ["**iOS %s (%s), %s, %s** with Hisn %s at level %s" % (*r["ios"], *r["device"], r["hisn"][0], r["policy"]["level"]), ""]
    w.append("Problems:" if bad else "No problems found in the report itself." if r["notes"] else "No problems found.")
    w += ["- " + b for b in bad]
    if open_:
        w += ["", "Missing for a complete report:"] + ["- " + g for g in open_]
    idle = [k for k in nowhere(r) if k not in EVERYWHERE] if r["state"][0] == "on" else []
    if idle:
        w += ["", "Not tested, because the process was not running: " + ", ".join("`%s`" % k for k in idle)]
    if lacking(r):
        w += ["", "This iOS version has no switch for " + ", ".join("`%s`" % k for k in lacking(r)) + ", so these settings have no effect."]
    if r.get("missing"):
        w += ["", "WebKit functions not found by name (some of these are expected): " + ", ".join("`%s`" % m for m in r["missing"])]
    if r["notes"]:
        w += ["", "The issue has text besides the report; only the first report in it is read. A maintainer reads the text before the report is counted."]
    if uncounted(r):
        w += ["", uncounted(r)]
    elif vkey(r["hisn"][0]) < vkey(VERSION):
        w += ["", "This report is from an older Hisn. Only reports of Hisn %s can confirm a version; after an update, send a new report." % VERSION]
    elif known and known["problems"] and known["hisn"] == r["hisn"][0]:
        if known["confirmed"]:   # only the developer's test stays with a problem
            w += ["", "The developer's test confirms this version with Hisn %s, and a problem is recorded for it." % known["hisn"]]
        else:
            w += ["", "A problem is recorded for this version and processor with Hisn %s, so reports cannot confirm it." % known["hisn"]]
    elif known and known["confirmed"] and known["hisn"] == r["hisn"][0]:
        w += ["", "This version is already confirmed on %s with Hisn %s." % (", ".join(known["models"]), known["hisn"])]
    elif known and known["hisn"] == r["hisn"][0]:
        w += ["", "Reports without problems for this version and processor with Hisn %s: %d of %d." % (known["hisn"], known["works"], ENOUGH)]
    else:
        w += ["", "First report for this version and processor with Hisn %s." % r["hisn"][0]]
    return "\n".join(w) + "\n"


def add(devices, r, number, notes_read=False):
    """Counts one report. The same issue counts once."""
    if any(number in d["from"] for d in devices["devices"]):
        raise Bad("issue %d is already counted" % number)
    if uncounted(r):
        raise Bad(uncounted(r).rstrip("."))
    bad, open_ = problems(r), gaps(r)
    # A problem counts even if something else is missing in the report, but not while Hisn was off.
    if open_ and (not bad or r["state"][0] not in ("on", "stopped")):
        raise Bad("the report is not complete: " + "; ".join(open_))
    if r["notes"] and not notes_read:
        raise Bad("the issue has text besides the report; read it first (see CONTRIBUTING.md), then add --notes-read")
    d = cell(devices, r)
    # An older confirmation stays as it is, and a newer Hisn gets a line of its own.
    if not d or (d["confirmed"] and vkey(r["hisn"][0]) > vkey(d["hisn"])):
        d = {"ios": r["ios"][0], "build": r["ios"][1], "cpu": r["device"][1], "models": [], "hisn": r["hisn"][0], "levels": [], "works": 0, "confirmed": False, "problems": [], "from": []}
        devices["devices"].append(d)
    if vkey(r["hisn"][0]) < vkey(d["hisn"]):
        raise Bad("the report is about an older Hisn than the one already counted (%s)" % d["hisn"])
    if vkey(r["hisn"][0]) > vkey(d["hisn"]):   # what an older Hisn did says nothing about this one
        d.update(hisn=r["hisn"][0], models=[], levels=[], works=0, problems=[])
    d["build"] = " ".join(sorted(set(d["build"].split()) | {r["ios"][1]}))   # one version can have several, by device
    d["from"].append(number)
    if bad:
        d["problems"] = sorted(set(d["problems"]) | set(bad))
    else:
        d["works"] += 1
        d["models"] = sorted(set(d["models"]) | {r["device"][0]})
        d["levels"] = sorted(set(d["levels"]) | {int(r["policy"]["level"])})
    if lacking(r):
        d["lacks"] = lacking(r)   # in every report from this version
    # Only what was tried with this version of Hisn confirms it. The developer's own test stays when a person reports a problem.
    # Late reports of an older Hisn can withdraw its confirmation, but not make a new one.
    d["confirmed"] = (vkey(d["hisn"]) == vkey(VERSION) or d["confirmed"]) and (d.get("developer") == d["hisn"] or (not d["problems"] and d["works"] >= ENOUGH))
    devices["devices"].sort(key=lambda x: (vkey(x["ios"]), x["build"], x["cpu"], vkey(x["hisn"])))
    return d


def dump(devices):
    rows = ",\n".join("  " + json.dumps(d, ensure_ascii=False) for d in devices["devices"])
    return '{\n "schema": 1,\n "devices": [\n%s\n ]\n}\n' % rows


def text_of(args):
    if args[:1] == ["--event"]:
        with open(args[1], encoding="utf8") as f:
            return json.load(f)["issue"]["body"] or ""
    if args:
        with open(args[0], encoding="utf8", errors="replace") as f:
            return f.read(MAX_TEXT + 1)
    return sys.stdin.read(MAX_TEXT + 1)


def main(args):
    try:
        if args[:1] == ["check"]:
            text = text_of(args[1:])
            if args[1:2] == ["--event"] and pasted(text):   # pasted.yml answers this, in a comment that stays
                return 0
            print(describe(parse(text), load()), end="")
        elif args[:2] == ["warn", "--event"] and len(args) == 3:
            with open(args[2], encoding="utf8") as f:
                print(warning(json.load(f)), end="")
        elif args[:1] == ["add"] and len(rest := [a for a in args[1:] if a != "--notes-read"]) in (1, 2) and rest[0].isdigit():
            devices = load()
            d = add(devices, parse(text_of(rest[1:])), int(rest[0]), "--notes-read" in args)
            with open(DEVICES, "w", encoding="utf8") as f:
                f.write(dump(devices))
            print("iOS %s on %s: %d without a problem, confirmed: %s" % (d["ios"], d["cpu"], d["works"], "yes" if d["confirmed"] else "no"))
            if d["confirmed"] and len(d["from"]) > 1:
                print("Are these issues from different people? " + ", ".join("#%d" % n for n in d["from"]))
            print("Now run: python3 db/tools/make_coverage.py")
        else:
            print(__doc__)
            return 2
    except Bad as e:
        print("This report cannot be %s: %s." % ("counted" if args[:1] == ["add"] else "read", e))
        return 3
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))

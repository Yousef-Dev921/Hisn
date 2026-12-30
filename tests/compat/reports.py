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
`check` also says what to do about each problem. Reports with the line "blocked" (builds after the 1.0.2 release) can have something to
look at before they are counted, which `add` takes only with --notes-read. Older reports are read as before.
Exit codes: 0 read, 3 the report cannot be read or counted (the text says why), 2 wrong use.
"""
import json
import os
import re
import sys
import unicodedata

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
sys.path.insert(0, os.path.join(ROOT, "db", "tools"))
sys.path.append(os.path.join(ROOT, "tests", "compat"))   # python3 -I does not add the folder of the script
from make_coverage import SUPPORTED  # noqa: E402
from firmware import NAMES, PROTECTION, needed  # noqa: E402

DEVICES = os.path.join(ROOT, "db", "devices.json")
ENOUGH = 2          # reports without a problem that confirm a version
MAX_TEXT = 64 << 10
LINES = "hisn ios device jailbreak state settings unapplied works not higher missing fixes fix-not-loaded services-without-fix pages messages apps trouble blocked services web-on web-off web-odd web-stopped".split()
OLD_FORM = "1.0.2"   # the last Hisn whose reports can lack the line "blocked"
KINDS = {"pages": "web pages", "messages": "messaging", "apps": "other apps"}   # the lines that count processes
REPORTED = ("rwx", "settings-mismatch", "every-web-font-refused", "no-image-hook")   # words of "trouble" that are no failed part of a state text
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
SERVICES = {"apsd", "nsurlsessiond"}   # the only services that a report can name (tool/HVerify.m)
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
CORE = source("tool", "HCore.m")
# patch: (the name of its file in fixes/, the only program with the bug or "")
PATCHES = {key: (name, program) for name, key, program in re.findall(r'X\(\w+,\s*"([^"]*)",\s*"([^"]+)",.*"([^"]*)"\)', source("shared", "hisn_fixes.h"))}
# patches that refuse as part of their normal work, or whose count is no sign that something failed
INTENDED = {"web.color", "web.history", "media.models", "backup.restore"}
UNSAID = {"msg.resend", "lock.usb"}   # their refusals are not in a public report (tool/HCore.m): they would tell of an attack
FOLLOWS = "nothing of its own: "      # the next step of a finding that another one, or a line above the problems, explains
SWITCHES = ("web.webgl", "web.webaudio", "web.webrtc", "web.mathml", "web.extras")   # the settings of the part "features" of HisnWeb
# the settings that iOS can refuse, and where Hisn sets them
SETTERS = {"lock.screen": "tool/HLockScreen.m", "airdrop.ask": "tool/HAirDrop.m", "web.native_lockdown": "tool/HPolicy.m"}
# (setting, value, id): with this value of the setting, the report has to say whether the protection works
PROMISED = [("web.jit", "baseline", "WEB_JIT_OPT_OFF"), ("web.jit", "off", "WEB_JIT_OFF")] + [(key, "1", m) for key, (m, _) in FIXES.items()] + \
    re.findall(r'^    \{@"([a-z._]+)",\s*\{[^}]*\},\s*@"(\w+)",\s*@"([A-Z_]+)"', CORE, re.M)
PAGE = source("prefs", "Resources", "probe.html")
FEATURES, ORDINARY = (set(re.findall(r"(?:^  |, )'?([a-z][a-z0-9-]*)'?: (?:async )?\(\) =>", PAGE[PAGE.index("const %s = {" % name):].split("\n};")[0], re.M)) for name in ("features", "ordinary"))


def defaults(level):
    """The settings of a level, from the table in tool/HCore.m and the list of patches."""
    table = {k: re.findall(r'@"([^"]*)"', v)[level - 1] for k, v in re.findall(r'^    \{@"([a-z._]+)",\s*\{([^}]*)\}', CORE, re.M)}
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


def hooked(name):
    """Is the patch of fixes/fix_NAME.c made only of C hooks? Those are the ones that the hooking library can refuse."""
    text = source("fixes", "fix_%s.c" % name)
    return "MSHookFunction" in text and not re.search(r"method_setImplementation|class_replaceMethod", text)


HOOKED = {key for key, (name, _) in PATCHES.items() if hooked(name)}
# the parts of a state text, the protections that are not in effect when one failed
PARTS = {"xslt": ("WEB_XSLT_OFF",), "iokit": ("WEB_SANDBOX_IOKIT",), "pdf": ("WEB_PDF_OFF",), "shared": ("WEB_LDM_NATIVE",), "fonts": ("WEB_LDM_NATIVE",), "extras": ("WEB_EXTRAS_OFF",),
         "types": ("IMG_TYPE_ALLOWLIST",), "hooks": ("IMG_VERIFY_DNG", "IMG_VERIFY_WEBP"), "msg": ("MSG_RARE_PREVIEW_OFF",), "rwx": ("WEB_JIT_OFF", "WEB_WASM_OFF")}
FULL = {short(n): n for n in NAMES}
# The WebKit functions that HFunctionsIn does not ask for: without one of them, no protection is reported as missing.
ASKED = " ".join(re.findall(r'@"([^"]+)"', CORE[CORE.index("HLib HFunctionsIn("):CORE.index("*HMitigationStates(NSDictionary *p,")])).split()
UNASKED = {short(n) for n in NAMES if not any(a in n for a in ASKED)}


def vocabulary():
    """Every word that a report can contain, by line. The answer to a report repeats only these."""
    core, verify, web = CORE, source("tool", "HVerify.m"), FEATURES | {"none"}
    result = set(re.findall(r'@"([a-z_]+)": @"', verify)) | {"none"}
    ids = set(re.findall(r'@"([A-Z]+_[A-Z_]+)"', core)) | {m for m, _ in FIXES.values()}
    trouble = set(re.findall(r'\[out addObject:@"(\w+)"\]', core)) | {"lockdown", *REPORTED}
    return {"settings": set(defaults(1)) | {"level", "exclude"}, "unapplied": set(defaults(1)) | {"policy", "enabled", "level", "exclude"}, "works": ids, "not": ids, "higher": ids, "fixes": set(FIXES),
            "missing": set(FULL), "trouble": trouble | {"%s.%s" % (kind, word) for kind in KINDS for word in trouble},
            "fix-not-loaded": {k for k, (_, program) in PATCHES.items() if program}, "blocked": {"none", *FIXES} - UNSAID | {"pictures." + kind for kind in KINDS},
            "pages": result, "messages": result, "apps": result, "web-on": web, "web-off": web, "web-odd": ORDINARY | {"none"}, "web-stopped": {"yes"}, "services-without-fix": SERVICES,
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
    valued = {"settings", "not", "higher", "fixes", "pages", "messages", "apps", "blocked"}   # their words are name=value
    for name, known in vocabulary().items():
        if any((w.split("=")[0] if name in valued else w) not in known for w in r.get(name, [])[:1 if name == "state" else None]):
            raise Bad("the line \"%s\" has an unknown word; update your copy of the project" % name)
    value = {"settings": lambda k, v: v in {"level": ("1", "2", "3", "4"), "web.jit": ("full", "baseline", "off")}.get(k, ("0", "1")) if k != "exclude" else re.fullmatch(r"[1-9]\d?", v),
             "not": lambda k, v: v in REASONS, "higher": lambda k, v: v in REASONS, "fixes": lambda k, v: re.fullmatch(r"\d{1,6}/\d{1,6}/\d{1,6}", v),
             "services": lambda k, v: k == "old" and re.fullmatch(r"[1-9]\d{0,5}", v)}
    for name in ("settings", "not", "higher", "fixes", "pages", "messages", "apps", "services", "blocked"):
        if name == "blocked" and name not in r:   # that the line is there says which form the report has
            continue
        words = r.get(name, [])
        if name in ("pages", "messages", "blocked") and words == ["none"]:
            words = []
        good, found = value.get(name, lambda k, v: re.fullmatch(r"[1-9]\d{0,5}", v)), dict(w.split("=", 1) for w in words if "=" in w)
        if len(found) != len(words) or "none" in found or not all(v and good(k, v) for k, v in found.items()):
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
    twice = [n for n in ("works", "fix-not-loaded", "services-without-fix", "web-on", "web-off", "web-odd") if len(set(r.get(n, []))) != len(r.get(n, []))]
    works = set(r.get("works", []))
    if twice or works & (set(r["not"]) | set(r["higher"])) or set(r["not"]) & set(r["higher"]) or (set(r.get("web-on", [])) & set(r.get("web-off", []))) - {"none"}:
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
    """Is a line missing that Hisn always writes? Except for "blocked", only the current version of Hisn can be checked."""
    # these come only from a Hisn that always writes "blocked"
    if "blocked" not in r and (vkey(r["hisn"][0]) > vkey(OLD_FORM) or "fix-not-loaded" in r or "services-without-fix" in r or any("." in t for t in r.get("trouble", []))):
        return True
    if r["hisn"][0] != VERSION or r["state"][0] != "on":
        return False
    said, web = set(r.get("works", [])) | set(r["not"]), set(r.get("web-on", [])) | set(r.get("web-off", []))
    return any(r["policy"][key] == value and m not in said and key not in lacking(r) for key, value, m in PROMISED) or \
        (bool(web) and "web-stopped" not in r and (web - {"none"} != FEATURES or "web-odd" not in r))


def lacking(r):
    """Settings that do not exist in this iOS version."""
    # If iOS has the switch but refused it, the report also has AIRDROP_ASK under "not".
    return ["airdrop.ask"] if "airdrop.ask" in r.get("unapplied", []) and "AIRDROP_ASK" not in {*r.get("works", []), *r["not"]} else []


def counts(r, key):
    """(covered, waiting, failed) of a patch in the line "fixes"."""
    return tuple(int(n) for n in r["fixes"].get(key, "0/0/0").split("/"))


def uninspected(r):
    """Could not one process be inspected? Then the report says nothing about the patches."""
    return set().union(*r["processes"].values()) == {"unknown"}


def nowhere(r):
    """Patches that were not active in any running process when the report was made."""
    return sorted(k for k, (m, _) in FIXES.items() if m in r.get("works", []) and not counts(r, k)[0])


def setting(name):
    """The setting that a WebKit function serves, as tests/compat/firmware.py names it."""
    return next((p for key, p in PROTECTION.items() if key in FULL[name]), "web.*")


def wanted(r, name):
    """Does this iOS version need the WebKit function?"""
    return needed(setting(name), FULL[name], r["ios"][0])


def all_missing(r):
    return set(r.get("missing", [])) == set(FULL)


def firmware(rows, more="", what="the `%s` rows"):
    return "run firmware.py%s on this build (commands below) and read %s" % (more, what % rows)


def library_row(key):
    return firmware(key, what="the `library` row of `%s`")


def private(what):
    return "ask for %s through the private form of SECURITY.md, never in the issue" % what


def patch_file(key):
    return "fixes/fix_%s.c" % PATCHES[key][0]


def dylib(m):
    """The file of Hisn that a protection lives in."""
    return "HisnFix" if m in {mitigation for mitigation, _ in FIXES.values()} else "HisnMedia" if m.startswith(("IMG_", "MSG_")) else "HisnWeb"


def reasons(r):
    return {**r["higher"], **r["not"]}


def mitigation_of(setting_key):
    """The protection that a web setting stands for. web.mathml has none."""
    return "WEB_WASM_OFF" if setting_key == "web.jit" else next((i for key, _, i in PROMISED if key == setting_key and i.startswith("WEB_")), None)


def gone_for(r, key):
    """The missing WebKit functions that the setting needs: its own, and for a web switch those that every switch needs."""
    both = (key, "web.*") if key in (*SWITCHES, "web.native_lockdown") else (key,)
    return [m for m in r.get("missing", []) if wanted(r, m) and setting(m) in both and m != "isFontBinaryAllowed"]


def names_of(r, key, feature):
    """The missing WebKit functions without which `key` cannot turn off this feature of the test page."""
    # the rest of Lockdown Mode, XSLT and PDF need no such function
    return gone_for(r, key) if key in SWITCHES or feature == "shared-worker" else []


def gone_switches(r):
    """The missing WebKit functions that make the part "features" of HisnWeb fail."""
    # a missing rarely used feature (web.extras) only lowers a number there
    return [m for m in r.get("missing", []) if wanted(r, m) and (setting(m) == "web.*" or (setting(m) in SWITCHES and setting(m) != "web.extras" and r["policy"][setting(m)] == "0"))]


def said_gone(r):
    """Is a web switch already named as not active, or not set, because a function is missing?"""
    other = {"WEB_EXTRAS_OFF", *(mitigation for mitigation, _ in FIXES.values())}   # they cannot make "features" fail
    return any(why == "symbols" and m.startswith("WEB_") and m not in other for m, why in r["not"].items())


def named(names):
    return ", ".join("`%s`" % m for m in names)


def by_name(r, names, file="web/HisnWeb.c"):
    """(next step, files) when WebKit functions that a setting needs were not found."""
    rows = " and ".join(sorted({"`%s`" % setting(m) for m in names}))
    return ("%s %s not found by name: run firmware.py on this build (commands below) and read the %s rows; it prints the closest name" % (named(names), "was" if len(names) == 1 else "were", rows),
            ("shared/hisn_symcache.c", file))


def mitigation_step(r, m, why):
    """(next step, files) for a protection that is not active."""
    key = next((key for key, _, i in PROMISED if i == m), "web.*")
    if why == "library":
        lib = dylib(m)
        first = min(i for i, w in reasons(r).items() if w == "library" and dylib(i) == lib)
        if m != first:
            return FOLLOWS + "the same missing file, `%s.dylib`" % lib, ()
        return "ask to reinstall Hisn (`%s.dylib` is missing) and to send a new report" % lib, ()
    if why == "preference":
        return setting_step(r, key)
    if all_missing(r):
        return FOLLOWS + "all WebKit functions are missing", ()
    if m.startswith("BACKUP_"):
        return firmware("backup.*", " with --programs"), ("tool/HSymbols.m",)
    file = patch_file(key) if key in PATCHES else "web/HisnWeb.c"
    if gone_for(r, key):
        return by_name(r, gone_for(r, key), file)
    return firmware(key) + "; it prints the closest name. If every name is found, only a device with this build can tell", ("shared/hisn_symcache.c", file)


def setting_step(r, key):
    zero = ". The 0 in `settings` is not the person's choice: Hisn writes it when iOS refuses" if key in SETTERS and r["policy"].get(key) == "0" else ""
    return (firmware(key) + "; " + private("the output of `sudo hisnctl apply`") + "; it applies the settings again and prints the failing step" + zero,
            (SETTERS[key],) if key in SETTERS else ())


def trouble_step(r, kind, word):
    """(next step, files) for a word of the line "trouble". kind: "" in an old report."""
    rows = {"extras": "web.extras", "shared": "web.native_lockdown", "fonts": "web.native_lockdown", "pdf": "media.types", "iokit": "web.sandbox", "xslt": "web.xslt",
            "types": "media.types", "hooks": "media.verify", "no-image-hook": "media.verify", "msg": "msg.rare_previews", "rwx": "web.jit", "every-web-font-refused": "web.native_lockdown"}
    library = {"pages": "web/HisnWeb.c", "messages": "media/HisnMedia.c", "apps": "media/HisnMedia.c"}
    troubles = r.get("trouble", [])
    if word == "policy":
        return private("the output of `sudo hisnctl verify`"), ("shared/hisn_policy.c",)
    if word == "lockdown":
        return private("the output of `sudo hisnctl apply`"), ("tool/HPolicy.m",)
    if word == "settings-mismatch":
        return (private("the output of `sudo hisnctl verify`") + ", and compare its state text with HStateProblem",
                ("tool/HCore.m", *([library[kind]] if kind else ["web/HisnWeb.c", "media/HisnMedia.c"])))
    if word in ("features", "shared", "every-web-font-refused") and all_missing(r):
        return FOLLOWS + "all WebKit functions are missing", ()
    # the one function without which this part fails, or without which no web font is made
    name = {"shared": "sharedWorkerEnabledKey", "every-web-font-refused": "isFontBinaryAllowed"}.get(word)
    if name in r.get("missing", []) and wanted(r, name):
        if word == "shared" and "shared-worker" in r.get("web-on", []) and web_off(r, "shared-worker"):   # the web feature says it
            return FOLLOWS + "it follows from `%s`, not found by name" % name, ()
        return by_name(r, [name])
    if word == "features":
        names = gone_switches(r)
        if said_gone(r):
            return FOLLOWS + "it follows from the WebKit function that was not found", ()
        if names and all(any(web_off(r, n) == setting(m) for n in r.get("web-on", [])) for m in names):   # the web feature says it
            return FOLLOWS + "it follows from " + named(names) + ", not found by name", ()
        if names:
            return by_name(r, names)
        return ("the WebKit functions that it needs were found, but the web process did not use them (the file or a hook was refused), which only a device can show",
                ("web/HisnWeb.c", "shared/hisn_symcache.c"))
    file = "shared/hisn_imageio.c" if word in ("types", "hooks", "no-image-hook") else "media/HisnMedia.c" if word == "msg" else "web/HisnWeb.c"
    if word == "hooks":
        first = ". Not even the first, `CGImageSourceCreateWithData`, was hooked, and then the others are not tried" if "%s.no-image-hook" % kind in troubles else ""
        # web pages hook the same functions of ImageIO: where they could, the functions are there
        if kind in ("messages", "apps") and "pages.hooks" not in troubles and {"active", "partial"} & set(r["processes"]["pages"]):
            return "web pages hooked the same functions, so they are there and firmware.py cannot show this: " + private("the output of `sudo hisnctl verify`") + " (it has `hooks=` for each process)" + first, (file,)
        return firmware(rows[word]) + first, (file,)
    if word == "rwx":
        return ("another tweak in web pages can make such memory itself: ask which other tweaks are loaded there and whether it stays without them. If it does, "
                + firmware(rows[word]) + ". If the option names are there, compare how JavaScriptCore reads them on this build; only a device can tell", (file,))
    if word == "every-web-font-refused" and "isFontBinaryAllowed" not in r.get("missing", []):
        return "Apple's function was found but does not answer as expected: compare what it does on this build with iOS 16.5 (firmware.py only says that the name is there)", (file,)
    return firmware(rows[word]), (file,)


def web_off(r, name):
    """The setting that should have turned off this feature of the test page on this iOS, or None."""
    key, value, since = OFF.get(name, (None, None, "0"))
    return key if key and r["policy"].get(key) == value and vkey(r["ios"][0]) >= vkey(since) else None


def feature_step(r, name, key):
    """(next step, files) for a web feature that is there although the setting turns it off."""
    m, names, troubles = mitigation_of(key), names_of(r, key, name), set(r.get("trouble", []))
    pages = set(r["processes"]["pages"])
    if all_missing(r):
        return FOLLOWS + "all WebKit functions are missing", ()
    if names:
        if reasons(r).get(m) == "symbols":
            return FOLLOWS + "it follows from the WebKit function that was not found", ()
        return by_name(r, names)
    if reasons(r).get(m) not in (None, "ios"):
        return FOLLOWS + "it follows from `%s` above" % m, ()
    broken = {"web.jit": ["policy", "rwx"], "web.xslt": ["policy", "xslt"], "media.types": ["policy", "pdf"], "web.native_lockdown": ["policy", "lockdown"]}.get(key, ["policy", "features"])
    broken += ["settings-mismatch"] + (["extras"] if key == "web.extras" else []) + (["shared"] if name == "shared-worker" else [])
    if gone_switches(r) and "features" in broken:   # then another switch's function made that part fail
        broken.remove("features")
    part = next((w for w in broken if {w, "pages." + w} & troubles), None) or ("rwx" if key == "web.jit" and "rwx" in pages else None)
    if part:
        return FOLLOWS + "it follows from `%s` in web pages" % part, ()
    if "not_loaded" in pages and not pages & {"active", "partial", "rwx", "rwx_unknown"}:
        return FOLLOWS + "HisnWeb is not loaded in web pages", ()
    return "the switch was accepted but has no effect on this iOS, which the firmware cannot show", ("web/HisnWeb.c",)


def failed_step(r, key):
    """(next step, files) for a patch that could not be installed."""
    m = FIXES[key][0]
    if key.startswith("web.") and (all_missing(r) or reasons(r).get(m) == "symbols"):
        return FOLLOWS + "it follows from the WebKit function that was not found", ()
    rest = ("the hook was refused," if key in HOOKED else
            "no hook can be refused here: the library or its classes were not ready when HisnFix looked,")
    return (firmware(key, " with --programs") + "; a `missing` row names the function or signature. If all are found, %s which only a device can show" % rest, (patch_file(key),))


def nowhere_step(r, key):
    _, waiting, failed = counts(r, key)
    if uninspected(r):
        return FOLLOWS + "no process could be inspected, so this is not known", ()
    if failed:
        return FOLLOWS + "it follows from the patch that could not be installed", ()
    # processes that wait for the library have HisnFix: the question is the library alone
    return library_row(key), (patch_file(key),) if waiting else ("fixes/HisnFix.plist", patch_file(key))


def findings(r):
    """What does not work, as (sentence, next step, files). The sentences contain only words from this file or known words
    of the report, and db/devices.json keeps them. A step that starts with FOLLOWS has no work of its own."""
    out, on = [], r["state"][0] == "on"
    for m, why in sorted(r["not"].items()):
        if why != "ios":
            out.append(("`%s` is not active: %s" % (m, WHY.get(why, "reason unknown")), *mitigation_step(r, m, why)))
    for m, why in sorted(r["higher"].items()):
        out.append(("`%s`, used at a higher level, would not work: %s" % (m, WHY.get(why, "reason unknown")), *mitigation_step(r, m, why)))
    for key in sorted(set(SETTERS) & set(r.get("unapplied", [])) - set(lacking(r))):
        step = (FOLLOWS + "see `%s` above" % mitigation_of(key), ()) if reasons(r).get(mitigation_of(key)) == "preference" else setting_step(r, key)
        out.append(("`%s` could not be set" % key, *step))
    for key in sorted(r["fixes"]):
        if counts(r, key)[2]:
            out.append(("the patch `%s` could not be installed in its library" % key, *failed_step(r, key)))
    if on:
        for key in r.get("fix-not-loaded", []):
            out.append(("the patch `%s` is missing from its program: HisnFix is not loaded there" % key,
                        "ask whether tweak injection is off for %s (Choicy), and whether userspace was rebooted. Only if neither is so, look at the filter in fixes/HisnFix.plist" % PATCHES[key][1], ()))
    if on and SEEN & set(r["processes"]["pages"]):
        out += [("the patch `%s` is not active in any process" % k, *nowhere_step(r, k)) for k in nowhere(r) if k in EVERYWHERE]
    for t in r.get("trouble", []):
        kind, _, word = t.rpartition(".")
        if word == "no-image-hook" and t.replace(word, "hooks") in r["trouble"]:   # it says more about that line
            continue
        out.append(("failed component: `%s`" % word + (" in " + KINDS[kind] if kind else ""), *trouble_step(r, kind, word)))
    for kind, n in r["processes"].items():
        for result in sorted(set(n) & {"not_loaded", "rwx", "unknown", "rwx_unknown"}):
            if result == "not_loaded":
                lib = "HisnWeb" if kind == "pages" else "HisnMedia"
                if any(why == "library" and dylib(m) == lib for m, why in reasons(r).items()):
                    step = (FOLLOWS + "`%s.dylib` is missing" % lib, ())
                else:
                    ask = "ask whether tweak injection is off for it (Choicy)"
                    if kind == "pages":   # firmware.py knows only the web processes that the filter already lists
                        step = (ask + ". If it is not, " + private("the output of `sudo hisnctl verify`") + ": it names the process, and a web process with a new bundle id has to be added to the filter", ("web/HisnWeb.plist",))
                    else:
                        step = (ask + "; " + firmware("program"), ("media/HisnMedia.plist",))
            elif result == "rwx":
                step = trouble_step(r, kind, "rwx")
            else:
                step = ("hisnctl could not inspect these processes on this iOS", ("tool/HRemote.m", "tool/HVerify.m"))
            out.append(("%s with the result `%s`" % (kind, result), *step))
    first = {}   # (setting, step): the first of its features, which has that step
    for name in r.get("web-on", []) if on else []:
        key = web_off(r, name)
        if key:
            step = feature_step(r, name, key)
            if not step[0].startswith(FOLLOWS):
                carrier = first.setdefault((key, step[0]), name)
                step = step if carrier == name else (FOLLOWS + "the same setting and cause as `%s`" % carrier, ())
            out.append(("the web feature `%s` is still available, although `%s` turns it off" % (name, key), *step))
    for name in r.get("web-odd", []) if on else []:
        if name != "none":
            file = {"animation": "fixes/fix_animation.c", "text": "fixes/fix_glyph.c"}.get(name, "shared/hisn_imageio.c" if name in ("png", "jpeg", "gif", "webp", "svg") else "web/HisnWeb.c")
            out.append(("web feature test: `%s` does not work" % name, "ask: does it work with Hisn disabled, then at level 1, then with which switch in Advanced?", (file,)))
    if "web-stopped" in r and on:
        out.append(("the test page crashed or was closed before it finished",
                    private("the .ips file from Settings > Privacy & Security > Analytics & Improvements > Analytics Data"), ("web/HisnWeb.c",)))
    if r["state"][0] == "stopped":
        place = r["state"][1].split("+") if len(r["state"]) > 1 else []
        # the builds after the release kept its number; only they write "blocked"
        which = (". This report is from a later build with that number, so it needs the dSYM of that exact build: the crash log (.ips) has its UUID (compare with `dwarfdump --uuid`); "
                 + private("it")) if "blocked" in r and r["hisn"][0] == OLD_FORM else ""
        out.append(("Hisn turned itself off after repeated crashes at startup" + (" at `%s`" % r["state"][1] if place else ""),
                    "with the dSYM kept for Hisn %s: `atos -o %s.dSYM -arch %s --offset %s` prints the line%s" % (r["hisn"][0], place[0], r["device"][1], place[1], which)
                    if place else private("the crash log (.ips)"), ()))
    seen = {}   # one fault can show several times with the same step: only the first keeps it
    for i, (sentence, step, files) in enumerate(out):
        # web features share a step only within one setting, above
        if not step.startswith(FOLLOWS) and not sentence.startswith("the web feature"):
            keeper = seen.setdefault((step, files), sentence)
            if keeper != sentence:
                out[i] = (sentence, FOLLOWS + "the same next step as for: " + keeper.split(": a ")[0], ())
    return out


def inactive(r):
    """Protections that the line "works" lists and that something in the report shows as not in effect."""
    out = set()
    for t in r.get("trouble", []):
        out.update(PARTS.get(t.rpartition(".")[2], ()))
    if "rwx" in r["processes"]["pages"]:
        out.update(PARTS["rwx"])
    for key in r["fixes"]:
        covered, _, failed = counts(r, key)
        if failed and not covered:
            out.add(FIXES[key][0])
    out.update(FIXES[k][0] for k in r.get("fix-not-loaded", []))
    if "services-without-fix" in r:
        out.update(FIXES[k][0] for k in ("net.tls_leaf", "net.brotli"))
    if SEEN & set(r["processes"]["pages"]) and not uninspected(r):
        out.update(FIXES[k][0] for k in nowhere(r) if k in EVERYWHERE)
    out.update(mitigation_of(web_off(r, name)) for name in r.get("web-on", []) if web_off(r, name))
    return sorted(out & set(r.get("works", [])))


def hooking(r):
    """Do two different hooks fail? One function that is hooked in two kinds of processes counts once."""
    failed = [k for k in r["fixes"] if k in HOOKED and counts(r, k)[2] and not (k.startswith("web.") and (all_missing(r) or reasons(r).get(FIXES[k][0]) == "symbols"))]
    return len(failed) + any(t.rpartition(".")[2] == "hooks" for t in r.get("trouble", [])) >= 2


def problems(r):
    """What does not work: the sentences of findings()."""
    return [sentence for sentence, _, _ in findings(r)]


def look(r):
    """What a maintainer checks before a report of the new form is counted, as (sentence, next step, files)."""
    out = []
    if "blocked" not in r:
        return out
    for name, n in r["blocked"].items():
        if name.startswith("pictures."):
            out.append(("Hisn refused data: pictures in %s: %s" % (KINDS[name[9:]], n),
                        "the number counts each try to decode, so one file can count many times. Ask whether a picture failed to show. If one did, ask for it privately, or for the output of `hisnctl check FILE`",
                        ("shared/hisn_verify.c", "shared/hisn_imageio.c")))
        elif name not in INTENDED:
            out.append(("Hisn refused data: `%s`: %s" % (name, n), "ask what failed (a connection, a page, text, a message) while it was open", (patch_file(name),)))
    if "services-without-fix" in r and r["state"][0] == "on":
        out.append(("HisnFix is not loaded in a system service of downloads or push messages: " + named(r["services-without-fix"]),
                    "ask whether tweak injection is off for it (Choicy). It started after Hisn was installed, so only if injection is not off, look at the filter in fixes/HisnFix.plist", ()))
    told = " ".join(step for _, step, _ in findings(r))   # a problem that names the function says what to do with it
    for name in r.get("missing", []):
        if name in UNASKED and wanted(r, name) and not all_missing(r) and "`%s`" % name not in told:
            out.append(("`%s` is not found, although this iOS version needs it, and no protection above covers it" % name,
                        firmware(setting(name)), ("shared/hisn_symcache.c",)))
    return out


def untested(r):
    """Why a patch that is on was not tried, for those that did not fail."""
    out = []
    for key in nowhere(r):
        _, waiting, failed = counts(r, key)
        if key in EVERYWHERE or failed or key in r.get("fix-not-loaded", []):
            continue
        if uninspected(r):
            why = "no process could be inspected"
        elif waiting:
            why = "waiting for its library in %d processes. Next: use the feature and report again; if it stays, %s (the name is in `%s`)" % (waiting, library_row(key), patch_file(key))
        else:
            why = "no running process had it"
            if key.startswith("backup."):
                why += "; it can only be tested during a backup (without a device, `firmware.py --programs` compares its method names and signatures)"
            if key in ("msg.resend", "lock.usb") and "blocked" not in r:
                why += "; this Hisn cannot tell this from a program without the patch"
        out.append("`%s`: %s" % (key, why))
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
        # one that started after the change and has other settings all the same: opening it again gives the same
        if state != "stopped" and not SEEN & set(r["processes"][kind]) and kind + ".settings-mismatch" not in r.get("trouble", []):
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


def listed(found, label="Change"):
    """The lines of findings() or look() in an answer: first what has a step, then what follows from it."""
    out, after = [], []
    for sentence, step, files in found:
        if step.startswith(FOLLOWS):
            after.append("- %s (%s)" % (sentence, step[len(FOLLOWS):]))
            continue
        out.append("- " + sentence)
        out.append("  - Next: " + step)
        if files:
            out.append("  - %s: " % label + ", ".join("`%s`" % f for f in files))
    return out + (([""] if out else []) + ["Follows from the above, with no step of its own:"] + after if after else [])


def describe(r, devices):
    bad, doubt, open_, known = findings(r), look(r), gaps(r), cell(devices, r)
    w = ["**iOS %s (%s), %s, %s** with Hisn %s at level %s" % (*r["ios"], *r["device"], r["hisn"][0], r["policy"]["level"]), ""]
    if all_missing(r):
        w += ["All %d WebKit functions are missing: the search gave nothing, or its file could not be read. These are not renames." % len(FULL),
              "Next: " + private("the output of `sudo hisnctl apply` (it applies the settings again) and of `cat /var/jb/etc/hisn/symbols.conf`"), "Change: `tool/HSymbols.m`", ""]
    if hooking(r):
        w += ["Two or more hooks failed: suspect ElleKit hooking on this build before the code of Hisn.", ""]
    idle = untested(r) if r["state"][0] == "on" else []
    fine = "No problems found in what was tested." if idle else "No problems found."
    w.append("Problems:" if bad else "No protection failed, but something needs a look." if doubt else "No problems found in the report itself." if r["notes"] else fine)
    w += listed(bad)
    if r["notes"] and not bad:
        w += ["", "If the text describes a failure that the report does not show, ask which app and what stopped, whether it happens with Hisn disabled, at level 1 and with which switch in Advanced off, and whether iOS's own Lockdown Mode is on. If an app closes by itself, " + private("its crash log (.ips)") + "."]
    if r["state"][0] != "on" and r.get("works"):
        w += ["", "Hisn was not on, so nothing under `works` was in effect."]
    elif inactive(r):
        w += ["", "Not in effect in at least one place, although listed under `works`: " + named(inactive(r))]
    if doubt:
        w += ["", "Look before counting:"] + listed(doubt, "If it is a bug")
    meant = ["`%s`: %s" % (k, n) for k, n in r.get("blocked", {}).items() if k in INTENDED]
    if meant:
        w += ["", "Refused as intended: " + ", ".join(meant)]
    if open_:
        w += ["", "Missing for a complete report:"]
        for g in open_:
            w.append("- " + g)
            if g.startswith("the last settings change"):
                w.append("  - Next: if it stays, " + private("the output of `sudo hisnctl apply`"))
            elif g.startswith("close and reopen Messages"):
                w.append("  - Next: if the line stays `messages none` or `not_started`, ask whether tweak injection is off for Messages. If Messages closes by itself, do not have it opened again: " + private("its crash log (.ips)"))
    if idle:
        w += ["", "Not tested:"] + ["- " + t for t in idle]
    if r["notes"] and "blocked" in r and any(k in r["fixes"] for k in UNSAID):
        w += ["", "Refusals of `msg.resend` and `lock.usb` are never in a public report. If a message could not be sent again, or a USB setting did not change, " + private("the output of `sudo hisnctl verify`") + "."]
    if lacking(r):
        w += ["", "This iOS version has no switch for " + ", ".join("`%s`" % k for k in lacking(r)) + ", so these settings have no effect."]
    if not all_missing(r):
        for text, names in (("WebKit functions not found by name", [m for m in r.get("missing", []) if wanted(r, m)]),
                            ("Not needed on this iOS, nothing to do", [m for m in r.get("missing", []) if not wanted(r, m)])):
            if names:
                w += ["", text + ": " + ", ".join("`%s`" % m for m in names)]
    if any("run firmware.py" in line for line in w):
        image = "fs" if vkey(r["ios"][0]) < (16,) else "sys"   # iOS 15 has its libraries in the image with the programs
        w += ["", "Firmware of this device:", "",
              "    ipsw download ipsw --device %s --build %s --urls" % (r["device"][0], r["ios"][1]),
              "    ipsw extract --remote --dmg %s URL%s" % (image, "      (programs: --dmg fs)" if image == "sys" else ""),
              "    python3 tests/compat/firmware.py CACHE [--programs ROOT]"]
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
    if look(r) and not notes_read:
        raise Bad("something in the report needs a look first (`check` names it, see CONTRIBUTING.md); then add --notes-read")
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

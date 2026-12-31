#!/usr/bin/env python3
"""Write docs/COVERAGE.md, docs/NOT_COVERED.md, docs/VERSIONS.md and the CVE counts in the README files from hisn-db.json.

usage: python3 make_coverage.py [--check | --version IOS]
--version prints every CVE that this iOS version has no fix for ("!" = used in attacks) and its status at each level.
In a README, <!--16.5:2:blocked-->107<!----> is replaced by the count for that iOS version, level and status
("xblocked": only CVEs exploited in the wild; "general": only the general hardening of level 3 covers them),
<!--16.5:open--> by the CVEs without a fix, and <!--used:1:blocked--> by the CVEs exploited in the wild that have this
status from level 1 on, on any iOS version. <!--total--> is the number of CVEs in the database, <!--covered--> of those
that Hisn blocks, patches or mitigates, <!--stopped--> of those blocked or patched ("xcovered", "xstopped": only CVEs
exploited in the wild).
The lines between <!--parts--> and <!--/parts--> are a table in the language of the file, from the app's own texts.
"""
import collections
import glob
import json
import os
import re
import signal
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import build_db as b  # noqa: E402

OUT = os.path.join(b.DB, "..", "docs", "COVERAGE.md")
OUT_VERSIONS = os.path.join(b.DB, "..", "docs", "VERSIONS.md")
OUT_OPEN = os.path.join(b.DB, "..", "docs", "NOT_COVERED.md")
REPO = "https://github.com/Yousef-Dev921/Hisn"
REPORT = REPO + "/issues/new?template=version.yml"   # the form for a compatibility report
TESTED = "16.5"
LEVELS = range(1, len(b.LEVELS) + 1)


def shared(name):
    with open(os.path.join(b.DB, "..", "shared", name), encoding="utf8") as f:
        return f.read()


# The ranges of shared/hisn_support.h: (first, last, processors)
SUPPORTED = tuple((lo, hi, {("0", "2"): "all", ("0", "1"): "up to A13", ("1", "1"): "A12 and A13"}[first, last])
                  for lo, hi, first, last in re.findall(r'X\("([\d.]+)", "([\d.]+)", (\d), (\d)\)', shared("hisn_support.h")))
# mitigation of a patch: (first vulnerable version, the versions with Apple's fix), from shared/hisn_fixes.h
PATCHES = {m: (since, fixed) for m, since, fixed in re.findall(r'X\(\w+,\s*"[^"]*",\s*"[^"]+",\s*"([A-Z_]+)",\s*\d,\s*"[^"]*",\s*"([^"]*)",\s*"([^"]*)"', shared("hisn_fixes.h"))}
VERSIONS = ("15.4.1", "15.8.6", "16.5", "16.6.1", "17.0", "17.3.1", "18.7.1", "26.0.1")
WORD = {"blocked": "Blocked", "repaired": "Patched", "reduced": "Mitigated", "general": "General hardening", "detect": "Detection Only", "none": "–"}
RANK = {s: i for i, s in enumerate(b.STATUS)}
# The pages linked at the top of each documentation page; the pages that are written by hand repeat that line.
PAGES = (("CVE list", "COVERAGE.md"), ("Supported versions", "VERSIONS.md"), ("Design", "DESIGN.md"), ("Testing", "TESTING.md"), ("Adding a patch", "ADDING_A_FIX.md"), ("CVE database", "../db/README.md"))
# id: (heading, first level, what was tested on the iPhone 14 with iOS 16.5)
MITIGATIONS = collections.OrderedDict([
    ("NET_TLS_LEAF", ("Patch: TLS certificates", 1, "An unreadable first certificate is rejected; ten HTTPS sites work as before")),
    ("NET_BROTLI", ("Patch: Brotli decompression", 1, "Google's fixed decoder takes over streamed and one-call decompression in apps and under the name of a web process; three downloads are identical with and without it")),
    ("TEXT_GLYPHS", ("Patch: font rendering", 1, "In apps, outlines with a point beyond 65536 pixels are rejected, also after a text matrix or transform; 16 texts in four fonts and four sizes are identical with and without the patch. Very large glyphs are drawn another way, which was not tested. Hisn does not run in WebKit's GPU process, which likely draws the text of web pages")),
    ("WEB_ANIMATION", ("Patch: WebKit animations (up to iOS 16.4)", 1, "iOS 16.5 has Apple's fix, so a test build of the patch treated the iPhone as iOS 16.4: it was active, and 21 ordinary uses of animations gave the same results with and without it")),
    ("WEB_HISTORY", ("Patch: WebKit history (iOS 15.0 to 15.3)", 1, "Not tested on a device, because iOS 16.5 no longer has the vulnerable function. Its logic was tested on a Mac")),
    ("WEB_COLOR", ("Patch: WebGL color space (iOS 16.4 to 17.2)", 1, "The patch is active, and 15 drawings are identical with and without it. Two of them change the color space, which the patch caught every time")),
    ("BACKUP_FILES", ("Patch: backup databases", 1, "Active in the iOS backup service. In a test program, Apple's backup code copies 24 ordinary databases with the same content, no longer opens received files in the folders that Hisn lists as databases, and still leaves out deleted rows. Received files in other folders are still opened. A complete backup was not compared")),
    ("MSG_RESEND", ("Patch: iMessage resend", 1, "The check is active in `imagent`; its logic was tested on a Mac")),
    ("LOCK_USB", ("Patch: USB Restricted Mode", 1, "The check is active in `profiled`, and other settings can still be changed; its logic for a locked device was tested on a Mac")),
    ("WEB_JIT_OPT_OFF", ("Optimizing JIT compilers off (DFG and FTL for JavaScript, OMG for WebAssembly)", 1, "Loops take 2 to 10 times as long in JavaScript and twice as long in WebAssembly, which shows that the compilers are off")),
    ("WEB_WASM_OFF", ("WebAssembly off", 3, "`WebAssembly` does not exist in pages, workers, shared workers and service workers")),
    ("WEB_XSLT_OFF", ("XSLT off", 1, "Stylesheets from scripts, from external files and inside the page are all rejected")),
    ("WEB_WEBGL_OFF", ("WebGL and WebGPU off", 2, "No WebGL context in pages; on iOS 16.5, workers have none even without Hisn. WebGPU came with a later iOS version and was not tested")),
    ("WEB_WEBAUDIO_OFF", ("Web Audio off", 2, "`AudioContext` and `OfflineAudioContext` do not exist")),
    ("WEB_EXTRAS_OFF", ("Rarely used web features off", 2, "BroadcastChannel, OffscreenCanvas, suggestion lists, speech input, folder upload in forms and link pings are off, and BroadcastChannel and OffscreenCanvas also in workers. Folders can still be dragged and dropped into a page. Link pings stay on iOS 26, where WebKit no longer has a switch for them")),
    ("WEB_WEBRTC_OFF", ("WebRTC off", 4, "`RTCPeerConnection` does not exist")),
    ("WEB_LDM_NATIVE", ("Apple's Lockdown Mode for web pages (iOS 16 and later)", 4, "IndexedDB, WebCodecs, media capture, shared and service workers are off, and web fonts other than the files on Apple's Lockdown Mode list are refused, on iOS 16 also inside SVG pictures")),
    ("IMG_VERIFY_WEBP", ("WebP structure check", 1, "A malformed test file is rejected; 1696 valid files pass (on a Mac)")),
    ("IMG_VERIFY_DNG", ("DNG structure check", 1, "A file with the mismatch gets no preview in iMessage, a good one does")),
    ("MSG_RARE_PREVIEW_OFF", ("No automatic previews of passes in iMessage", 1, "A received pass is not sent to BlastDoor automatically; without Hisn it is. Photos, movies and contacts still get previews")),
    ("WEB_PDF_OFF", ("No PDF images in web pages", 1, "PDF files as images fail, also from `data:` and `blob:` addresses. Opening a PDF as a document was not tested")),
    ("IMG_TYPE_ALLOWLIST", ("Common image formats only (up to iOS 17.1)", 1, "In a test program with Hisn's media library, 13 formats decode instead of 56 (web pages at levels 1 and 2 also keep JPEG 2000). The list is meant for web pages, Messages, Mail, WhatsApp, Telegram and Signal; inside these apps it was not tried with such files, and Signal and Mail were not installed on the test device")),
    ("BACKUP_RESTORE_OFF", ("Restoring from a computer blocked", 2, "Apple's backup service rejects the request before it reads anything. No restore was started")),
    ("MODEL_PREVIEW_OFF", ("USDZ and Reality previews blocked", 2, "Quick Look's two extensions for 3D files, which take USDZ, Reality and object capture files, return \"not supported\" before the file is opened. A thumbnail of a USDZ file was refused; the full-screen viewer was not tried. Other 3D formats do not go through these extensions")),
    ("AIRDROP_ASK", ("AirDrop asks before every file", 2, "Apple's own setting is on, and the iPhone asked before accepting an image from a Mac with the same Apple Account. Not counted for any CVE")),
    ("LOCK_SCREEN_OFF", ("No Siri, Today View or Search on the Lock Screen", 4, "Apple's own two settings are off, the same as turning them off in Settings. What a locked iPhone then offers was not tried")),
    ("WEB_REGEX_JIT_OFF", ("JIT off: bugs in JIT code only", 3, "The web process has no RWX memory, so no JIT runs. That each of these bugs is only in code that a JIT runs or creates, which the interpreter does not have, comes from the fix commits, not from a test")),
    ("WEB_JIT_OFF", ("No JIT and no RWX memory", 3, "The web process has no RWX memory. Exploits commonly use it, but that shows nothing about a particular bug: unless there is evidence about the CVE, this counts only as general hardening")),
    ("SCAN_IOC", ("Traces only (`hisnctl scan`)", 1, "Not tested on a device with planted traces; the search for file paths and file hashes is tested on a Mac. Published domains and text markers are not searched")),
])


def active(level, version):
    """Mitigations at a level, like HActiveMitigations in tool/HCore.m."""
    v = b.vkey(version)
    return {m for m, (_, first, _) in MITIGATIONS.items() if level >= first
            and not (m == "IMG_TYPE_ALLOWLIST" and v >= (17, 2)) and not (m in ("WEB_LDM_NATIVE", "WEB_PDF_OFF", "WEB_SANDBOX_IOKIT") and v < (16,))} | {"SCAN_PROC"}


def status(c, level, version):
    """Like HEffectiveStatus in tool/HCore.m, for a level without changes in Advanced."""
    m, have = set(c["m"]), active(level, version)
    for l in range(level, 0, -1):
        if m & active(l, "17.0") <= have:
            return c["s"][str(l)]
    return "detect" if m & {"SCAN_IOC", "SCAN_PROC"} else "none"


_texts = {}


def texts(language="en", table="CVE"):
    """The app's own texts, so that an explanation is written only once: {key: text} of a .strings file."""
    if (language, table) not in _texts:
        with open(os.path.join(b.DB, "..", "prefs", "Resources", language + ".lproj", table + ".strings"), encoding="utf8") as f:
            _texts[language, table] = {k: v.replace('\\"', '"') for k, v in re.findall(r'^"((?:[^"\\]|\\.)+)" = "((?:[^"\\]|\\.)*)";$', f.read(), re.M)}
    return _texts[language, table]


# Components for which Hisn knows more, as in HisnPartName in prefs/HisnUI.m. Apple's other names are exact enough.
BROAD = ("WebKit", "WebKit Process Model", "WebKit Sandboxing", "Safari", "JavaScriptCore", "WebRTC", "libxml2")


def part(c):
    """The affected part: Apple's component, or the feature where Hisn knows more than "WebKit"."""
    return c["c"] in BROAD and texts().get("part." + c["part"]) or component(c)


def word(c, kind):
    return texts()["%s.%s" % (kind, c[kind])]


def best(c):
    return max((c["s"][l] for l in b.LEVELS), key=RANK.get)


def group(c):
    """The protection under which a CVE is listed: the one that gives the best status first."""
    if only_jit(c) and best(c) == "blocked":
        return "WEB_REGEX_JIT_OFF"   # a heading of its own, not a separate switch
    for m, (_, first, _) in MITIGATIONS.items():
        if m in c["m"] and (c["s"][str(first)] == best(c) or m == "SCAN_IOC"):
            return m
    return next(m for m in MITIGATIONS if m in c["m"])


# What in the tables is not Apple's statement.
SOURCES = ("Apple mostly names only \"WebKit\". Where a feature of it is named here, Hisn found it in the fix in WebKit's source; "
           "it is not Apple's statement. The type of bug of CVE-2025-6558 is from its public CVE record.")


def navigation(page):
    return " · ".join(["[Hisn](../README.md)"] + ["**%s**" % name if f == page else "[%s](%s)" % (name, f) for name, f in PAGES]) + "\n"


def link(c):
    return "%s[%s](https://nvd.nist.gov/vuln/detail/%s)" % ("⚠️ " if c["exp"] else "", c["id"], c["id"])


def component(c):
    return (c["c"] + " (%s)" % c["aka"] if "aka" in c else c["c"]).replace("|", "/")


def fixed(c):
    return ", ".join(c["fix"][k] for k in sorted(c["fix"], key=int))


# The bug itself was reproduced on the iPhone and then stopped by Hisn.
TESTED_CVES = {"CVE-2026-114015"}


def only_jit(c):
    return [m for m in c["m"] if not m.startswith("SCAN_")] == ["WEB_JIT_OFF"]


def three(n, x):
    """Blocked / patched / mitigated, and in brackets those exploited in the wild."""
    return "%d / %d / %d (⚠️ %d / %d / %d)" % tuple(k[s] for k in (n, x) for s in ("blocked", "repaired", "reduced"))


def proof(c, fix_known):
    if c["id"] in TESTED_CVES:
        return "Tested"
    if best(c) in ("detect", "general"):
        return ""
    here = b.affected(c, TESTED) in ("open", "presumed-open")
    patched = any(m in MITIGATIONS and MITIGATIONS[m][0].startswith("Patch:") for m in c["m"])
    return "Patch active" if here and patched else "Feature off" if here and best(c) == "blocked" else "Source" if c["id"] in fix_known else "Advisory"


_covered = {}


def covered(db):
    """CVEs with a status of their own on at least one supported version, mapped to the best one. Traces and general hardening do not count."""
    if not _covered:
        order = ("reduced", "repaired", "blocked")
        for c in db["cves"]:
            if best(c) in order:
                found = {status(c, l, v) for v in releases_of(db) if b.affected(c, v) in ("open", "presumed-open") for l in LEVELS} & set(order)
                if found:
                    _covered[c["id"]] = max(found, key=order.index)
    return _covered


def hardened(db):
    """CVEs that have only general hardening, on at least one supported version and level. They are not covered."""
    return {c["id"] for c in db["cves"] if c["id"] not in covered(db) and "general" in c["s"].values()
            and any(status(c, l, v) == "general" for v in releases_of(db) if b.affected(c, v) in ("open", "presumed-open") for l in LEVELS)}


def render(db):
    cves, cover, general = db["cves"], covered(db), hardened(db)
    handled = [c for c in cves if c["id"] in cover or c["id"] in general or best(c) == "detect"]
    with open(os.path.join(b.DB, "webkit-evidence.json"), encoding="utf8") as f:
        fix_known = {cid for cid, e in json.load(f).items() if e["commit"]}   # the CVEs with a public WebKit fix commit
    w = []
    p = w.append
    p(navigation("COVERAGE.md"))
    p("# CVE coverage\n")
    p("Generated from [`db/hisn-db.json`](../db/hisn-db.json) (%s) with `db/tools/make_coverage.py`. Do not edit manually.\n" % db["generated"])
    p("The database has %d CVEs from %d Apple security advisories. Hisn covers %d of them on at least one supported iOS version and level: %d are blocked or patched, %d are mitigated. For %d more there is only general hardening, which is not counted: nothing shows that it affects them. For %d more, only published traces can be detected. All others need an iOS update. [NOT_COVERED.md](NOT_COVERED.md) lists the %d CVEs that are not covered and that a supported version has no fix for.\n" % (len(cves), len(db["sources"]), len(cover), sum(s != "reduced" for s in cover.values()), sum(s == "reduced" for s in cover.values()), len(general), sum(best(c) == "detect" for c in handled), len(uncovered(db))))
    p("| Status | Meaning |\n|---|---|")
    p("| Blocked | The vulnerable code cannot be reached through the attack path that Hisn covers, or malformed data is rejected before it gets there |")
    p("| Patched | Hisn corrects the bug itself, in the memory of the programs that load the patch. Programs that do not load it stay vulnerable |")
    p("| Mitigated | Harder to attack, not fixed. Hisn closes one way to the bug, or removes something that an attack on it needs, and something known about this CVE shows that this matters. An attack may still work |")
    p("| General hardening | Hisn has turned off a feature or a compiler, but nothing shows that this makes any difference for this bug. It does not count: treat the CVE as open |")
    p("| Detection Only | No protection. `hisnctl scan` looks for published traces of the exploit chains that used the CVE |")
    p("| – | Not covered at this level |")
    p("| ⚠️ | Exploited in the wild according to Apple, CISA or the published reports on Coruna, DarkSword and Triangulation |\n")
    p("| Evidence | Meaning |\n|---|---|")
    p("| Tested | The bug was reproduced on an iPhone 14 with iOS %s without Hisn, and Hisn stopped it there. No real attack was used |" % TESTED)
    p("| Feature off | iOS %s is affected, and the feature with the vulnerable code was not available when tested on that iPhone. That the bug is in this feature comes from Apple's advisory and, where one is recorded, the fix commit |" % TESTED)
    p("| Patch active | iOS %s is affected, and the patch was active on that iPhone. What else was tried is written above the table. The bug itself was not triggered |" % TESTED)
    p("| Source | This CVE was not tested on a device. Based on Apple's advisory and WebKit's public fix commit |")
    p("| Advisory | This CVE was not tested on a device. Based on Apple's advisory; no fix commit is recorded |\n")
    p("An empty cell means detection only, or only general hardening: there is no evidence that Hisn affects the bug.\n")
    p("No real exploit was used. For WebKit CVEs whose fix commit was found, the published source of iOS %s was searched for the vulnerable code; a CVE whose code is missing or disabled in this version is not counted for it.\n" % TESTED)
    p("## Totals by iOS version\n")
    p("| iOS | Not fixed by Apple | Exploited in the wild | Level 1: blocked / patched / mitigated | Level 2 | Level 3 | Level 4 |\n|---|---|---|---|---|---|---|")
    for v in VERSIONS:
        on = [c for c in cves if b.affected(c, v) in ("open", "presumed-open")]
        cell = []
        for l in LEVELS:
            n = collections.Counter(status(c, l, v) for c in on)
            x = collections.Counter(status(c, l, v) for c in on if c["exp"])
            g = n["general"]
            cell.append(three(n, x) + (", %d general" % g if g else ""))
        p("| %s | %d | %d | %s |" % (v, len(on), sum(c["exp"] for c in on), " | ".join(cell)))
    p("\n\"General\" counts the CVEs with general hardening only. They are not part of the mitigated count.")
    p("\nA CVE counts as not fixed if the version lacks Apple's fix. Apple does not publish when a bug was introduced, so an older version may not have it. Only iOS %s was tested on a device.\n" % TESTED)
    p("## What is affected and how Hisn handles it\n")
    p("The CVEs that Hisn covers, the largest group first. [NOT_COVERED.md](NOT_COVERED.md) lists those that it does not cover.\n")
    p(SOURCES + "\n")
    p("| Affected | What it does | CVEs | Protection (from level) |\n|---|---|---|---|")
    by = collections.defaultdict(list)
    for c in cves:
        if c["id"] in cover:
            by[c["part"]].append(c)
    for k, cs in sorted(by.items(), key=lambda x: (-len(x[1]), x[0])):
        ways = collections.Counter(group(c) for c in cs)
        n = sum(c["exp"] for c in cs)
        name = texts().get("part." + k) or ", ".join(x for x, _ in collections.Counter(component(c) for c in cs).most_common(3))
        p("| %s | %s | %d%s | %s |" % (name, texts()["part.%s.text" % k], len(cs), " (⚠️ %d)" % n if n else "", "; ".join("%s (%d)" % (MITIGATIONS[m][0].split(" (")[0], MITIGATIONS[m][1]) for m, _ in ways.most_common())))
    p("\n## Types of bugs and impacts\n")
    for kind, name in (("bug", "Types of bugs"), ("imp", "Types of impacts")):   # all of them, also for NOT_COVERED.md
        p("<details><summary>%s</summary>\n\n| Type | Meaning |\n|---|---|" % name)
        for k, _ in collections.Counter(c[kind] for c in cves).most_common():
            p("| %s | %s |" % (texts()["%s.%s" % (kind, k)], texts()["%s.%s.text" % (kind, k)]))
        p("\n</details>\n")
    p("## CVEs by level\n")
    p("<details><summary>CVE numbers for each level</summary>\n")
    for l in LEVELS:
        p("### Level %d%s\n" % (l, "" if l == 1 else " adds"))
        for want, name in (("blocked", "Blocked"), ("repaired", "Patched"), ("reduced", "Mitigated"), ("general", "General hardening, not counted")):
            new = [c for c in handled if c["s"][str(l)] == want and (l == 1 or c["s"][str(l - 1)] != want)]
            if new:
                p("**%s (%d):** %s\n" % (name, len(new), ", ".join(("⚠️ " if c["exp"] else "") + c["id"] for c in new)))
    p("</details>\n")
    p("## Details by protection\n")
    groups = collections.defaultdict(list)
    for c in handled:
        groups[group(c)].append(c)
    for m, (title, first, tried) in MITIGATIONS.items():
        if m not in groups:
            continue
        p("### %s\n" % title)
        p("From level %d. %s%s.\n" % (first, "" if tried.startswith("Not tested") else "Tested on the iPhone: ", tried))
        p("| CVE | Affected | Bug | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |\n|---|---|---|---|---|---|---|---|---|---|")
        for c in sorted(groups[m], key=lambda c: (not c["exp"], c["id"].split("-")[1], int(c["id"].split("-")[2]))):
            p("| %s | %s | %s | %s | %s | %s | %s |" % (link(c), part(c), word(c, "bug"), word(c, "imp"), fixed(c), " | ".join(WORD[c["s"][l]] for l in b.LEVELS), proof(c, fix_known)))
        p("")
    left = [c for c in cves if c["exp"] and best(c) in ("none", "detect", "general") and b.affected(c, TESTED) in ("open", "presumed-open")]
    p("## Exploited in the wild and not covered on iOS %s\n" % TESTED)
    p("Only an iOS update fixes these. General hardening, where there is some, is not counted.\n")
    p("| CVE | Affected | Bug | Impact | Fixed in iOS |\n|---|---|---|---|---|")
    for c in left:
        p("| %s | %s | %s | %s | %s |" % (link(c), part(c), word(c, "bug"), word(c, "imp"), fixed(c)))
    return "\n".join(w) + "\n"


def uncovered(db):
    """CVEs that are not covered and open on at least one supported version. General hardening does not cover one."""
    return [c for c in db["cves"] if c["id"] not in covered(db) and any(b.affected(c, v) in ("open", "presumed-open") for v in releases_of(db))]


def render_open(db):
    """Every CVE that is not covered, by the part of iOS that it affects."""
    left, general = collections.defaultdict(list), hardened(db)
    for c in uncovered(db):
        left[c["part"]].append(c)
    n = sum(c["id"] in general for cs in left.values() for c in cs)
    w = []
    p = w.append
    p(navigation("NOT_COVERED.md"))
    p("# CVEs that Hisn does not cover\n")
    p("Generated from [`db/hisn-db.json`](../db/hisn-db.json) (%s) with `db/tools/make_coverage.py`. Do not edit manually.\n" % db["generated"])
    p("These %d CVEs are open on at least one supported iOS version, and only an iOS update fixes them. [COVERAGE.md](COVERAGE.md) lists the CVEs that Hisn covers and explains the [types of bugs and impacts](COVERAGE.md#types-of-bugs-and-impacts). ⚠️ means exploited in the wild. CVEs that Hisn covers only on some iOS versions are not listed here; for your version, see the Vulnerability Report in Settings or `hisnctl audit --all`.\n" % sum(map(len, left.values())))
    p("† marks the %d CVEs with general hardening: Hisn turns off a feature or a compiler, but nothing shows that this affects the CVE, so it does not count as protection.\n" % n)
    p(SOURCES + "\n")
    for k, cs in sorted(left.items(), key=lambda x: (-len(x[1]), x[0])):
        name = texts().get("part." + k)
        parts = collections.Counter(component(c) for c in cs)
        p("## %s\n" % (name or ", ".join(x for x, _ in parts.most_common(4)) + (" and others" if len(parts) > 4 else "")))
        p(texts()["part.%s.text" % k] + "\n")
        many = not name and len(parts) > 1   # the column would only repeat the heading
        p("| CVE | %sBug | Impact | Fixed in iOS |\n|---|%s---|---|---|" % ("Component | " if many else "", "---|" if many else ""))
        for c in sorted(cs, key=lambda c: (not c["exp"], [-int(x) for x in c["id"].split("-")[1:]])):
            p("| %s%s | %s%s | %s | %s |" % (link(c), " †" if c["id"] in general else "", component(c) + " | " if many else "", word(c, "bug"), word(c, "imp"), fixed(c)))
        p("")
    return "\n".join(w).rstrip("\n") + "\n"


BANDS = ("15.0–15.3", "15.4–15.8", "16.0–16.3", "16.4–16.7", "17.0–17.1", "17.2–17.3", "17.4–18.7", "26.0")
MOST_WANTED = (
    "A8 to A11 on 16.7.x (iPhone 8, iPhone X) and on 15.8.x (iPhone 6s, iPhone 7, the first iPhone SE)",
    "15.0 to 15.3 on any device",
    "18.4 to 18.7.1 on A12 or A13",
    "26.0 to 26.0.1 on A12 or A13",
    "17.0 to 17.3.1 on A14 and later",
    "iPads, on any version",
)
# "Protections by version": the name of a row and the ids of its protections. The cells are computed with the rules of
# HisnProtectionHere in prefs/HisnLogic.m, and prefs/tests/host_test.m compares every cell with that function.
ROWS = (
    ("Patch: TLS certificates", "NET_TLS_LEAF"),
    ("Patch: Brotli decompression", "NET_BROTLI"),
    ("Patch: font rendering", "TEXT_GLYPHS"),
    ("Patch: WebKit animations", "WEB_ANIMATION"),
    ("Patch: WebKit history", "WEB_HISTORY"),
    ("Patch: WebGL color space", "WEB_COLOR"),
    ("Patch: backup databases", "BACKUP_FILES"),
    ("Patch: iMessage resend", "MSG_RESEND"),
    ("Patch: USB Restricted Mode", "LOCK_USB"),
    ("Optimizing JIT compilers off", "WEB_JIT_OPT_OFF"),
    ("XSLT off", "WEB_XSLT_OFF"),
    ("WebP and DNG structure checks", "IMG_VERIFY_WEBP IMG_VERIFY_DNG"),
    ("No automatic previews of passes in iMessage", "MSG_RARE_PREVIEW_OFF"),
    ("Common image formats only", "IMG_TYPE_ALLOWLIST"),
    ("No PDF images in web pages", "WEB_PDF_OFF"),
    ("IOKit blocked for web pages", "WEB_SANDBOX_IOKIT"),
    ("WebGL, WebGPU, Web Audio and rarely used web features off", "WEB_WEBGL_OFF WEB_WEBAUDIO_OFF WEB_EXTRAS_OFF"),
    ("Restoring from a computer blocked", "BACKUP_RESTORE_OFF"),
    ("USDZ and Reality previews blocked", "MODEL_PREVIEW_OFF"),
    ("AirDrop asks before every file", "AIRDROP_ASK"),
    ("JIT and WebAssembly off", "WEB_JIT_OFF WEB_WASM_OFF"),
    ("WebRTC off", "WEB_WEBRTC_OFF"),
    ("MathML off", "web.mathml"),
    ("Apple's Lockdown Mode for web pages", "WEB_LDM_NATIVE"),
    ("No Siri, Today View or Search on the Lock Screen", "LOCK_SCREEN_OFF"),
)
# What the rules cannot know: in these bands a "yes" rests on one internal detail that was only confirmed elsewhere,
# and in "pages" workers lack the feature anyway.
NOT_16_4 = ("15.0–15.3", "15.4–15.8", "16.0–16.3", "17.0–17.1", "17.2–17.3", "17.4–18.7", "26.0")
CHECK = {"NET_TLS_LEAF": ("17.4–18.7", "26.0"), "BACKUP_FILES": NOT_16_4, "MSG_RESEND": NOT_16_4, "LOCK_USB": NOT_16_4,
         "MSG_RARE_PREVIEW_OFF": NOT_16_4, "BACKUP_RESTORE_OFF": NOT_16_4, "MODEL_PREVIEW_OFF": NOT_16_4, "AIRDROP_ASK": NOT_16_4}
IN_PAGES_ONLY = {"WEB_WEBGL_OFF": ("15.0–15.3",)}


def fix_needed(since, fixed, version):
    """The same as hisn_fix_needed in shared/hisn_fixes.h."""
    v = b.vkey(version)
    if since and v < b.vkey(since):
        return False
    same = [f for f in fixed.split() if b.vkey(f)[0] == v[0]]
    return v < b.vkey(same[0]) if same else not fixed or any(b.vkey(f)[0] > v[0] for f in fixed.split())


def here(name, version):
    """What a protection does on a version: yes, iOS (nothing to do), web (only iOS's own list) or – (not possible)."""
    if name in PATCHES:
        return "yes" if fix_needed(*PATCHES[name], version) else "iOS"
    v = b.vkey(version)
    if name == "WEB_SANDBOX_IOKIT":
        return "iOS" if v >= b.vkey("17.0") else "yes" if v >= b.vkey("16.0") else "–"
    if name == "IMG_TYPE_ALLOWLIST":
        return "web" if v >= b.vkey("17.2") else "yes"
    first = {"WEB_PDF_OFF": "16.0", "WEB_LDM_NATIVE": "16.0", "web.mathml": "15.4"}.get(name, "15.0")
    return "yes" if v >= b.vkey(first) else "–"


def band_cell(ids, band):
    """"yes", or "yes, iOS from 16.5" when it changes inside the band."""
    start, end = band.split("–")[0], b.vkey(band.split("–")[-1])[:2] + (99,)
    changes = {"15.4", "16.0", "17.0", "17.2", "18.0"} | {v for since, fixed in PATCHES.values() for v in [since] + fixed.split() if v}
    points = [start] + sorted((v for v in changes if b.vkey(start) < b.vkey(v) <= end and in_scope(v)), key=b.vkey)
    words = []
    for v in points:
        said = {here(name, v) for name in ids}
        assert len(said) == 1, "the protections of one row differ on %s: %s" % (v, ids)
        word = said.pop()
        if word == "yes":
            word = "check" if band in CHECK.get(ids[0], ()) else "pages" if band in IN_PAGES_ONLY.get(ids[0], ()) else word
        if not words or words[-1][0] != word:
            words.append((word, v))
    return ", ".join([words[0][0]] + ["%s from %s" % w for w in words[1:]])


def in_scope(v):
    return any(b.vkey(lo) <= b.vkey(v) <= b.vkey(hi) for lo, hi, _ in SUPPORTED)


def by(d):
    """Says whose evidence confirms a version: the models and levels of reports are not ones that the developer tried."""
    if d.get("developer") != d["hisn"]:
        return ""
    return ", from the developer's test and %d report%s" % (d["works"], "" if d["works"] == 1 else "s") if d["works"] else ", tested by the developer"


def render_devices(p, devices):
    """What compatibility reports (tests/compat/reports.py) have confirmed, and what is still wanted."""
    starts = [b.vkey(x.split("–")[0]) for x in BANDS]
    band = lambda d: max(i for i, s in enumerate(starts) if b.vkey(d["ios"]) >= s)
    p("## Confirmed on devices\n")
    p("iOS internals differ by version and processor type. Two complete reports without a problem, from two different people, confirm a version for one processor type, and one report of a problem withdraws that. The developer's own test also counts and stays, with any reported problem next to it. A confirmation belongs to the Hisn version named with it and stays, so named, after a new version. [How to send a report](../README.md#compatibility-reports).\n")
    p("| iOS | A8 to A11 (arm64) | A12 and later (arm64e) |\n|---|---|---|")
    for i, name in enumerate(BANDS):
        cells = []
        for cpu in ("arm64", "arm64e"):
            here = [d for d in devices if d["cpu"] == cpu and band(d) == i]
            text = ["**%s confirmed** with Hisn %s (%s, %s %s%s)" % (d["ios"], d["hisn"], ", ".join(d["models"]), "level" if len(d["levels"]) == 1 else "levels", ", ".join(map(str, d["levels"])), by(d)) if d["confirmed"]
                    else ("%s: %d of 2 reports with Hisn %s" if d["works"] < 2 and not d["problems"] else "%s: %d report" + ("" if d["works"] == 1 else "s") + " without a problem with Hisn %s") % (d["ios"], d["works"], d["hisn"])
                    for d in here if d["confirmed"] or d["works"] or not d["problems"]]   # with a problem, two reports would not confirm
            text += ["%s: known problems: %d" % (d["ios"], len(d["problems"])) for d in here if d["problems"]]
            text += ["%s has no switch for %s" % (d["ios"], ", ".join("`%s`" % x for x in d["lacks"])) for d in here if d.get("lacks")]
            thanks = sorted({n for d in here for n in d["from"]})
            text += ["thanks to " + ", ".join("[#%d](%s/issues/%d)" % (n, REPO, n) for n in thanks)] if thanks else []
            cells.append("not supported by Dopamine" if name.startswith("26") and cpu == "arm64" else "; ".join(text) or "[wanted](%s)" % REPORT)
        p("| %s | %s |" % (name, " | ".join(cells)))
    p("\nOn iOS 17 and 18, A8 to A11 only exist in iPads.\n")
    p("### Most wanted reports\n")
    for i, wanted in enumerate(MOST_WANTED, 1):
        p("%d. %s" % (i, wanted))
    p("")


def render_versions(db):
    w, cves = [], db["cves"]
    p = w.append
    is_open = lambda c, v: b.affected(c, v) in ("open", "presumed-open")
    p(navigation("VERSIONS.md"))
    p("# Supported iOS versions\n")
    p("Generated from [`db/hisn-db.json`](../db/hisn-db.json) (%s) with `db/tools/make_coverage.py`. Do not edit manually.\n" % db["generated"])
    p("| iOS | Processors |\n|---|---|")
    for lo, hi, cpu in SUPPORTED:
        p("| %s to %s | %s |" % (lo, hi, cpu))
    p("\nThese are the versions that Dopamine 3 supports. Dopamine also runs on some betas, such as 26.1 beta 1 to 3. Hisn treats a beta like the final release, so it may count CVEs as fixed that are still open. 17.7.12 is not confirmed with Dopamine yet.")
    p("\nHisn was tested on an iPhone 14 with iOS %s. The other entries on this page are based on the published WebKit source of more than 25 releases from 15.0 to 26.0 and on the symbol lists in Apple's SDKs from 15.2 to 26.0 (`python3 tests/compat/symbols.py` repeats this for the patches). The WebKit source for 18.6 to 18.7.1 is not published; those entries follow from 18.5 and 26.0.\n" % TESTED)
    with open(os.path.join(b.DB, "devices.json"), encoding="utf8") as f:
        render_devices(p, json.load(f)["devices"])
    p("## Protections by version\n")
    p("| Protection | From level | %s |\n|---|---|%s" % (" | ".join(BANDS), "---|" * len(BANDS)))
    for name, ids in ROWS:
        ids = ids.split()
        level = MITIGATIONS[ids[0]][1] if ids[0] in MITIGATIONS else {"WEB_SANDBOX_IOKIT": 1, "web.mathml": 4}[ids[0]]   # no line of their own
        p("| %s <!--%s--> | %d | %s |" % (name, " ".join(ids), level, " | ".join(band_cell(ids, band) for band in BANDS)))
    p("\n- yes: all functions and switches that the protection needs exist in this version.")
    p("- iOS: this version does not have the vulnerable code, has Apple's fix or does the same by itself, so Hisn does nothing.")
    p("- \"yes, iOS from 16.5\": yes before iOS 16.5, and iOS from that version on.")
    p("- web: WebKit has its own format list for web pages; other apps are not limited.")
    p("- pages: off in pages; workers have no Web Audio or WebGL in these versions anyway.")
    p("- WebGPU can be turned off from iOS 17.0 on. Link pings cannot be turned off on iOS 26.")
    p("- check: expected to work, but one internal detail was only confirmed elsewhere: private method names on iOS %s, or the layout of the certificate list (needed after 18.1) on macOS 27. If a class or function is missing, Hisn changes nothing there and `hisnctl verify` reports it. `verify` does not detect a different layout of the certificate list or a backup file without a readable path." % TESTED)
    p("- –: not available in this version and not counted.\n")
    p("## CVE counts by version\n")
    p("CVEs that the version lacks Apple's fix for. ⚠️ counts those exploited in the wild.\n")
    p("| iOS | Not fixed | ⚠️ | Level 1: blocked / patched / mitigated | Level 2 | Level 3 | Level 4 |\n|---|---|---|---|---|---|---|")
    last = None
    for v in releases_of(db):
        on = [c for c in cves if is_open(c, v)]
        cell = []
        for l in LEVELS:
            n = collections.Counter(status(c, l, v) for c in on)
            x = collections.Counter(status(c, l, v) for c in on if c["exp"])
            cell.append(three(n, x))
        row = "%d | %d | %s |" % (len(on), sum(c["exp"] for c in on), " | ".join(cell))
        if row != last:
            p("| %s | %s" % (v, row))
        last = row
    p("\nReleases with the same counts as the one before are left out. `python3 db/tools/make_coverage.py --version 17.0` prints every CVE of a version; on a device, use `hisnctl audit --all`.\n")
    p("## CVEs exploited in the wild, by version\n")
    p("fixed: fixed by Apple. **1** to **4**: blocked from this level. **P**: patched at every level. 1+ to 4+: mitigated from this level. general: only general hardening, not counted. no: not covered, needs an iOS update. ?: not stated by Apple. n/a: the vulnerable code is not in this version.\n")
    p("| CVE | Component | %s |\n|---|---|%s" % (" | ".join(VERSIONS), "---|" * len(VERSIONS)))
    for c in sorted((c for c in cves if c["exp"]), key=lambda c: (c["id"].split("-")[1], int(c["id"].split("-")[2]))):
        cells = []
        for v in VERSIONS:
            a = b.affected(c, v)
            if a in ("open", "presumed-open"):
                s = [status(c, l, v) for l in LEVELS]
                cells.append("**%d**" % (s.index("blocked") + 1) if "blocked" in s else "**P**" if "repaired" in s else "%d+" % (s.index("reduced") + 1) if "reduced" in s else "general" if "general" in s else "no")
            else:
                cells.append({"fixed": "fixed", "absent": "n/a"}.get(a, "?"))
        if set(cells) != {"fixed"}:
            p("| %s | %s | %s |" % (link(c).replace("⚠️ ", ""), component(c), " | ".join(cells)))
    return "\n".join(w) + "\n"


def list_version(db, v):
    b.vkey(v)
    signal.signal(signal.SIGPIPE, signal.SIG_DFL)
    for c in db["cves"]:
        if b.affected(c, v) in ("open", "presumed-open"):
            print("%-17s %s %-28s %-36s %s" % (c["id"], "!" if c["exp"] else " ", " ".join(status(c, l, v) for l in LEVELS), c["c"][:36], c["imp"]))


def releases_of(db):
    return sorted({s["ver"] if "." in s["ver"] else s["ver"] + ".0" for s in db["sources"] if re.fullmatch(r"[\d.]+", s["ver"]) and in_scope(s["ver"])} | {lo for lo, _, _ in SUPPORTED} | {hi for _, hi, _ in SUPPORTED}, key=b.vkey)


_used = {}


def used(db, level, want):
    """CVEs exploited in the wild that have this status at this level, on at least one supported version without Apple's fix."""
    if (level, want) not in _used:
        _used[level, want] = {c["id"] for c in db["cves"] if c["exp"] and level and any(status(c, level, v) == want for v in releases_of(db) if b.affected(c, v) in ("open", "presumed-open"))}
    return _used[level, want]


JIT = {"WEB_JIT_OPT_OFF": "JIT_BASELINE", "WEB_JIT_OFF": "JIT_OFF", "WEB_REGEX_JIT_OFF": "JIT_OFF", "WEB_WASM_OFF": "JIT_OFF"}
README_MIN = 5   # a README lists the parts with at least this many covered CVEs


def setting(m, language):
    """The name of a protection in the app, like HisnEntryController in prefs/HisnReportController.m."""
    t = texts(language, "Localizable")
    if m in JIT:
        return t["COUNT_ITEM"].replace("%1$@", t["WEB_JIT"]).replace("%2$@", t[JIT[m]])
    with open(os.path.join(b.DB, "..", "prefs", "HisnLogic.m"), encoding="utf8") as f:
        switches = re.findall(r'\{@"([\w.]+)",\s*@"(\w+)",\s*(?:nil|@"\w+"),\s*@"([A-Z_ ]+)"\}', f.read())
    switches += [(key, "ADV_FIXES", x) for key, x in re.findall(r'X\(\w+,\s*"[^"]*",\s*"([^"]+)",\s*"([^"]+)"', shared("hisn_fixes.h"))]
    key, kind = next((key, kind) for key, kind, ids in switches if m in ids.split())
    name = t[key.replace(".", "_").upper()]
    return t["VD_BY_OFF"].replace("%@", name) if kind == "ADV_ALLOWED" else name


def parts_table(db, language, level):
    own, t = texts(language), texts(language, "Localizable")
    beside = {"ja": "%s（%s）", "zh-Hans": "%s（%s）", "zh-Hant": "%s（%s）", "ko": "%s(%s)"}.get(language, "%s (%s)")
    rows = collections.defaultdict(list)
    for c in db["cves"]:
        if c["id"] in covered(db):
            m = group(c)
            rows[c["part"]].append((c, beside % (setting(m, language), MITIGATIONS[m][1])))
    w = ["| %s | %s | CVE |\n|---|---|---|" % (t["VD_COMPONENT"], beside % (t["ENABLED"], level))]
    for k, found in sorted(rows.items(), key=lambda x: (-len(x[1]), x[0])):
        if len(found) >= README_MIN:
            cs, names = [c for c, _ in found], [x for x, _ in collections.Counter(x for _, x in found).most_common()]
            title = own.get("part." + k) or ", ".join(x for x, _ in collections.Counter(c["c"] for c in cs).most_common(2))
            n = collections.Counter(covered(db)[c["id"]] for c in cs)
            counts = t["COUNT_SEPARATOR"].join(t["COUNT_ITEM"].replace("%1$@", t["ST_" + x.upper()]).replace("%2$@", str(n[x])) for x in ("blocked", "repaired", "reduced") if n[x])
            w.append("| **%s**<br>%s | %s | %s |" % (title, own["part.%s.text" % k], "<br>".join(names), counts))
    return "\n".join(w)


def readme(text, db, language="en"):
    level = re.search(r"^\| ([^|]+) \|.*\n\|[-|]+\n\| 1 ", text, re.M)[1]   # the word in the table of what each level changes
    text, found = re.subn(r"(?s)<!--parts-->.*?<!--/parts-->", lambda _: "<!--parts-->\n\n%s\n\n<!--/parts-->" % parts_table(db, language, level), text)
    assert found == 1, "a README file needs one pair of <!--parts--> and <!--/parts-->"

    def number(m):
        if m.group(1) == "total":
            n = len(db["cves"])
        elif m.group(1).endswith(("covered", "stopped")):   # stopped: blocked or patched; with "x" only those exploited in the wild
            n = sum((c["exp"] or m.group(1)[0] != "x") and c["id"] in covered(db) and (m.group(1).endswith("covered") or covered(db)[c["id"]] != "reduced") for c in db["cves"])
        elif m.group(1).endswith("open"):  # all, or with "xopen" those exploited in the wild
            v, want = m.group(1).split(":")
            n = sum(b.affected(c, v) in ("open", "presumed-open") and (want == "open" or bool(c["exp"])) for c in db["cves"])
        elif m.group(1).startswith("used:"):
            _, level, want = m.group(1).split(":")
            return "<!--%s-->%s<!---->" % (m.group(1), ", ".join(sorted(used(db, int(level), want) - used(db, int(level) - 1, want), key=lambda i: [int(x) for x in i.split("-")[1:]])) or "–")
        else:
            v, level, want = m.group(1).split(":")
            only, want = want[0] == "x", want.removeprefix("x")  # "xblocked": only those exploited in the wild
            n = sum(bool(c["exp"] or not only) and status(c, int(level), v) == want for c in db["cves"] if b.affected(c, v) in ("open", "presumed-open"))
        return "<!--%s-->%d<!---->" % (m.group(1), n)
    return re.sub(r"<!--(total|x?covered|x?stopped|used:[1-4]:\w+|[\d.]+:x?open|[\d.]+:[1-4]:\w+)-->[^<]*<!---->", number, text)


def main():
    root = os.path.normpath(os.path.join(b.DB, ".."))
    db = json.load(open(os.path.join(b.DB, "hisn-db.json"), encoding="utf8"))
    if "--version" in sys.argv:
        return list_version(db, sys.argv[sys.argv.index("--version") + 1])
    want = {OUT: render(db), OUT_OPEN: render_open(db), OUT_VERSIONS: render_versions(db)}
    for f in [os.path.join(root, "README.md")] + sorted(glob.glob(os.path.join(root, "docs", "i18n", "README.*.md"))):
        language = os.path.basename(f).split(".")[1].removesuffix("-BR")
        want[f] = readme(open(f, encoding="utf8").read(), db, "en" if language == "md" else language)
    old = [f for f, text in want.items() if not os.path.exists(f) or open(f, encoding="utf8").read() != text]
    names = ", ".join(os.path.relpath(f, root) for f in old)
    if "--check" in sys.argv:
        if old:
            sys.exit("not up to date: %s. Run python3 db/tools/make_coverage.py" % names)
        print("ok: the CVE lists and the counts in %d README files are up to date" % (len(want) - 3))
        return
    for f in old:
        open(f, "w", encoding="utf8").write(want[f])
    print("written: " + (names or "nothing to change"))


if __name__ == "__main__":
    main()

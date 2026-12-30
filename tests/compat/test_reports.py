#!/usr/bin/env python3
"""Tests of reports.py. usage: python3 tests/compat/test_reports.py"""
import contextlib
import copy
import io
import json
import os
import subprocess
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import reports as r
import make_coverage as mc

r.VERSION = "1.0.0"   # the sample reports below are of 1.0.0
GOOD = """Hisn report 1
hisn 1.0.0
ios 17.0 21A329
device iPhone12,1 arm64e
jailbreak Dopamine=3.0.13
state on
settings level=2
works AIRDROP_ASK BACKUP_FILES BACKUP_RESTORE_OFF IMG_TYPE_ALLOWLIST IMG_VERIFY_DNG IMG_VERIFY_WEBP LOCK_USB MODEL_PREVIEW_OFF MSG_RARE_PREVIEW_OFF MSG_RESEND NET_BROTLI NET_TLS_LEAF TEXT_GLYPHS WEB_COLOR WEB_EXTRAS_OFF WEB_JIT_OPT_OFF WEB_PDF_OFF WEB_SANDBOX_IOKIT WEB_WEBAUDIO_OFF WEB_WEBGL_OFF WEB_XSLT_OFF
not WEB_ANIMATION=ios WEB_HISTORY=ios
missing webGL2EnabledKey
fixes backup.files=0/0/0 msg.resend=1/0/0 net.brotli=12/3/0 net.tls_leaf=15/0/0 text.glyphs=9/0/0
pages active=1
messages active=2
web-on wasm webrtc mathml indexeddb shared-worker webcodecs camera read-file
web-off webgl webgl2 webgpu webaudio xslt encoded-transform broadcast-channel offscreen-canvas suggestion-list speech-input folder-upload pdf-picture
web-odd none
end
"""
fails = []


def check(name, ok):
    if not ok:
        fails.append(name)
        print("FAIL", name)


def bad(text):
    try:
        r.parse(text)
    except r.Bad:
        return True
    return False


def with_(old, new):
    assert old in GOOD, old
    return r.parse(GOOD.replace(old, new))


def on(names, text=GOOD):
    """The same report from a device where these web features are there."""
    for n in names.split():
        text = text.replace("\nweb-on ", "\nweb-on %s " % n) if " %s " % n not in text.split("\nweb-on", 1)[1].split("\nweb-off")[0] else text
    lines = [" ".join(w for w in l.split(" ") if w not in names.split()) if l.startswith("web-off") else l for l in text.split("\n")]
    return "\n".join(lines)


def later(version, text=GOOD):
    """The same report from a later Hisn, whose reports always have the line "blocked"."""
    assert "hisn 1.0.0\n" in text
    return r.parse(text.replace("hisn 1.0.0\n", "hisn %s\n" % version).replace("\nweb-on ", "\nblocked none\nweb-on "))


def refused(what, *args):
    try:
        what(*args)
    except r.Bad as e:
        return str(e)
    return ""


good, empty = r.parse(GOOD), {"schema": 1, "devices": []}
check("a good report", not r.problems(good) and not r.gaps(good))
check("inside a form, with Windows line ends", r.parse("### Report\r\n\r\n```text\r\n" + GOOD.replace("\n", "\r\n") + "```\r\n### Problems\r\n_No response_") == good)
for name, text in {
    "empty": "", "cut": GOOD.replace("end\n", ""), "other form": GOOD.replace("report 1", "report 2"), "line twice": GOOD.replace("state on", "state on\nstate on"),
    "unknown line": GOOD.replace("state on", "state on\nhello you"), "a mention": GOOD.replace("state on", "state @everyone"), "a link": GOOD.replace("state on", "state [a](http://x)"),
    "code": GOOD.replace("state on", "state $(id)"), "html": GOOD.replace("state on", "state <b>"), "no device": GOOD.replace("device iPhone12,1 arm64e\n", ""),
    "strange device": GOOD.replace("iPhone12,1", "Pixel"), "strange processor": GOOD.replace("arm64e", "x86"), "strange version": GOOD.replace("17.0 21A329", "17 x"),
    "a device with another processor": GOOD.replace("iPhone12,1 arm64e", "iPhone12,1 arm64"), "an older device with a newer processor": GOOD.replace("iPhone12,1", "iPhone10,3"),
    "an iPhone that never got this version": GOOD.replace("iPhone12,1 arm64e", "iPhone10,3 arm64"), "a build of another version": GOOD.replace("21A329", "20F66"),
    "a Hisn that does not exist yet": GOOD.replace("hisn 1.0.0", "hisn 99.0.0"), "no processes": GOOD.replace("pages active=1", "pages active=0"), "words for a number": GOOD.replace("pages active=1", "pages active=evil.example"),
    "a result without a number": GOOD.replace("pages active=1", "pages active"), "a patch without numbers": GOOD.replace("net.tls_leaf=15/0/0", "net.tls_leaf"), "two levels": GOOD.replace("level=2", "level=2 level=1"),
    "an own value": GOOD.replace("level=2", "level=2 web.jit=visit.evil.example"), "a reason that is missing": GOOD.replace("WEB_ANIMATION=ios", "WEB_ANIMATION"), "another reason": GOOD.replace("WEB_ANIMATION=ios", "WEB_ANIMATION=evil"),
    "there and not there": GOOD.replace("web-off webgl", "web-off wasm webgl"), "works and does not": GOOD.replace("not WEB", "not WEB_WEBGL_OFF=symbols WEB"), "a feature twice": GOOD.replace("web-on wasm", "web-on wasm wasm"),
    "no level": GOOD.replace("level=2", "level=9"), "too long": GOOD + "x" * r.MAX_TEXT,
    "own words": GOOD.replace("state on", "state on\ntrouble Download it at evil.example"), "an own reason": GOOD.replace("WEB_ANIMATION=ios", "HELLO_YOU=ios"), "an own function": GOOD.replace("webGL2EnabledKey", "hello.example"),
    "an own place": GOOD.replace("state on", "state stopped Evil.dylib+0x1"), "an own setting": GOOD.replace("level=2", "level=2 hello=1"), "an unknown patch": GOOD.replace("net.brotli=", "net.evil="),
    "an own feature": GOOD.replace("web-odd none", "web-odd hello"), "an own number": GOOD.replace("12/3/0", "12/3/x"),
    "a word with something behind it": GOOD.replace("missing webGL2EnabledKey", "missing webGL2EnabledKey=see.example.invalid/x")}.items():
    check("refused: " + name, bad(text))
check("a function with another name", "`WEB_WEBGL_OFF` is not active" in r.problems(r.parse(GOOD.replace(" WEB_WEBGL_OFF", "").replace("not WEB_ANIMATION=ios", "not WEB_WEBGL_OFF=symbols WEB_ANIMATION=ios")))[0])
check("a patch that could not be installed", len(r.problems(with_("15/0/0", "15/0/2"))) == 1)
check("a feature that should be gone", "`webgl`" in r.problems(r.parse(on("webgl")))[0])
check("the same feature, allowed by the person", not r.problems(r.parse(on("webgl").replace("level=2", "level=2 web.webgl=1"))))
check("no switch in this version", not r.problems(r.parse(on("pdf-picture encoded-transform").replace("17.0 21A329", "15.1 19B74"))))
check("a broken ordinary page", r.problems(with_("web-odd none", "web-odd webp text")) == ["web feature test: `webp` does not work", "web feature test: `text` does not work"])
check("stopped by the crash guard", "`HisnWeb.dylib+0x1f0`" in r.problems(with_("state on", "state stopped HisnWeb.dylib+0x1f0"))[0])
check("what is not covered", len(r.gaps(r.parse(GOOD.replace("messages active=2", "messages none").replace("state on", "state off")))) == 2 and not r.problems(with_("state on", "state off")) and len(r.gaps(with_("web-on ", "services old=1\nweb-on "))) == 1)

# A line holds only what Hisn writes on it: none may carry a person's own words into the answer or the list.
for name, text in {"words after stopped": GOOD.replace("state on", "state stopped visit-evil-example-now"), "a place behind another state": GOOD.replace("state on", "state on HisnWeb.dylib+0x1"),
                   "a state Hisn does not have": GOOD.replace("state on", "state stopped-by-me"), "an own jailbreak": GOOD.replace("jailbreak Dopamine=3.0.13", "jailbreak visit evil.example now"),
                   "words as a jailbreak version": GOOD.replace("Dopamine=3.0.13", "Dopamine=evil.example"), "an own service": GOOD.replace("web-on ", "services visit-evil.example=1\nweb-on "),
                   "a service beside the count": GOOD.replace("web-on ", "services old=1 visit=1\nweb-on ")}.items():
    check("refused: " + name, bad(text))
for name, text in {"another jailbreak": GOOD.replace("Dopamine=3.0.13", "other"), "off": GOOD.replace("state on", "state off"), "disabled": GOOD.replace("state on", "state disabled"),
                   "safe mode": GOOD.replace("state on", "state safe-mode"), "stopped without a place": GOOD.replace("state on", "state stopped"), "old services": GOOD.replace("web-on ", "services old=12\nweb-on ")}.items():
    check("read: " + name, not bad(text))

# The private diagnostic file, pasted where everybody can read it: say so, never count it.
PRIVATE = "Hisn diagnostic 1\nnote private\nreport " + GOOD.replace("\n", "\nreport ", GOOD.count("\n") - 1) + "end lines=40\n"
for name, text in {"the whole file": PRIVATE, "in the form": "### Report\r\n\r\n```text\r\n" + PRIVATE.replace("\n", "\r\n") + "```\r\n", "without its first lines": PRIVATE.split("note private\n")[1],
                   "without the report in it": "Hisn diagnostic 1\nnote private\nend lines=3\n", "next to a public report": GOOD + PRIVATE, "too long for a report": PRIVATE + "x" * r.MAX_TEXT}.items():
    check("private file: " + name, "private diagnostic file" in refused(r.parse, text))
# as it arrives when quoted, listed or copied with other spaces, direction marks or line ends
for name, text in {"quoted": "> " + PRIVATE.replace("\n", "\n> "), "quoted under a report": GOOD + "> " + PRIVATE.replace("\n", "\n> "), "as a list": "- " + PRIVATE.replace("\n", "\n- "),
                   "no-break spaces": PRIVATE.replace(" ", "\u00a0"), "direction marks": PRIVATE.replace("\n", "\u200e\n"), "isolated": "\u2067" + PRIVATE.replace("\n", "\u2069\n\u2067"),
                   "old line ends": PRIVATE.replace("\n", "\r"), "in backticks": "`" + PRIVATE.replace("\n", "`\n`")}.items():
    check("private file: " + name, "private diagnostic file" in refused(r.parse, text))
check("a mention of the file is not the file", "private" not in refused(r.parse, "The Hisn diagnostic file stays empty") and not bad("Is the Hisn diagnostic 1 of use?\n" + GOOD))
# A mention of the file, however it is set, is not the file: a second line of it has to follow.
for name, text in {"its first line in backticks": "Its first line is:\n\n`Hisn diagnostic 1`\n\nDo not post it here.", "in bold": "**Hisn diagnostic 1**\nwhat does this button do?",
                   "a list item": "- Hisn diagnostic 1\n- the public report", "a line of a question": "Where do I find the\nHisn diagnostic 1?", "a list with a report": "- Hisn diagnostic 1\n- report sent through the private form",
                   "bold, then a report": "**Hisn diagnostic 1**\n\nreport sent through the private form, thanks", "much space": "Hisn diagnostic 1" + "\n" * 60000}.items():
    check("not the file: " + name, not r.pasted(text))

# The bot's warning (pasted.yml): a comment of its own for the private file in an issue or in a comment.
URL = "https://github.com/x/y/issues/1#issuecomment-2"
def bot(command, body, before=None, comment=True):
    """What `command` prints for a new issue or comment, or for one edited from `before`."""
    event = {"action": "opened" if before is None else "edited", "issue": {"body": GOOD if comment else body}}
    if comment:
        event["comment"] = {"body": body, "html_url": URL}
    if before is not None:
        event["changes"] = {} if before == "unchanged" else {"body": {"from": None if before == "null" else before}}
    with tempfile.TemporaryDirectory() as tmp, contextlib.redirect_stdout(io.StringIO()) as out:
        with open(os.path.join(tmp, "event.json"), "w", encoding="utf8") as f:
            json.dump(event, f)
        code = r.main([command, "--event", f.name])
    return out.getvalue() if code == 0 else "exit %d: %s" % (code, out.getvalue())
def warned(body, before=None, comment=True):
    return bot("warn", body, before, comment)
mark = getattr(r, "MARK", "no mark yet")
for name, said in {"a comment": warned(PRIVATE), "quoted": warned("> " + PRIVATE.replace("\n", "\n> ")), "added by an edit": warned(PRIVATE, "one moment"),
                   "an issue": warned(PRIVATE, comment=False), "added to an issue": warned(PRIVATE, GOOD, comment=False),
                   "added to an issue without text": warned(PRIVATE, "null", comment=False)}.items():
    check("warned: " + name, said.startswith(mark) and "private diagnostic file" in said and "advisories/new" in said and "iPhone" not in said)
check("the warning names the comment, or the issue", URL in warned(PRIVATE) and "issue" in warned(PRIVATE, comment=False) and URL not in warned(PRIVATE, comment=False))
for name, said in {"words": warned("Same here"), "a report": warned(GOOD), "a mention": warned("Send the Hisn diagnostic 1 in private"), "empty": warned(""), "no text": warned(None),
                   "already warned": warned(PRIVATE + "thanks", PRIVATE), "the file is taken out": warned("removed", PRIVATE), "an edit that left the text": warned(PRIVATE, "unchanged"),
                   "an issue with a report": warned(GOOD, comment=False), "a new title": warned(PRIVATE, "unchanged", comment=False)}.items():
    check("not warned: " + name, said == "")
check("the answer to a report leaves the private file to the warning", bot("check", PRIVATE, comment=False) == "" and bot("check", GOOD + PRIVATE, comment=False) == ""
      and bot("check", GOOD, comment=False).startswith("**iOS 17.0"))
pasted_yml = os.path.join(r.ROOT, ".github", "workflows", "pasted.yml")
pasted_yml = r.source(pasted_yml) if os.path.exists(pasted_yml) else ""
check("the bot reads issues and comments for the private file", all(part in pasted_yml for part in ("\n  issues:", "\n  issue_comment:", "reports.py warn --event", "!github.event.issue.pull_request",
      "contains(github.event.comment.body || github.event.issue.body, 'Hisn')")))
report_yml = r.source(".github", "workflows", "report.yml")
check("an edited report does not replace a warning", 'startswith("%s") | not' % mark in report_yml and "--edit-last" not in report_yml)
check("no empty answer is posted", '[ -s "$RUNNER_TEMP/answer.md" ] || exit 0' in report_yml)

gone = "wasm webrtc mathml indexeddb shared-worker webcodecs"
level4 = GOOD.replace("level=2", "level=4").replace(gone + " camera", "camera").replace("web-off ", "web-off " + gone + " ").replace("works ", "works LOCK_SCREEN_OFF WEB_JIT_OFF WEB_LDM_NATIVE WEB_WASM_OFF WEB_WEBRTC_OFF ")
check("a good report at level 4", not r.problems(r.parse(level4)) and not r.gaps(r.parse(level4)))
check("a switch of Lockdown Mode that this version does not have yet", not r.problems(r.parse(on("indexeddb webcodecs", level4).replace("17.0 21A329", "16.3 20D47")))
      and not r.problems(r.parse(on("webcodecs", level4).replace("17.0 21A329", "16.4.1 20E252"))) and len(r.problems(r.parse(on("indexeddb webcodecs", level4)))) == 2)
check("a setting that iOS did not accept", "`web.native_lockdown` could not be set" in r.problems(r.parse(level4.replace("level=4", "level=4 web.native_lockdown=0\nunapplied web.native_lockdown")))[0])
check("settings that are not in use yet", len(r.gaps(with_("state on", "state on\nunapplied web.webgl"))) == 1)
check("a patch that is not active anywhere", "`net.tls_leaf` is not active in any process" in r.problems(with_("net.tls_leaf=15/0/0 ", ""))[0] and len(r.problems(with_("15/0/0 text.glyphs=9/0/0", "0/0/0 text.glyphs=0/0/0"))) == 2)
check("a patch whose process did not run", not r.problems(with_("msg.resend=1", "msg.resend=0")) and "`msg.resend`" in r.describe(with_("msg.resend=1", "msg.resend=0"), empty) and "`msg.resend`" not in r.describe(good, empty))
check("a function that only a higher level needs", "`WEB_WEBRTC_OFF`, used at a higher level" in r.problems(with_("missing ", "higher WEB_WEBRTC_OFF=symbols\nmissing "))[0])
check("weaker than level 1", "`text.glyphs`, `web.jit`" in r.gaps(with_("level=2", "level=2 web.jit=full text.glyphs=0 web.webgl=1"))[0] and not r.gaps(r.parse(GOOD.replace("level=2", "level=1 web.webgl=0 web.jit=off").replace("works ", "works WEB_JIT_OFF WEB_WASM_OFF "))))
stopped = GOOD.replace("state on", "state stopped HisnWeb.dylib+0x1f0").replace("pages active=1", "pages off=1").replace("messages active=2", "messages none")
stopped = on("webgl", stopped)
check("stopped, as such a phone says it", len(r.problems(r.parse(stopped))) == 1 and not r.gaps(r.parse(stopped)))
partial = GOOD.replace("pages active=1", "pages partial=2").replace("state on", "state on\ntrouble features")
check("partly active is an answer too", len(r.problems(r.parse(partial))) == 1 and not r.gaps(r.parse(partial)))
devices = copy.deepcopy(empty)
r.add(devices, r.parse(stopped), 1)
r.add(devices, r.parse(partial.replace("messages active=2", "messages none")), 2)
check("both are counted as problems", len(devices["devices"][0]["problems"]) == 2 and not devices["devices"][0]["confirmed"])
longest = GOOD
for name, words in r.vocabulary().items():
    if name in ("not", "trouble", "missing", "web-odd", "web-on"):
        line = " ".join(w + ("=symbols" if name == "not" else "") for w in sorted(words))
        longest = "\n".join(l for l in longest.split("\n") if not l.startswith(name + " ")).replace("\nend", "\n%s %s\nend" % (name, line))
longest = "\n".join("web-off none" if l.startswith("web-off ") else l for l in longest.split("\n") if not l.startswith("works "))
check("the longest answer fits into a comment on GitHub", 5000 < len(r.describe(r.parse(longest), empty)) < 65536)
devices = copy.deepcopy(empty)
r.add(devices, good, 7)
for name, text in {"a line is gone": GOOD.replace("web-odd none\n", ""), "the protections are gone": "\n".join(l for l in GOOD.split("\n") if not l.startswith("works")),
                   "one protection is gone": GOOD.replace(" TEXT_GLYPHS", ""), "the web line is cut": GOOD.replace(" folder-upload pdf-picture", ""), "no feature at all": GOOD.replace(GOOD[GOOD.index("web-on"):GOOD.index("web-odd")], "web-on none\nweb-off none\n")}.items():
    check("shortened: " + name, r.SHORTENED in r.gaps(r.parse(text)) and "missing; copy" in refused(r.add, copy.deepcopy(empty), r.parse(text), 1))
no_switch = GOOD.replace(" AIRDROP_ASK", "").replace("level=2", "level=2\nunapplied airdrop.ask")
check("an iOS without AirDrop's switch", not r.problems(r.parse(no_switch)) and not r.gaps(r.parse(no_switch)) and "has no switch for" in r.describe(r.parse(no_switch), empty))
check("AirDrop's switch did not stay on", "`airdrop.ask` could not be set" in r.problems(r.parse(no_switch.replace("not WEB", "not AIRDROP_ASK=library WEB")))[1])
no_devices = copy.deepcopy(empty)
check("the version keeps that gap", r.add(no_devices, r.parse(no_switch), 1)["lacks"] == ["airdrop.ask"] and json.loads(r.dump(no_devices)) == no_devices)
for name, ios, device, counts in (("iPhone 14 on 18.0", "18.0 22A3354", "iPhone14,7 arm64e", False), ("iPhone XS on 18.7.1", "18.7.1 22H31", "iPhone11,2 arm64e", True), ("iPad 7 on 18.0", "18.0 22A3354", "iPad7,11 arm64", True), ("iPad 7 on 26.0", "26.0 23A341", "iPad7,11 arm64", False),
                                  ("iPad Pro with A12Z on 26.0", "26.0 23A341", "iPad8,9 arm64e", True), ("iPhone X on 16.7.10", "16.7.10 20H350", "iPhone10,3 arm64", True), ("a version that does not exist", "99.9 99Z9", "iPhone12,1 arm64e", False), ("a beta", "17.0 21A5277j", "iPhone12,1 arm64e", False)):
    x = r.parse(GOOD.replace("17.0 21A329", ios).replace("iPhone12,1 arm64e", device))
    check("can be counted: " + name, (r.uncounted(x) is None) == counts and (counts or (refused(r.add, copy.deepcopy(empty), x, 1) and r.uncounted(x) in r.describe(x, empty))))
two_builds = copy.deepcopy(empty)
r.add(two_builds, good, 1)
check("one version with two builds", r.add(two_builds, with_("17.0 21A329", "17.0 21A326"), 2)["confirmed"] and two_builds["devices"][0]["build"] == "21A326 21A329")
check("every ordinary part of the test page is known", r.ORDINARY >= {"png", "jpeg", "gif", "webp", "numbers"} and len(r.FEATURES) == 20 and r.problems(with_("web-odd none", "web-odd jpeg")))
check("one report does not confirm a version", not r.confirmed(devices))
try:
    r.add(devices, good, 7)
    check("the same issue counts once", False)
except r.Bad:
    pass
r.add(devices, r.parse(GOOD.replace("iPhone12,1", "iPhone11,8")), 9)
d = devices["devices"][0]
check("two do", r.confirmed(devices, "17.0", "arm64e") == [d] and d["models"] == ["iPhone11,8", "iPhone12,1"] and d["works"] == 2 and d["from"] == [7, 9])
check("the levels", d["levels"] == [2])
r.VERSION = "3.0.0"   # as if these versions were published
old, d = d, r.add(devices, later("2.0.0"), 10)
check("a newer Hisn starts counting again", d["hisn"] == "2.0.0" and not d["confirmed"] and d["works"] == 1 and d["models"] == ["iPhone12,1"] and d["levels"] == [2])
check("the older confirmation stays, named with its version", old is not d and old["confirmed"] and old["hisn"] == "1.0.0" and old["works"] == 2 and r.cell(devices, good) is d and len(devices["devices"]) == 2)
try:
    r.add(devices, good, 14)
    check("an older Hisn is not counted any more", False)
except r.Bad:
    pass
r.add(devices, later("2.0.0", GOOD.replace("15/0/0", "15/0/2")), 11)
check("a problem ends it", len(d["problems"]) == 1 and not d["confirmed"])
r.add(devices, later("3.0.0"), 15)
check("the next Hisn starts again", not d["problems"] and not d["confirmed"] and d["works"] == 1)
try:
    r.add(devices, r.parse(GOOD.replace("messages active=2", "messages none")), 12)
    check("an incomplete report is not counted", False)
except r.Bad:
    pass
r.add(devices, r.parse(GOOD.replace("17.0 21A329", "15.8.6 19H402").replace("iPhone12,1 arm64e", "iPhone9,1 arm64")), 13)
check("sorted by version", [(x["ios"], x["hisn"]) for x in devices["devices"]] == [("15.8.6", "1.0.0"), ("17.0", "1.0.0"), ("17.0", "3.0.0")])
r.VERSION = r.version_of(r.source("control"))
check("a data-only package is the same Hisn", r.version_of("Package: x\nVersion: 1.0.0-1\n") == "1.0.0" == r.version_of("Version: 1.0.0\n"))
check("written and read again", json.loads(r.dump(devices)) == devices)
real = r.load()
check("db/devices.json", r.dump(real) == open(r.DEVICES, encoding="utf8").read() and all(set(x) - {"lacks", "developer"} == {"ios", "build", "cpu", "models", "hisn", "levels", "works", "confirmed", "problems", "from"} for x in real["devices"]))
check("the developer's test is recorded", any("developer" in x for x in real["devices"] if (x["ios"], x["cpu"]) == ("16.5", "arm64e")))
check("one line for each version, processor and Hisn", len({(x["ios"], x["cpu"], x["hisn"]) for x in real["devices"]}) == len(real["devices"]))
check("every confirmation in db/devices.json has its evidence", all(x.get("developer") == x["hisn"] or (x["works"] >= r.ENOUGH and not x["problems"]) for x in r.confirmed(real)))
# Else the page shows a test of the developer without a model or level, and the next report erases what was written by hand.
check("hisn is not older than the developer's test", all(r.vkey(x.get("developer", "0")) <= r.vkey(x["hisn"]) for x in real["devices"]))

# A confirmation belongs to the Hisn version that was tried.
two = copy.deepcopy(empty)
r.VERSION = "1.1.0"
r.add(two, good, 1)
check("reports of an older Hisn do not confirm", not r.add(two, r.parse(GOOD.replace("iPhone12,1", "iPhone11,8")), 2)["confirmed"])
older = r.describe(good, two)
check("the answer says that an older Hisn cannot confirm", "older" in older and "Hisn 1.1.0" in older and "First report" not in older and "of 2" not in older)
kept = {"schema": 1, "devices": []}
r.VERSION = "1.0.0"
r.add(kept, good, 1), r.add(kept, good, 2)
r.VERSION = "1.1.0"
said = r.describe(with_("hisn 1.0.0", "hisn 1.1.0"), kept)
check("an older confirmation is not called a confirmation of this version", "already confirmed" not in said and "First report" in said and "Hisn 1.1.0" in said)
late = r.add(kept, r.parse(GOOD.replace("iPhone12,1", "iPhone11,8")), 3)
check("a late report of the older Hisn keeps its confirmation", late["confirmed"] and late["works"] == 3)
check("a late problem withdraws it", not r.add(kept, r.parse(GOOD.replace("15/0/0", "15/0/2")), 4)["confirmed"])
newer = r.describe(with_("hisn 1.0.0", "hisn 1.1.0"), two)
check("the answer does not count reports of another version", "of 2" not in newer and "First report" in newer and "Hisn 1.1.0" in newer)
r.VERSION = "1.0.0"

# The developer's own test stays when a person reports a problem; a confirmation by reports does not.
HERE = GOOD.replace("17.0 21A329", "16.5 20F66").replace("iPhone12,1", "iPhone14,7")
FAILS = HERE.replace("15/0/0", "15/0/2")
def tested():
    return {"schema": 1, "devices": [{"ios": "16.5", "build": "20F66", "cpu": "arm64e", "models": ["iPhone14,7"], "hisn": "1.0.0", "levels": [1], "works": 0, "confirmed": True, "problems": [], "from": [], "developer": "1.0.0"}]}
mine = tested()
c = r.add(mine, r.parse(FAILS.replace("iPhone14,7", "iPhone15,2")), 21)
check("a report does not remove the developer's test", c["confirmed"] and c["problems"] and c["developer"] == c["hisn"])
check("a problem report does not add its model to a confirmed line", c["models"] == ["iPhone14,7"])
check("the developer's test does not count as a report", r.add(tested(), r.parse(HERE), 22)["works"] == 1)
both = tested()
r.add(both, r.parse(HERE.replace("iPhone14,7", "iPhone15,2")), 30)
users = copy.deepcopy(empty)
r.add(users, r.parse(HERE), 23)
r.add(users, r.parse(HERE), 24)
check("one problem report withdraws the confirmation by reports", not r.add(users, r.parse(FAILS), 25)["confirmed"])

said = r.describe(r.parse(HERE), mine)
check("the answer to a tested version with a problem says both", "developer's test" in said and "a problem is recorded" in said and "already confirmed" not in said)
broken = copy.deepcopy(empty)
for n, text in enumerate((FAILS, HERE, HERE, HERE), 40):
    r.add(broken, r.parse(text), n)
said = r.describe(r.parse(HERE), broken)
check("no count towards two after a problem", "of 2" not in said and "reports cannot confirm" in said)
MISSING = HERE.replace("not WEB_ANIMATION=ios", "not WEB_XSLT_OFF=library WEB_ANIMATION=ios").replace(" WEB_XSLT_OFF\n", "\n")
missing = r.parse(MISSING)
check("a missing file of Hisn is not counted", "Reinstall" in refused(r.add, copy.deepcopy(users), missing, 45) and "Reinstall" in r.describe(missing, empty))
check("nor one that only a higher level needs", "Reinstall" in refused(r.add, copy.deepcopy(empty), r.parse(HERE.replace("missing ", "higher WEB_WEBRTC_OFF=library\nmissing ")), 46))

def page(devices):
    out = []
    mc.render_devices(out.append, devices["devices"])
    return "\n".join(out)
check("the page shows the developer's test and the problem", "**16.5 confirmed** with Hisn 1.0.0" in page(mine) and "tested by the developer" in page(mine) and "16.5: known problems: 1" in page(mine))
check("a model from a report is not shown as tested by the developer", "tested by the developer" not in page(both) and "the developer's test and 1 report)" in page(both))
check("the page shows withdrawn reports without a wrong total", "16.5: 2 reports without a problem with Hisn 1.0.0" in page(users) and "16.5 confirmed" not in page(users))
check("the page promises no count after a problem", "of 2" not in page(broken).split("### Most")[0] and "16.5: 3 reports without a problem" in page(broken))
only = copy.deepcopy(empty)
r.add(only, r.parse(FAILS), 47)
check("the page names only the problem when there is nothing else", "reports without a problem with" not in page(only) and "16.5: known problems: 1" in page(only))
one = copy.deepcopy(empty)
r.add(one, r.parse(HERE), 26)
check("the page names the version of one report", "16.5: 1 of 2 reports with Hisn 1.0.0" in page(one))

# Text in the field for problems stops counting until a person has read it.
def form(field, report=GOOD):
    return "### Report\n\n```text\n%s\n```\n\n### Problems\n\n%s\n" % (report, field)
check("an empty Problems field", not r.parse(form("_No response_"))["notes"])
noted = r.parse(form("Safari crashes"))
check("the answer says that the text is read first", noted["notes"] and "read" in r.describe(noted, empty))
check("text in the Problems field is not counted", "read it first" in refused(r.add, copy.deepcopy(empty), noted, 27))
check("also not when the report shows a problem itself", "read it first" in refused(r.add, copy.deepcopy(empty), r.parse(form("Safari crashes", FAILS)), 27))
check("a heading inside the field does not hide the text", r.parse(form("### Safari\n\ncrashes"))["notes"])
check("counted after reading", r.add(copy.deepcopy(empty), noted, 27, True)["works"] == 1)
check("a bug report describes a problem", r.parse("### What happens, and what did you expect?\n\nA site is blank\n\n### Report\n\n```text\n%s\n```\n" % GOOD)["notes"])
for name, body in {"above the report": form("_No response_", "Safari crashes\n" + GOOD), "below the report": form("_No response_", GOOD + "Safari crashes"),
                   "above the form": "Safari crashes\n\n" + form("_No response_"), "without the form": "Safari crashes\n\n" + GOOD,
                   "under a changed heading": form("Safari crashes").replace("### Problems", "## Problems"), "in a second report": form("_No response_", GOOD + GOOD)}.items():
    check("text " + name + " is read first", r.parse(body)["notes"] and "read it first" in refused(r.add, copy.deepcopy(empty), r.parse(body), 29))
check("a report alone needs no reading", not good["notes"] and not r.parse(form("_No response_").replace("\n", "\r\n"))["notes"])
check("the answer does not hide that there is text", "No problems found.\n" not in r.describe(noted, empty))
version_form = r.source(".github", "ISSUE_TEMPLATE", "version.yml")
check("the fields have these names in the form", all('label: "%s"' % n in version_form for n in ("Report", "Problems")))
with tempfile.TemporaryDirectory() as tmp:
    real_path, r.DEVICES = r.DEVICES, os.path.join(tmp, "devices.json")
    with open(r.DEVICES, "w", encoding="utf8") as f:
        f.write(r.dump(empty))
    body = os.path.join(tmp, "body.md")
    with open(body, "w", encoding="utf8") as f:
        f.write(form("All good"))
    with contextlib.redirect_stdout(io.StringIO()):
        codes = [r.main(["add", "28", body]), r.main(["add", "28", body, "--notes-read"])]
    check("add --notes-read on the command line", codes == [3, 0] and r.load()["devices"][0]["from"] == [28])
    r.DEVICES = real_path
# Reports of Hisn 1.0.0 to 1.0.2 have no line "blocked": they are read and counted as before.
r.VERSION = "1.0.2"
OLD = GOOD.replace("hisn 1.0.0", "hisn 1.0.2").replace("17.0 21A329", "16.5 20F66").replace("iPhone12,1", "iPhone14,7")
every = "`WEB_WEBGL_OFF` is not active: a WebKit function was not found by name"
worse = OLD.replace(" WEB_WEBGL_OFF", "").replace("not WEB_ANIMATION=ios", "not WEB_WEBGL_OFF=symbols WEB_ANIMATION=ios").replace("15/0/0", "15/0/2").replace("messages active=2", "messages not_loaded=1\ntrouble features hooks")
check("an old report gives the same sentences", r.problems(r.parse(worse)) == [every, "the patch `net.tls_leaf` could not be installed in its library", "failed component: `features`", "failed component: `hooks`", "messages with the result `not_loaded`"])
check("and the same gaps", r.gaps(r.parse(OLD.replace("messages active=2", "messages none").replace("state on", "state on\nunapplied web.webgl"))) ==
      ["the last settings change was not applied yet; wait a moment and create the report again", "close and reopen Messages, then create the report again"])
# names that an old report lacks on a healthy 16.5, and one that iOS needs but no protection asks for
OLD_MISSING = OLD.replace("missing webGL2EnabledKey", "missing webGPUEnabledKey FrameLoader.loadInSameDocument mathMLEnabledKey")
said = r.describe(r.parse(OLD_MISSING), empty)
check("an old report is not held for a missing name", "Look before counting" not in said and r.add(copy.deepcopy(empty), r.parse(OLD_MISSING), 1)["works"] == 1)
check("names that this iOS does not need are set apart", "Not needed on this iOS, nothing to do: `webGPUEnabledKey`, `FrameLoader.loadInSameDocument`" in said
      and "WebKit functions not found by name: `mathMLEnabledKey`" in said and "No problems found in what was tested.\n" in said)
check("the names that no protection asks for", r.UNASKED == {"mathMLEnabledKey", "sharedWorkerEnabledKey", "isFontBinaryAllowed"})

# The new form: the line "blocked" is always there.
NEW = OLD.replace("\nweb-on ", "\nblocked none\nweb-on ")
new = r.parse(NEW)
check("a good report of the new form", not r.problems(new) and not r.gaps(new) and not r.look(new) and "No problems found in what was tested.\n" in r.describe(new, empty) and "Firmware of this device" not in r.describe(new, empty))
for name, text in {"a count of an unknown thing": NEW.replace("blocked none", "blocked evil=1"), "pictures of an unknown kind": NEW.replace("blocked none", "blocked pictures.evil=1"),
                   "a count of zero": NEW.replace("blocked none", "blocked net.tls_leaf=0"), "a count that is too long": NEW.replace("blocked none", "blocked net.tls_leaf=1000000"),
                   "none and a count": NEW.replace("blocked none", "blocked none net.tls_leaf=1"), "a count twice": NEW.replace("blocked none", "blocked net.brotli=1 net.brotli=2"),
                   "a patch with many programs as not loaded": NEW.replace("\npages", "\nfix-not-loaded net.tls_leaf\npages"), "a patch not loaded twice": NEW.replace("\npages", "\nfix-not-loaded msg.resend msg.resend\npages"),
                   "own words as a patch": NEW.replace("\npages", "\nfix-not-loaded evil.example\npages"), "trouble of an unknown kind": NEW.replace("\nblocked", "\ntrouble evil.hooks\nblocked"),
                   "an unknown trouble": NEW.replace("\nblocked", "\ntrouble pages.evil\nblocked")}.items():
    check("refused: " + name, bad(text))
for word in ("rwx", "settings-mismatch", "every-web-font-refused"):
    check("HCore.m writes the word " + word, '@"%s"' % word in r.source("tool", "HCore.m") and word in r.vocabulary()["trouble"])

parted = r.parse(NEW.replace("\nblocked", "\ntrouble apps.types messages.hooks pages.rwx\nblocked"))
check("trouble says where", r.problems(parted) == ["failed component: `types` in other apps", "failed component: `hooks` in messaging", "failed component: `rwx` in web pages"])
gone_ = NEW.replace("msg.resend=1/0/0", "msg.resend=0/0/0").replace("\npages", "\nfix-not-loaded msg.resend\npages")
said = r.describe(r.parse(gone_), empty)
check("a patch that its program does not have", r.problems(r.parse(gone_)) == ["the patch `msg.resend` is missing from its program: HisnFix is not loaded there"]
      and "Choicy" in said and "imagent" in said and "`msg.resend`: no running" not in said)
check("but not while Hisn is off", not r.problems(r.parse(gone_.replace("state on", "state safe-mode"))))

held = r.parse(NEW.replace("blocked none", "blocked pictures.messages=3 net.tls_leaf=2"))
said = r.describe(held, empty)
check("refused data is not a failure but needs a look", not r.problems(held) and len(r.look(held)) == 2 and "No protection failed, but something needs a look.\n" in said
      and "Look before counting:\n- Hisn refused data: pictures in messaging: 3\n  - Next:" in said and "hisnctl check FILE" in said and "`shared/hisn_verify.c`" in said and "`fixes/fix_tls.c`" in said)
check("it is counted only after a look", "needs a look" in refused(r.add, copy.deepcopy(empty), held, 1) and r.add(copy.deepcopy(empty), held, 1, True)["works"] == 1)
meant = r.parse(NEW.replace("blocked none", "blocked web.color=4 media.models=1 backup.restore=1 web.history=2"))
check("what a patch is there to refuse needs no look", not r.look(meant) and "Refused as intended: `web.color`: 4" in r.describe(meant, empty) and r.add(copy.deepcopy(empty), meant, 1)["works"] == 1)
unasked = r.parse(NEW.replace("missing webGL2EnabledKey", "missing webGPUEnabledKey mathMLEnabledKey isFontBinaryAllowed"))
check("a needed name that no protection asks for needs a look", [s.split()[0] for s, _, _ in r.look(unasked)] == ["`mathMLEnabledKey`", "`isFontBinaryAllowed`"] and "read it first" not in refused(r.add, copy.deepcopy(empty), unasked, 1) and "needs a look" in refused(r.add, copy.deepcopy(empty), unasked, 1))

# Lines that are gone
for name, text in {"a later Hisn without the line": OLD.replace("hisn 1.0.2", "hisn 1.0.3"), "a patch that is not loaded, without the line": gone_.replace("blocked none\n", ""),
                   "trouble of the new form, without the line": NEW.replace("\nblocked none", "\ntrouble pages.rwx")}.items():
    r.VERSION = "1.0.3"
    check("shortened: " + name, r.SHORTENED in r.gaps(r.parse(text)))
check("a later Hisn with the line", not r.gaps(r.parse(NEW.replace("hisn 1.0.2", "hisn 1.0.3"))))
r.VERSION = "1.0.2"

# A search that gave nothing is not 27 renames.
ALL = sorted(r.vocabulary()["missing"])
none_found = NEW.replace("missing webGL2EnabledKey", "missing " + " ".join(ALL)).replace(" WEB_WEBGL_OFF", "").replace("not WEB_ANIMATION=ios", "not WEB_WEBGL_OFF=symbols WEB_ANIMATION=ios")
said = r.describe(r.parse(none_found), empty)
check("all names are missing", len(ALL) == 27 and said.count("All 27 WebKit functions are missing") == 1 and "not renames" in said and "`tool/HSymbols.m`" in said
      and "Not needed on this iOS" not in said and "closest name" not in said and r.problems(r.parse(none_found)) == [every])

# Why a patch was not tried
for name, text, want in (("waiting", NEW.replace("12/3/0", "0/116/0"), "- `net.brotli`: waiting for its library in 116 processes"),
                         ("not running", NEW.replace("msg.resend=1", "msg.resend=0"), "- `msg.resend`: no running process had it"),
                         ("a backup", NEW, "- `backup.files`: no running process had it; it can only be tested during a backup")):
    check("not tested: " + name, want in r.describe(r.parse(text), empty))
check("an old Hisn cannot tell", "cannot tell this from a program without the patch" in r.describe(r.parse(OLD.replace("msg.resend=1", "msg.resend=0")), empty)
      and "cannot tell" not in r.describe(r.parse(NEW.replace("msg.resend=1", "msg.resend=0")), empty))
said = r.describe(r.parse(NEW.replace("12/3/0", "0/0/1").replace("msg.resend=1/0/0", "msg.resend=0/0/1")), empty)
check("a failed patch is a problem, not untested", "`net.brotli`:" not in said and "`msg.resend`:" not in said and "could not be installed" in said)

# What to do next, for every problem: each file that is named exists.
def worst(text=NEW):
    w = r.vocabulary()
    broken = text.replace("state on", "state on").replace("15/0/0 text.glyphs=9/0/0", "0/0/1 text.glyphs=0/0/0").replace("12/3/0", "0/0/2").replace("msg.resend=1/0/0", "msg.resend=0/0/0")
    broken = broken.replace("\npages active=1", "\nfix-not-loaded msg.resend lock.usb backup.restore\npages not_loaded=999999 rwx=999999 unknown=999999 rwx_unknown=999999")
    broken = broken.replace("\nblocked none", "\ntrouble %s\nunapplied web.native_lockdown lock.screen airdrop.ask\nblocked %s" % (" ".join(sorted(w["trouble"])), " ".join("%s=999999" % k for k in sorted(w["blocked"] - {"none"}))))
    broken = "\n".join(l for l in broken.split("\n") if not l.startswith(("works ", "not ", "missing ", "web-on ", "web-off ", "web-odd ")))
    return broken.replace("\nend", "\nnot %s\nmissing %s\nweb-on %s\nweb-off none\nweb-odd %s\nweb-stopped yes\nend" % (" ".join(k + "=symbols" for k in sorted(w["not"])), " ".join(ALL[1:]), " ".join(sorted(r.FEATURES)), " ".join(sorted(r.ORDINARY))))
w = r.parse(worst())
said = r.describe(w, empty)
files = r.re.findall(r"`((?:shared|web|media|fixes|tool|prefs)/[\w./+-]+)`", said)
check("every file that is named exists", len(set(files)) > 12 and all(os.path.exists(os.path.join(r.ROOT, f)) for f in files))
own = [s for s, next_, _ in r.findings(w) if not next_.startswith(r.FOLLOWS)]
check("every problem has a next step, or stands under what explains it", all(next_ for _, next_, _ in r.findings(w)) and len(r.findings(w)) == len(r.problems(w)) and said.count("  - Next: ") >= len(own)
      and all("\n- %s (" % s in said.split("Follows from the above")[1] for s in r.problems(w) if s not in own))
check("two failed hooks point at the hooking library", said.count("ElleKit") == 1)
check("the firmware commands are there when a step needs them", "ipsw download ipsw --device iPhone14,7 --build 20F66 --urls" in said and "--dmg sys" in said)
ios15 = r.describe(r.parse(NEW.replace("16.5 20F66", "15.8.3 19H386").replace("15/0/0", "15/0/2")), empty)
check("iOS 15 has its libraries in the other image", "--dmg sys" not in ios15 and "--dmg fs" in ios15)
crash = r.describe(r.parse(NEW.replace("state on", "state stopped HisnWeb.dylib+0x1f0")), empty)
check("the crash place becomes a command", "atos -o HisnWeb.dylib.dSYM -arch arm64e --offset 0x1f0" in crash and "dSYM kept for Hisn 1.0.2" in crash)
check("the longest answer of the new form fits into a comment on GitHub", len(said) < 65536)
run = subprocess.run([sys.executable, "-I", "-B", os.path.join(r.ROOT, "tests", "compat", "reports.py"), "check"], input=NEW, capture_output=True, text=True)
check("it runs as the workflow runs it", run.returncode == 0 and run.stdout.startswith("**iOS 16.5"))
# Counted lines hold only names: "none" alone says that a line is empty.
for name, text in {"none with a count": NEW.replace("blocked none", "blocked none=1"), "pages with a count of none": NEW.replace("pages active=1", "pages none=1"),
                   "a refused resend, which is not public": NEW.replace("blocked none", "blocked msg.resend=1"), "a refused USB change, which is not public": NEW.replace("blocked none", "blocked lock.usb=1")}.items():
    check("refused: " + name, bad(text))
run = subprocess.run([sys.executable, "-I", "-B", os.path.join(r.ROOT, "tests", "compat", "reports.py"), "check"], input=NEW.replace("blocked none", "blocked none=1"), capture_output=True, text=True)
check("an answer and no traceback for it", run.returncode == 3 and "cannot be read" in run.stdout)


def form_of(*changes, text=NEW):
    for old, new_ in changes:
        assert old in text, old
        text = text.replace(old, new_, 1)
    return r.parse(text)


def answer(x):
    return r.describe(x, empty)


def step_of(x, part):
    """(next step, files) of the finding whose sentence has `part`."""
    found = [(step, files) for sentence, step, files in r.findings(x) if part in sentence]
    assert len(found) == 1, (part, r.problems(x))
    return found[0]


def follows(x, part):
    return step_of(x, part)[0].startswith("nothing of its own") and not step_of(x, part)[1]


def trouble(words):
    return ("\nblocked", "\ntrouble %s\nblocked" % words)


said = r.describe(r.parse(form("A message could not be sent again", NEW)), empty)
check("a described problem: the report does not hold refused resends", "`sudo hisnctl verify`" in said and "`msg.resend`" in said and "never in a public report" in said
      and "never in a public report" not in answer(new))

# The hint at the hooking library: one failed function, or changes that are not hooks, are not two.
check("one hook in two kinds is one", "ElleKit" not in answer(form_of(trouble("messages.hooks pages.hooks"))))
check("changed methods are not hooks", "ElleKit" not in answer(form_of(("msg.resend=1/0/0", "msg.resend=0/0/1 lock.usb=0/0/1"))))
both = answer(form_of(trouble("pages.hooks"), ("9/0/0", "0/0/2")))
check("the hint comes first", both.count("ElleKit") == 1 and both.index("ElleKit") < both.index("Problems:"))
ALL_GONE = (("missing webGL2EnabledKey", "missing " + " ".join(ALL)), ("12/3/0", "12/3/0 web.color=0/0/2 web.history=0/0/2"))
check("patches without their function say nothing about hooks", "ElleKit" not in answer(form_of(*ALL_GONE)))

# A process with other settings although it started after the change: opening it again gives the same.
odd = form_of(("pages active=1", "pages outdated=1"), ("messages active=2", "messages outdated=2"), trouble("pages.settings-mismatch"))
check("no close and reopen where it cannot help", r.gaps(odd) == ["close and reopen Messages, then create the report again"] and r.problems(odd))

# One fault, one next step. The sentences stay, so db/devices.json keeps the same ones.
AUDIO = (("WEB_WEBAUDIO_OFF ", ""), ("not WEB_ANIMATION=ios", "not WEB_WEBAUDIO_OFF=symbols WEB_ANIMATION=ios"), ("missing webGL2EnabledKey", "missing webAudioEnabledKey"),
         trouble("pages.features"), ("web-on wasm", "web-on webaudio wasm"), ("webgpu webaudio", "webgpu"))
gone_audio = form_of(*AUDIO)
said = answer(gone_audio)
check("a function that is gone: one step", len(r.problems(gone_audio)) == 3 and said.count("  - Next: ") == 1 and follows(gone_audio, "`features`") and follows(gone_audio, "`webaudio` is still")
      and "switch was accepted" not in said and said.index("`WEB_WEBAUDIO_OFF` is not active") < said.index("Follows from the above") < said.index("failed component: `features`"))
MATH = level4.replace("hisn 1.0.0", "hisn 1.0.2").replace("17.0 21A329", "16.5 20F66").replace("iPhone12,1", "iPhone14,7").replace("\nweb-on ", "\nblocked none\ntrouble pages.features\nweb-on mathml ").replace("web-off wasm webrtc mathml ", "web-off wasm webrtc ").replace("missing webGL2EnabledKey", "missing mathMLEnabledKey")
math = r.parse(MATH)
step, files = step_of(math, "`mathml` is still")
check("a gone function behind a web feature is its step", "`mathMLEnabledKey`" in step and "`web.mathml` rows" in step and "shared/hisn_symcache.c" in files and follows(math, "`features`")
      and not r.look(math) and "(above)" not in answer(math) and "switch was accepted" not in answer(math))
untold = r.parse(MATH.replace("web-on mathml ", "web-on ").replace("web-off wasm webrtc ", "web-off wasm webrtc mathml "))
step, files = step_of(untold, "`features`")
check("without the web test the failed part names the function", "`mathMLEnabledKey`" in step and "shared/hisn_symcache.c" in files and not r.look(untold))
NO_GL2 = ("missing webGL2EnabledKey", "missing webGPUEnabledKey")   # a name that 16.5 does not need
real_one = form_of(NO_GL2, text=on("webgl", NEW))
check("a switch that has no effect is still said", "switch was accepted" in step_of(real_one, "`webgl` is still")[0] and "Not in effect" in answer(real_one) and "`WEB_WEBGL_OFF`" in answer(real_one).split("Not in effect")[1])
jit = form_of(("level=2", "level=3"), ("works ", "works WEB_JIT_OFF WEB_WASM_OFF "), ("pages active=1", "pages rwx=4"))
said = answer(jit)
check("JIT still on: WebAssembly follows", follows(jit, "`wasm` is still") and "compare how JavaScriptCore reads" in step_of(jit, "`rwx`")[0]
      and all("`%s`" % m in said.split("Not in effect")[1].split("\n")[0] for m in ("WEB_JIT_OFF", "WEB_WASM_OFF")))
unloaded = form_of(NO_GL2, text=on("webgl webgl2 webaudio", NEW.replace("pages active=1", "pages not_loaded=2")))
check("features without HisnWeb follow", all(follows(unloaded, "`%s` is still" % n) for n in ("webgl", "webgl2", "webaudio")))
two_of_one = form_of(NO_GL2, text=on("webgl webgl2", NEW))
check("one setting, one step", answer(two_of_one).count("  - Next: ") == 1 and len(r.problems(two_of_one)) == 2)
nothing = form_of(*ALL_GONE, ("WEB_WEBGL_OFF ", ""), ("not WEB_ANIMATION=ios", "not WEB_WEBGL_OFF=symbols WEB_ANIMATION=ios"), trouble("pages.features"), ("web-on wasm", "web-on webgl wasm"), ("web-off webgl ", "web-off "))
check("without any function, one step for all", answer(nothing).count("Next: ") == 1 and follows(nothing, "`WEB_WEBGL_OFF`"))
check("without any function, what follows has no step", follows(nothing, "`features`") and follows(nothing, "`webgl` is still") and follows(nothing, "`web.color` could not") and follows(nothing, "`web.history` could not"))

locked = form_of(("level=2", "level=4"), ("missing ", "missing sharedWorkerEnabledKey isFontBinaryAllowed "), text=on("indexeddb shared-worker", NEW))
check("a function of another part of Lockdown Mode is not the cause", "switch was accepted" in step_of(locked, "`indexeddb` is still")[0]
      and "`sharedWorkerEnabledKey`" in step_of(locked, "`shared-worker` is still")[0])
# The step fits the kind of patch and what the numbers say.
failed = form_of(("9/0/0", "0/1/19"), ("msg.resend=1/0/0", "msg.resend=0/0/1"))
check("a method cannot refuse a hook", "hook was refused" in step_of(failed, "`text.glyphs` could not")[0] and "hook was refused" not in step_of(failed, "`msg.resend` could not")[0])
check("a failed patch is not also a patch that is nowhere", follows(failed, "`text.glyphs` is not active in any"))
moved = form_of(("15/0/0", "0/26/0"))
check("a library that never came", step_of(moved, "`net.tls_leaf` is not")[1] == ("fixes/fix_tls.c",) and "fixes/HisnFix.plist" in step_of(form_of(("15/0/0", "0/0/0")), "`net.tls_leaf` is not")[1])
step, files = step_of(r.parse(gone_), "is missing from its program")
check("tweaks off: nothing to change first", not files and "fixes/HisnFix.plist" in step and "`MSG_RESEND`" in answer(r.parse(gone_)).split("Not in effect")[1])
check("a healthy report has no such list", "Not in effect" not in answer(new))

# Image hooks
sms = form_of(("messages active=2", "messages partial=2"), trouble("messages.hooks"))
check("web pages hooked them, so the functions are there", "hisnctl verify" in step_of(sms, "`hooks`")[0] and "media.verify` rows" not in step_of(sms, "`hooks`")[0])
check("everywhere: look at the firmware", "media.verify` rows" in step_of(form_of(("pages active=1", "pages partial=1"), trouble("messages.hooks pages.hooks")), "`hooks` in messaging")[0])
first = form_of(("messages active=2", "messages partial=2"), trouble("messages.hooks messages.no-image-hook"))
check("not one image hook", len(r.problems(first)) == 1 and "`CGImageSourceCreateWithData`" in step_of(first, "`hooks`")[0])
check("that word alone is still read", r.problems(form_of(trouble("messages.no-image-hook"))) == ["failed component: `no-image-hook` in messaging"] and answer(form_of(trouble("messages.no-image-hook"))))
check("HVerify.m writes the names of the services", all('@"%s"' % n in r.source("tool", "HVerify.m") for n in getattr(r, "SERVICES", ["?"])))
check("HCore.m writes the word no-image-hook", '@"no-image-hook"' in r.source("tool", "HCore.m") and "no-image-hook" in r.vocabulary()["trouble"])

# The font check
refusing = form_of(trouble("pages.every-web-font-refused"))
check("a function that is there but answers differently", "compare" in step_of(refusing, "every-web-font")[0] and "firmware.py on this build" not in step_of(refusing, "every-web-font")[0])
check("a function that is gone", "web.native_lockdown` rows" in step_of(form_of(trouble("pages.every-web-font-refused"), ("missing ", "missing isFontBinaryAllowed ")), "every-web-font")[0])

# A missing file of Hisn
no_media = form_of(("IMG_VERIFY_DNG IMG_VERIFY_WEBP ", ""), ("not WEB_ANIMATION=ios", "not IMG_VERIFY_DNG=library IMG_VERIFY_WEBP=library WEB_ANIMATION=ios"), ("messages active=2", "messages not_loaded=2"))
said = answer(no_media)
check("a missing file: named, one step", said.count("  - Next: ") == 1 and "`HisnMedia.dylib`" in said and "Choicy" not in said and follows(no_media, "`not_loaded`"))

# What the settings and "works" do not say
refused_lock = form_of(("level=2", "level=4 lock.screen=0\nunapplied lock.screen"))
check("a 0 that Hisn wrote", "not the person's choice" in step_of(refused_lock, "`lock.screen` could not")[0])
off = form_of(("state on", "state stopped HisnWeb.dylib+0x1f0"))
check("works while Hisn is off", "nothing under `works` was in effect" in answer(off) and "nothing under `works`" not in answer(new))
check("a later build with the same number", "exact build" in step_of(off, "turned itself off")[0] and "exact build" not in r.findings(r.parse(OLD.replace("state on", "state stopped HisnWeb.dylib+0x1f0")))[0][1])

# What was not tested, and what a count of pictures means
said = answer(new)
check("how to check the backup patches without a device, in their line", "`firmware.py --programs` compares" in said and "signatures" in said and "--build" not in said)
check("the commands are not there twice", answer(form_of(("15/0/0", "15/0/2"))).count("--build 20F66 --urls") == 1)
said = answer(form_of(("blocked none", "blocked pictures.messages=49")))
check("pictures: tries, both files, and only if it is a bug", "one file can count many times" in said and "`shared/hisn_imageio.c`" in said and "  - If it is a bug: " in said and "  - Change: " not in said)
r.VERSION = r.version_of(r.source("control"))

# Nothing could be inspected: the lines about patches say nothing about fixes/.
blind = form_of(("pages active=1", "pages unknown=3"), ("messages active=2", "messages unknown=2"), ("15/0/0 ", "0/0/0 "), ("9/0/0", "0/0/0"), ("msg.resend=1", "msg.resend=0"))
said = answer(blind)
check("nothing inspected: one step", said.count("  - Next: ") == 1 and follows(blind, "`net.tls_leaf` is not") and follows(blind, "`text.glyphs` is not") and "`tool/HRemote.m`" in said and "fixes/" not in said)
check("nothing inspected: nothing is said about the patches", "no running process had it" not in said and "Not in effect" not in said and "`msg.resend`: no process could be inspected" in said)
check("nothing inspected: the sentences stay", len(r.problems(blind)) == 4)
step = step_of(form_of(("level=2", "level=3"), ("works ", "works WEB_JIT_OFF WEB_WASM_OFF "), ("pages active=1", "pages rwx=2")), "`rwx`")[0]
check("writable code: other tweaks are asked about first", "other tweaks" in step and step.index("other tweaks") < step.index("web.jit"))

# Text that describes a failure the report does not show.
said = answer(r.parse(form("Messages closes when I open a chat", NEW.replace("messages active=2", "messages none"))))
check("what to ask about the text", "Advanced" in said and "Lockdown Mode" in said and ".ips" in said and "Advanced" not in answer(new))
check("Messages that closes is not to be opened again", "do not have it opened again" in said and "`messages none`" in said)
check("no general questions beside a shown problem", "Lockdown Mode" not in answer(r.parse(form("broken", NEW.replace("15/0/0", "15/0/2")))))

# A network service without the patches.
BARE = NEW.replace("\npages", "\nservices-without-fix apsd nsurlsessiond\npages")
if not bad(BARE):
    x = r.parse(BARE)
    said = answer(x)
    check("services without the patches need a look", not r.problems(x) and len(r.look(x)) == 1 and "`apsd`, `nsurlsessiond`" in said and "Choicy" in said and "`NET_TLS_LEAF`" in said.split("Not in effect")[-1].split("\n")[0])
    check("and are counted only after it", "needs a look" in refused(r.add, copy.deepcopy(empty), x, 1))
    check("but not while Hisn is off", not r.look(r.parse(BARE.replace("state on", "state off"))))
    r.VERSION = "1.0.2"
    check("shortened: the services line without the line blocked", r.SHORTENED in r.gaps(r.parse(BARE.replace("blocked none\n", ""))))
    r.VERSION = r.version_of(r.source("control"))
else:
    check("the services line is read", False)
check("refused: another service", bad(BARE.replace("apsd", "evil")))
check("refused: a service twice", bad(BARE.replace("apsd nsurlsessiond", "apsd apsd")))

check("a waiting patch names its file", "`fixes/fix_brotli.c`" in answer(form_of(("12/3/0", "0/8/0"))))
step, files = step_of(form_of(("pages active=1", "pages active=1 not_loaded=2")), "`not_loaded`")
check("a web process that is not in the filter", "hisnctl verify" in step and "bundle id" in step and "`program`" not in step and files == ("web/HisnWeb.plist",))
step = step_of(off, "turned itself off")[0]
check("how to tell the build of a crash", "exact build" in step and ".ips" in step and "dwarfdump --uuid" in step)
check("the private form is not in the middle of a sentence", "never in the issue; it applies the settings again" in step_of(refused_lock, "`lock.screen` could not")[0])

# A function that is gone is named in the step of its protection, and one function is one step.
color = form_of((" WEB_COLOR", ""), ("not WEB_ANIMATION=ios", "not WEB_COLOR=symbols WEB_ANIMATION=ios"), ("missing webGL2EnabledKey", "missing RemoteGraphicsContextGLProxy.setDrawingBufferColorSpace"))
step, files = step_of(color, "`WEB_COLOR` is not active")
check("the step names the function", "`RemoteGraphicsContextGLProxy.setDrawingBufferColorSpace`" in step and files == ("shared/hisn_symcache.c", "fixes/fix_color.c"))
one = form_of(("16.5 20F66", "15.1 19B74"), (" WEB_WEBAUDIO_OFF", ""), (" WEB_WEBGL_OFF", ""), ("not WEB_ANIMATION=ios", "not WEB_WEBAUDIO_OFF=symbols WEB_WEBGL_OFF=symbols WEB_ANIMATION=ios"), ("missing webGL2EnabledKey", "missing WebPage.updatePreferences"))
check("one function behind two protections is one step", answer(one).count("  - Next: ") == 1 and "`WebPage.updatePreferences` was not found" in answer(one))

# What cannot make the part "features" fail is not its cause.
higher = form_of(("missing webGL2EnabledKey", "missing peerConnectionEnabledKey"), ("missing ", "higher WEB_WEBRTC_OFF=symbols\nmissing "), trouble("pages.features"))
check("a function of a higher level does not explain it", not follows(higher, "`features`") and "peerConnection" not in step_of(higher, "`features`")[0])
for name, changes in (("with its protection named", (("not WEB_ANIMATION=ios", "not WEB_EXTRAS_OFF=symbols WEB_ANIMATION=ios"), ("WEB_EXTRAS_OFF ", ""))), ("alone", ())):
    x = form_of(*changes, ("missing webGL2EnabledKey", "missing directoryUploadEnabledKey"), trouble("pages.features"))
    check("a rarely used feature does not explain it, " + name, not follows(x, "`features`") and "directoryUpload" not in step_of(x, "`features`")[0])

# A web feature follows only from a part that can explain it.
for name, x, feature in (("shared workers", form_of(("level=2", "level=4"), trouble("pages.shared"), text=on("indexeddb", NEW)), "`indexeddb`"),
                         ("rarely used features", form_of(NO_GL2, trouble("pages.extras"), text=on("webgl", NEW)), "`webgl`"),
                         ("another switch's function", form_of(("missing webGL2EnabledKey", "missing webAudioEnabledKey"), trouble("pages.features"), text=on("webgl", NEW)), "`webgl`")):
    check("not explained by " + name, "switch was accepted" in step_of(x, feature + " is still")[0])

# The functions of one part of Lockdown Mode are named in its step, and are not also "for no protection".
for gone_name, word in (("sharedWorkerEnabledKey", "shared"), ("isFontBinaryAllowed", "every-web-font-refused")):
    x = form_of(("level=2", "level=4"), ("missing ", "missing %s " % gone_name), trouble("pages." + word))
    check("its function is named: " + word, "`%s`" % gone_name in step_of(x, "`%s`" % word)[0] and not r.look(x))
both = form_of(("level=2", "level=4"), ("missing ", "missing sharedWorkerEnabledKey "), trouble("pages.shared"), text=on("shared-worker", NEW))
check("the web test says it once", follows(both, "`shared` in") and answer(both).count("web.native_lockdown` rows") == 1 and not r.look(both))
x = r.parse(none_found.replace("level=2", "level=4").replace("\nblocked", "\ntrouble pages.every-web-font-refused pages.features pages.shared\nblocked"))
check("without any function, shared workers and fonts follow too", all(follows(x, "`%s`" % w) for w in ("features", "shared", "every-web-font-refused")))

check("refused: an id that fails now and at a higher level", bad(NEW.replace("not WEB_ANIMATION=ios", "higher WEB_WEBGL_OFF=library\nnot WEB_WEBGL_OFF=symbols WEB_ANIMATION=ios").replace(" WEB_WEBGL_OFF\n", "\n").replace(" WEB_WEBGL_OFF ", " ")))

probe = open(os.path.join(r.ROOT, "prefs", "Resources", "probe.html"), encoding="utf8").read()
check("every feature of the test page is known by the same name", all(f"  {n}:" in probe or f"  '{n}':" in probe for n in r.OFF))
seen = r.re.search(r"for \(NSString \*result in @\[([^\]]*)\]\) seen \|=", r.source("prefs", "HisnCompatController.m"))
check("the Settings page and reports.py name the same results", seen and set(r.re.findall(r'@"(\w+)"', seen[1])) == r.SEEN)
check("the answer has no word that the report did not check", "@" not in r.describe(good, empty) and "http" not in r.describe(good, empty))
print("reports: %s" % ("%d failed" % len(fails) if fails else "passed"))
sys.exit(bool(fails))

#!/usr/bin/env python3
"""Tests of reports.py. usage: python3 tests/compat/test_reports.py"""
import contextlib
import copy
import io
import json
import os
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
old, d = d, r.add(devices, with_("hisn 1.0.0", "hisn 2.0.0"), 10)
check("a newer Hisn starts counting again", d["hisn"] == "2.0.0" and not d["confirmed"] and d["works"] == 1 and d["models"] == ["iPhone12,1"] and d["levels"] == [2])
check("the older confirmation stays, named with its version", old is not d and old["confirmed"] and old["hisn"] == "1.0.0" and old["works"] == 2 and r.cell(devices, good) is d and len(devices["devices"]) == 2)
try:
    r.add(devices, good, 14)
    check("an older Hisn is not counted any more", False)
except r.Bad:
    pass
r.add(devices, r.parse(GOOD.replace("1.0.0", "2.0.0").replace("15/0/0", "15/0/2")), 11)
check("a problem ends it", len(d["problems"]) == 1 and not d["confirmed"])
r.add(devices, with_("hisn 1.0.0", "hisn 3.0.0"), 15)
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
probe = open(os.path.join(r.ROOT, "prefs", "Resources", "probe.html"), encoding="utf8").read()
check("every feature of the test page is known by the same name", all(f"  {n}:" in probe or f"  '{n}':" in probe for n in r.OFF))
seen = r.re.search(r"for \(NSString \*result in @\[([^\]]*)\]\) seen \|=", r.source("prefs", "HisnCompatController.m"))
check("the Settings page and reports.py name the same results", seen and set(r.re.findall(r'@"(\w+)"', seen[1])) == r.SEEN)
check("the answer has no word that the report did not check", "@" not in r.describe(good, empty) and "http" not in r.describe(good, empty))
print("reports: %s" % ("%d failed" % len(fails) if fails else "passed"))
sys.exit(bool(fails))

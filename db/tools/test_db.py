#!/usr/bin/env python3
"""Checks for hisn-db.json, ioc.json and the version logic. Run: python3 db/tools/test_db.py"""
import collections
import glob
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import build_db as b  # noqa: E402

db = json.load(open(os.path.join(b.DB, "hisn-db.json"), encoding="utf8"))
ioc = json.load(open(os.path.join(b.DB, "ioc.json"), encoding="utf8"))

# version compare
assert b.vkey("16.7.10") > b.vkey("16.7.9") > b.vkey("16.7") == b.vkey("16.7.0")
assert b.vkey("26.0") > b.vkey("18.7.13")
for bad in ("", "16.", "16.5.1(a)", "x", "16.5;1"):
    try:
        b.vkey(bad)
    except ValueError:
        pass
    else:
        raise AssertionError(bad)

# affected()
two = {"fix": {"16": "16.7.10", "18": "18.0"}}
assert b.affected(two, "16.7.9") == "open"
assert b.affected(two, "16.7.10") == b.affected(two, "16.7.11") == "fixed"
assert b.affected(two, "17.0") == b.affected(two, "15.4.1") == "presumed-open"
assert b.affected(two, "18.0") == b.affected(two, "26.0") == "fixed"
assert b.affected({"fix": {"16": "16.7.10"}}, "17.0") == "unknown"
assert b.affected({"fix": {"16": "16.4"}}, "17.0") == "fixed"
assert b.affected({"fix": {"18": "18.4"}, "absent": "16.5"}, "16.5") == b.affected({"fix": {"16": "16.4"}, "absent": "16.5"}, "15.0") == "absent"
assert b.affected({"fix": {"18": "18.4"}, "absent": "16.5"}, "16.6") == "presumed-open"

# the same number of levels as the library
assert re.search(r"#define HISN_LEVELS (\d)", open(os.path.join(b.DB, "..", "shared", "hisn_policy.h"), encoding="utf8").read())[1] == str(len(b.LEVELS)) == max(b.LEVELS), \
    "HISN_LEVELS in shared/hisn_policy.h and LEVELS in db/tools/build_db.py must name the same levels"

# schema
assert db["schema"] == 1 and re.fullmatch(r"\d{4}-\d\d-\d\d", db["generated"]), "hisn-db.json: rebuild it with db/tools/build_db.py"
ids = [c["id"] for c in db["cves"]]
assert len(ids) == len(set(ids)), "listed twice: %s; rebuild hisn-db.json" % sorted({i for i in ids if ids.count(i) > 1})
assert not db.get("missing"), "advisories that were not downloaded: %s; run fetch_advisories.py again, then rebuild" % db.get("missing")
assert not db.get("empty"), "advisories without any CVE: %s; Apple may have changed the page layout, see parse_folder() in build_db.py" % db.get("empty")
words = set(re.findall(r'^"([^"]+)" = ', open(os.path.join(b.DB, "..", "prefs", "Resources", "en.lproj", "CVE.strings"), encoding="utf8").read(), re.M))
parts = json.load(open(os.path.join(b.DB, "parts.json"), encoding="utf8"))
strange = {i for k in ("cves", "impacts", "bugs", "vias") for i in parts[k]} - set(ids)
assert not strange, "parts.json names CVEs that are not in hisn-db.json: %s" % sorted(strange)
for text, bug in (("A use-after-free issue was addressed with improved memory management.", "uaf"),
                  ("An out-of-bounds write issue was addressed with improved bounds checking.", "oob_write"),
                  ("The issue was addressed with improved memory handling.", "memory"),
                  ("The issue was addressed with improved checks.", "unknown"), ("", "unknown")):
    assert b.explain.bug_of(text) == bug, "explain.py: %r is now %s, not %s" % (text, b.explain.bug_of(text), bug)
assert b.explain.bug_of("This issue was addressed with improved checks.", "A type confusion issue could lead to memory corruption") == "type"
assert b.explain.impact_more("An app may be able to corrupt coprocessor memory", "Kernel code execution") == "Memory corruption"
assert b.explain.via_of("Processing maliciously crafted web content may lead to arbitrary code execution", "WebKit", "web") == "web"
assert b.explain.via_of("An app may be able to execute arbitrary code with kernel privileges", "Kernel", "kernel") == "app"
assert b.explain.part_of("CVE-2099-0001", "WebKit", "web", ["WEB_WEBGL_OFF"], parts) == "web_webgl"   # a new CVE still gets a text
assert b.explain.part_of("CVE-2099-0001", "New Component", "app", [], parts) == "system"
# nothing that Apple does not say: a fix is not a kind of bug, and a component is not an attack path
for text, bug in (("This issue was addressed with improved state management.", "unknown"),
                  ("This issue was addressed through improved state management.", "unknown"),
                  ("A session management issue was addressed with improved checks.", "unknown"),
                  ("A logic issue was addressed with improved state management.", "logic"),
                  ("An issue in the handling of group membership was resolved with improved logic.", "logic")):
    assert b.explain.bug_of(text) == bug, "explain.py: %r is now %s, not %s" % (text, b.explain.bug_of(text), bug)
for impact, bug in (("Visiting a website may leak sensitive data", "permission"), ("The original page may be read", "permission"),
                    ("Loading a malicious iframe may lead to a cross-site scripting attack", "origin")):
    assert b.explain.bug_of("A permissions issue was addressed with additional restrictions.", impact, True) == bug, "explain.py: web permission bug, %r" % impact
MEDIA = "Processing a maliciously crafted media file may lead to unexpected app termination or corrupt process memory"
for impact, comp, surface, via in ((MEDIA, "Model I/O", "image", "file"), (MEDIA, "CoreText", "font", "file"), (MEDIA, "ImageIO", "image", "image"),
                                   ("A remote attacker may be able to cause unexpected app termination", "SceneKit", "image", "network"),
                                   ("A remote user may be able to cause kernel code execution", "AppleAVD", "media", "network"),
                                   ("A remote attacker may be able to cause a denial of service", "Wi-Fi", "wireless", "network"),
                                   ("A remote attacker may be able to cause a denial-of-service", "Messages", "message", "message")):
    assert b.explain.via_of(impact, comp, surface) == via, "explain.py: %s, %r is now %r, not %s" % (comp, impact, b.explain.via_of(impact, comp, surface), via)
# single CVEs where the rules or the old notes said more than Apple and webkit-evidence.json do
said = {c["id"]: c for c in db["cves"]}
for key, want, listed in (("part", "webkit", "2022-32888 2023-40447 2023-41976 2023-43010 2025-24213 2025-31238 2026-20652 2026-43735"),
                       ("part", "math", "2022-22633 2026-28991"),
                       ("part", "web_js", "2024-27834"),   # its fix changes several compilers and the interpreter
                       ("via", None, "2021-30992 2021-30998 2022-22643 2023-23498 2023-40445 2024-23219 2024-23228 2024-54503 2025-31253 "
                                     "2025-43454 2025-43542 2026-65414 2026-112500")):
    for cid in ("CVE-" + x for x in listed.split()):
        assert said[cid].get(key) == want, "%s: %s is %r, not %r; see parts.json" % (cid, key, said[cid].get(key), want)
scanned = {e["src"] for k in ("sha256", "paths", "processes") for e in ioc[k] if not e.get("legit")}
for c in db["cves"]:
    cid = c["id"]
    assert re.fullmatch(r"CVE-\d{4}-\d{4,7}", cid) and c["c"] and c["fix"], "%s: bad id, component or fixed version; check parse_folder() in build_db.py" % cid
    for k, v in c["fix"].items():
        assert v.split(".")[0] == k and b.vkey(v), "%s: fixed version %s is listed under iOS %s; check build() in build_db.py" % (cid, v, k)
    assert c["surface"] in b.SURFACES, "%s: unknown surface %s; add it to SURFACES in build_db.py" % (cid, c["surface"])
    assert set(c["m"]) <= set(b.MITS), "%s: unknown protection %s; add it to MITS in build_db.py" % (cid, sorted(set(c["m"]) - set(b.MITS)))
    assert isinstance(c["exp"], bool), "%s: `exp` must be true or false" % cid
    for kind in ("part", "bug", "imp"):
        assert "%s.%s.text" % (kind, c[kind]) in words, "%s: no text for %s.%s; add it to every prefs/Resources/*.lproj/CVE.strings" % (cid, kind, c[kind])
    assert "via" not in c or "via." + c["via"] in words, "%s: no text for via.%s; add it to every CVE.strings" % (cid, c["via"])
    assert set(c["s"]) == set(b.LEVELS) and set(c["s"].values()) <= set(b.STATUS), "%s: needs one status of %s for each level, has %s" % (cid, b.STATUS, c["s"])
    if c["surface"] in ("kernel", "driver"):
        assert set(c["s"].values()) <= {"none", "detect"}, "%s: Hisn does not change the kernel or drivers, so only none or detect is possible; correct its entry" % cid
    if "absent" in c:
        assert b.vkey(c["absent"]) and c.get("conf") in ("high", "medium"), "%s: `absent` needs `conf` high or medium in its entry" % cid
    if "conf" not in c and c["m"] != ["WEB_XSLT_OFF"]:
        assert "blocked" not in c["s"].values(), "%s: blocked needs an entry in webkit-evidence.json or overrides.json" % cid
    assert "specific" not in c, "%s: `specific` stays in the evidence files; rebuild hisn-db.json" % cid
    traces = any(m.startswith("SCAN_") for m in c["m"])
    assert traces == bool(scanned & set(c.get("camp", ()))), "%s: traces count only for campaigns with entries in ioc.json, which has %s; rebuild hisn-db.json" % (cid, sorted(scanned))
    assert traces or "detect" not in c["s"].values(), "%s: detect without SCAN_IOC; correct its entry" % cid

# evidence: the form of an entry, and the same statuses, but never blocked on low confidence or without a fix commit
TIERS = {"dfg", "ftl", "b3/air", "baseline", "llint/interpreter", "yarr", "wasm", "jsc-runtime", "gc/heap", "webgl/angle", "canvas", "webaudio",
         "webrtc", "media", "dom", "css/layout", "svg", "policy", "networking", "webkit-ipc/gpu-process", "other"}
ev_path = os.path.join(b.DB, "webkit-evidence.json")
ov_path = os.path.join(b.DB, "overrides.json")
index = {c["id"]: c for c in db["cves"]}
if os.path.exists(ev_path):
    manual = json.load(open(ov_path, encoding="utf8")) if os.path.exists(ov_path) else {}
    for cid, e in manual.items():
        assert len(e.get("why", "")) <= 240, "overrides.json, %s: `why` is longer than 240 characters; build_db.py cuts it there" % cid
    for cid, e in json.load(open(ev_path, encoding="utf8")).items():
        here = "webkit-evidence.json, %s: " % cid
        assert not {"commit", "files", "tiers", "m", "s", "why", "conf"} - set(e), here + "add %s" % sorted({"commit", "files", "tiers", "m", "s", "why", "conf"} - set(e))
        assert e["conf"] in ("high", "medium", "low"), here + "`conf` must be high, medium or low"
        assert not e["commit"] or re.fullmatch(r"[0-9a-f]{12}|[0-9a-f]{40}", e["commit"]), here + "`commit` must be 12 or 40 hex digits, or null"
        assert set(e["s"]) == set(b.LEVELS) and set(e["s"].values()) <= set(b.STATUS), here + "`s` needs one status of %s for each level" % (b.STATUS,)
        assert set(e["m"]) <= set(b.MITS), here + "unknown protection %s; the names are in MITS in build_db.py" % sorted(set(e["m"]) - set(b.MITS))
        assert set(e["tiers"]) <= TIERS, here + "unknown tier %s; the names are in db/README.md" % sorted(set(e["tiers"]) - TIERS)
        assert e["why"].strip(), here + "`why` must describe the bug and why the status follows from it"
        assert len(e["why"]) <= 240, here + "`why` is %d characters; build_db.py cuts it at 240" % len(e["why"])
        if cid not in index or cid in manual:
            continue
        assert not e.get("bz") or index[cid].get("bz") in (None, e["bz"]), here + "Apple lists Bugzilla number %s, the entry has %s; correct `bz`" % (index[cid].get("bz"), e["bz"])
        weak = e["conf"] == "low" or not e.get("commit")
        want = {k: "reduced" if weak and v == "blocked" else v for k, v in e["s"].items()}
        if not e.get("specific", "").strip():
            want = {k: "general" if v == "reduced" else v for k, v in want.items()}
        if e["m"] == ["WEB_JIT_OFF"] and index[cid]["imp"].startswith("Crash") and "blocked" not in e["s"].values():
            want = {k: "none" for k in want}
        if "SCAN_IOC" in index[cid]["m"]:
            want = {k: "detect" if v == "none" else v for k, v in want.items()}
        assert index[cid]["s"] == want, here + "the entry means %s, but hisn-db.json has %s; rebuild it with build_db.py" % (want, index[cid]["s"])
# "Mitigated" needs something about the CVE itself: a `specific` note, or one of the rules in classify() that has it
notes = {cid for name, data in b.load_overrides() for cid, e in data.items() if str(e.get("specific") or "").strip()}
for c in db["cves"]:
    ruled = set(c["m"]) & {"IMG_VERIFY_WEBP", "IMG_VERIFY_DNG", "IMG_TYPE_ALLOWLIST", "LOCK_SCREEN_OFF"}
    assert "reduced" not in c["s"].values() or c["id"] in notes or ruled, "%s: reduced without a `specific` note in its entry; use general" % c["id"]
assert "presumed open" in db["note"], "NOTE in build_db.py must say that an earlier version is presumed open"

# fixes/ in the library and in the database: same CVE, same first fixed versions, same first level
import make_coverage as cov  # noqa: E402

# What this package runs on is written once, in shared/hisn_support.h; the README files show the same ranges.
assert cov.SUPPORTED, "no ranges read from shared/hisn_support.h"
root = os.path.join(b.DB, "..")
chips = {"all": [], "up to A13": ["A13"], "A12 and A13": ["A12", "A13"]}
want = [(lo, hi, chips[who]) for lo, hi, who in cov.SUPPORTED]
readmes = [os.path.join(root, "README.md")] + sorted(glob.glob(os.path.join(root, "docs", "i18n", "README.*.md")))
assert len(readmes) == 16, "expected 16 README files, found %d" % len(readmes)
for path in readmes:
    with open(path, encoding="utf8") as f:
        table = re.findall(r"^\| [^|\d]{0,12}(\d+\.\d+)[^|\d]+(\d+\.\d+(?:\.\d+)?)[^|\d]*\| ([^|]*) \|$", f.read(), re.M)
    got = [(lo, hi, re.findall(r"A\d\d", who)) for lo, hi, who in table]
    assert got == want, "%s: the table of supported versions says %s, shared/hisn_support.h says %s" % (os.path.relpath(path, root), got, want)
for name in ("HisnLogic.h", "HisnAboutController.m"):
    with open(os.path.join(root, "prefs", name), encoding="utf8") as f:
        assert not re.search(r"\d\d\.\d(\.\d)?–\d\d\.\d", f.read()), "prefs/%s: write no version range here; use shared/hisn_support.h" % name

ui = re.search(r"BOOL broad = \[@\[(.*?)\]", open(os.path.join(b.DB, "..", "prefs", "HisnUI.m"), encoding="utf8").read())[1]
assert set(re.findall(r'@"([^"]+)"', ui)) == set(cov.BROAD), "BROAD in make_coverage.py and HisnPartName in prefs/HisnUI.m must name the same components"
rows = re.findall(r'^ *X\([A-Z]+, *"([a-z]+)", *"([a-z_.]+)", *"([A-Z_]+)", *([1-4]), *"([^"]*)", *"([^"]*)", *"([^"]*)", *"[^"]*"\)', open(os.path.join(b.DB, "..", "shared", "hisn_fixes.h"), encoding="utf8").read(), re.M)
assert len(rows) >= 11, "only %d patches read from shared/hisn_fixes.h; its layout may have changed, see the pattern above" % len(rows)
for i, what in enumerate(("name", "key", "protection")):
    twice = [k for k, n in collections.Counter(r[i] for r in rows).items() if n > 1]
    assert not twice, "shared/hisn_fixes.h: %s used by two patches: %s" % (what, twice)
for name, key, mitigation, first, cve, since, fixed in rows:
    here = "patch %s (%s): " % (name, mitigation)
    assert mitigation in b.MITS and mitigation in cov.MITIGATIONS, here + "add %s to MITS in db/tools/build_db.py and to MITIGATIONS in db/tools/make_coverage.py" % mitigation
    assert cov.MITIGATIONS[mitigation][1] == int(first), here + "first level is %s in shared/hisn_fixes.h but %d in MITIGATIONS in db/tools/make_coverage.py" % (first, cov.MITIGATIONS[mitigation][1])
    mine = {c["id"] for c in db["cves"] if mitigation in c["m"]}
    assert mine, here + "no CVE uses it; add an entry for %s to db/webkit-evidence.json or db/overrides.json and rebuild" % (cve or "a CVE")
    if cve:
        assert mine == {cve}, here + "counts for %s, but shared/hisn_fixes.h names %s; correct the entry" % (sorted(mine), cve)
        apple = sorted(index[cve]["fix"].values(), key=b.vkey)
        assert set(fixed.split()) == set(apple), here + "Apple changed the fixed versions of %s; update shared/hisn_fixes.h from \"%s\" to \"%s\"" % (cve, fixed, " ".join(apple))
        # `since` is the first release after the last one that is known not to have the vulnerable code
        last = index[cve].get("absent")
        if not last:
            assert not since, here + "shared/hisn_fixes.h starts at %s; add `absent`, the last version without the vulnerable code, to the entry of %s" % (since, cve)
        else:
            between = [s["ver"] for s in db["sources"] if re.fullmatch(r"[\d.]+", s["ver"]) and since and b.vkey(last) < b.vkey(s["ver"]) < b.vkey(since)]
            assert since and b.vkey(last) < b.vkey(since) and not between, here + "%s has the vulnerable code only after iOS %s; shared/hisn_fixes.h must start at the next release, not at \"%s\" %s" % (cve, last, since, between)
        assert index[cve]["s"][first] in ("blocked", "repaired", "reduced"), here + "%s is %s at level %s; correct `s` in its entry" % (cve, index[cve]["s"][first], first)
        assert index[cve].get("conf") == "high", here + "a patch needs `conf` high in the entry of %s" % cve
# "repaired" is only for the CVE of a patch, with evidence, and a patch does not depend on the level
corrected = {r[4]: r[2] for r in rows if r[4]}
for c in db["cves"]:
    if "repaired" in c["s"].values():
        assert corrected.get(c["id"]) in c["m"], "%s: repaired is only for the CVE of a patch in shared/hisn_fixes.h; use reduced or add the patch to `m`" % c["id"]
        assert c["conf"] == "high" and "none" not in c["s"].values() and "reduced" not in c["s"].values(), "%s: repaired needs `conf` high, and no level may be none or reduced" % c["id"]
    assert isinstance(c.get("aka", ""), str), "%s: `aka` must be text" % c["id"]
undescribed = {m for m in b.MITS if not m.startswith("SCAN_")} - set(cov.MITIGATIONS)
assert not undescribed, "add %s to MITIGATIONS in db/tools/make_coverage.py" % sorted(undescribed)

# facts from Apple's pages that a parser change must not lose
LOST = "%s: %s is %s in hisn-db.json, not %s; see parse_folder() and build() in build_db.py"
for cid, field, want in (("CVE-2023-32434", "fix", {"15": "15.7.7", "16": "16.5.1"}), ("CVE-2022-48503", "bz", 241931), ("CVE-2023-43010", "exp", True),
                         ("CVE-2025-24220", "fix", {"17": "17.7.9", "18": "18.4"})):
    assert index[cid].get(field) == want, LOST % (cid, field, index[cid].get(field), want)
assert index["CVE-2022-42856"]["s"]["1"] == "blocked", "CVE-2022-42856: the fault is in the FTL compiler, which is off at level 1; check its entry"
assert index["CVE-2022-42823"]["s"]["4"] == "none", "CVE-2022-42823: the fault is in the Web Inspector script, which no setting changes; check its entry"
for c in db["cves"]:
    assert c["exp"] or "camp" not in c, "%s: used in %s, so `exp` must be true; see build() in build_db.py" % (c["id"], c["camp"])

# ioc
for h in ioc["sha256"]:
    assert re.fullmatch(r"[a-f0-9]{64}", h["hash"]) and h["name"] and h["src"] in ioc["sources"], "ioc.json, sha256: needs 64 hex digits, a name and a known source: %s" % h
for k in ("domains", "paths", "strings", "processes"):
    for e in ioc[k]:
        assert e["v"] and e["src"] in ioc["sources"], "ioc.json, %s: needs a value and a source listed in `sources`: %s" % (k, e)

print("ok: %d CVEs, %d advisories, missing %s" % (len(ids), len(db["sources"]), db.get("missing", [])))
print("surface:", dict(collections.Counter(c["surface"] for c in db["cves"]).most_common()))
for v in ("16.5", "15.4.1", "16.0", "17.0", "18.0"):
    print(v, dict(collections.Counter(b.affected(c, v) for c in db["cves"]).most_common()))
total = lambda cs, l: dict(collections.Counter(c["s"][l] for c in cs).most_common())
on = {k: [c for c in db["cves"] if b.affected(c, "16.5") == k] for k in ("open", "presumed-open")}
groups = [("all", db["cves"]), ("16.5 open", on["open"]), ("16.5 presumed-open", on["presumed-open"]),
          ("16.5 both", on["open"] + on["presumed-open"])]
for name, cs in groups:
    print("%s: %d CVEs, %d exploited" % (name, len(cs), sum(c["exp"] for c in cs)))
    for l in b.LEVELS:
        print("   level", l, total(cs, l))
print("evidence applied:", sum("conf" in c for c in db["cves"]))
new = sorted({c["c"] for c in db["cves"] if c["surface"] != "web" and c["c"] not in parts["components"]}) + [c["id"] for c in db["cves"] if c["surface"] == "web" and c["id"] not in parts["cves"]]
if new:   # no error: they get the general text until somebody adds them
    print("parts.json has no entry for: " + ", ".join(new))

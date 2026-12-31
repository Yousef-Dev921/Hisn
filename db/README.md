[Hisn](../README.md) · [CVE list](../docs/COVERAGE.md) · [Supported versions](../docs/VERSIONS.md) · [Design](../docs/DESIGN.md) · [Testing](../docs/TESTING.md) · [Adding a patch](../docs/ADDING_A_FIX.md) · **CVE database**

# Hisn vulnerability database

`hisn-db.json` is generated. Do not edit it manually; change the rules or an override file and rebuild.

```
python3 -I tools/fetch_advisories.py <folder>      # resumable; --refresh downloads every page again
python3 -I tools/build_db.py <folder>              # no network; --generated DATE sets the date, so the same input gives the same bytes
python3 tools/test_db.py
python3 tools/make_coverage.py                     # writes ../docs/COVERAGE.md, NOT_COVERED.md, VERSIONS.md and the CVE counts and tables in the README files
```

A `missing` list in the file names Apple advisories that were not downloaded; their CVEs or older fix versions are absent.
`fetch_advisories.py` prints "read manually" for iOS pages without an iOS version in the title, such as background security
improvements. The builder cannot use them; compare their CVEs with the database manually.

## Fields
`id`, `c` component, `fix` fixed version per major branch, `imp` impact category (our wording, not Apple's),
`exp` exploited according to Apple, to CISA's KEV list (`kev: true`) or to the published reports on Coruna, DarkSword and Triangulation (`camp`), `surface`, `m` mitigation ids, `s` status per level
(`none`, `detect`, `general`, `reduced`, `repaired` or `blocked`, see the rules below), `part` what is affected, `bug` type of bug.
Optional: `via` attack path, `absent` last iOS version known not to have the vulnerable code, `bz` WebKit Bugzilla number, `rsr` Rapid Security Response that also fixed it, `camp` campaigns named in published reports, `maybe` ImageIO CVE whose image format Apple does not name (the allow-list may help, but it is not counted, and no program reads this field), `why` and `conf` from an override.

## Explanations
`part`, `bug`, `via` and `imp` are keys. Their texts are in `prefs/Resources/*.lproj/CVE.strings`, a name and a sentence for each key in all 16
languages (a part of iOS outside WebKit has only the sentence, and an attack path only the name), and the app and the generated lists use the same texts.
So every CVE has an explanation, new ones included. These fields do not change any status.

- `tools/explain.py` finds `bug`, `via` and the more exact values of `imp` in Apple's wording. If Apple does not name the type of bug, it is `unknown`.
- `parts.json` names the part for each of Apple's components and, for WebKit, for each CVE (from the fix commits). A new WebKit CVE gets the part
  that belongs to its protection, or `webkit`; a new component gets `system`. Add them to `parts.json` for a better text.
- Apple mostly names only "WebKit". The feature that `parts.json` then gives a CVE is Hisn's reading of the fix, not Apple's statement; where
  `webkit-evidence.json` does not show which feature it is, the part is `webkit`. The one `bug` that is not from Apple's text (CVE-2025-6558)
  is from the public CVE record.
- `impacts`, `bugs` and `vias` in `parts.json` correct `imp`, `bug` and `via` for single CVEs.

A new key needs a text in every language; `test_db.py` and `make -C prefs hosttest` report missing ones.

## Is a device affected?
`affected(cve, version)` in `tools/build_db.py`, checked in this order:

| Result | Rule |
|---|---|
| `absent` | The code did not exist, or Apple kept it disabled, up to this version. Set manually and only where checked in the WebKit source; `absent_why` in `webkit-evidence.json` says what was missing. If Apple lists a fix for code that the source shows as disabled, Apple's advisory counts |
| `fixed` / `open` | The device's major branch has a fix: compare versions number by number (16.7.10 > 16.7.9) |
| `presumed-open` | No fix on this major, but a newer major has one |
| `fixed` | Only older majors have a fix, at least one in the main line (x.0 to x.6) |
| `unknown` | Only older majors have a fix, all in maintenance releases (x.7 and later) |

A CVE fixed in iOS N is **presumed open** on earlier versions. Apple does not say when a bug was introduced, so an earlier
version may not contain it. This applies to both results: `open` means the fix listed for this major is not installed, and
`presumed-open` is weaker because no fix is listed for this major at all. Neither means "confirmed vulnerable", and the UI must not
say so. The `note` field of `hisn-db.json` has the same explanation.

A Rapid Security Response does not change the version number, so 16.5.1 (a) is reported like 16.5.1.
If Apple lists a CVE twice for one major, the earliest release for iPhone counts: Apple adds such entries later to the pages
of releases that already had the fix. Where it is not clear that the first release had the whole fix, `LATER_FIX` in
`tools/build_db.py` names the CVE and the later release counts; check this for every new double listing.
iPadOS-only advisories (such as iPadOS 17.7.3 and later) count only when no iPhone release of that major has the fix.

## Status rules
The default is `none`. Except for libxslt, no rule assigns `blocked`; only the evidence or override files can.

`reduced` (Mitigated) needs something specific: something about this CVE shows that a path that Hisn closes, or a technique
that it removes, affects it. Where a feature or a compiler is off and nothing shows that, the status is `general` (General
hardening). It is shown under that name and is not counted as mitigated or covered. What makes an entry specific:

- an entry in the evidence or override files with a `specific` text, which says what the evidence is, or
- one of these rules: the WebP and DNG checks for their two CVEs; RawCamera, or a rejected image format that Apple names; a Lock
  Screen bug for which Apple names Siri.

Everything else that would be `reduced` is `general`, also a `reduced` in an evidence or override entry without `specific`.

- WebKit memory bugs: `general` from level 3 on (JIT off removes the RWX region), but `none` when Apple names only a crash as
  the impact, except where the evidence says more. Level 1 is `general` only when the text points to the JIT, JavaScriptCore or
  type confusion. This is inferred from the text, not from root cause.
- libxslt: `blocked` at every level. The three functions that web pages can reach are blocked, which was tested with stylesheets
  from a script, from a file and inside the page. Other apps that use libxslt are not covered.
- WebGL/ANGLE and Web Audio: `general` from level 2. WebRTC: `general` at level 4.
- WebKit leaks, spoofing, cross-origin bugs and sandbox escapes: `none`.
- RawCamera, and ImageIO when Apple names a format that the allow-list rejects: `reduced`, only in covered processes.
- The allow-list does not count from iOS 17.2, where Apple sets its own, and Lockdown Mode and the block of PDF images do not count
  before iOS 16.
- ImageIO without a named format: `none` with `maybe: true`. The allow-list (56 -> 13 formats) may help, but Apple's text does not confirm it.
- Patches (`fixes/`) count only for the CVE in `shared/hisn_fixes.h`. `repaired` means that Hisn corrects the bug, as Apple's fix does, in the
  processes that load tweaks; other processes stay vulnerable. It needs Apple's published fix or the vulnerable code as evidence. Where Apple's fix does more
  than the patch (CVE-2026-145459), where the patch does not reach every place that has the bug (CVE-2026-111497, CVE-2026-86950), or
  where it rests only on an outside analysis of Apple's fix and the bug was not reproduced (CVE-2025-43200, CVE-2025-24200),
  the status stays `reduced`.
- Model I/O, RealityKit and ARKit: `general` from level 2, because Quick Look no longer previews USDZ and Reality files but Apple does not say that
  a preview reaches the bug; not when Apple says that an app is the attacker. `none`, set in `overrides.json`, where Apple or the
  reporter names something that the blocked previews (USDZ, Reality and object capture files) do not read, or only a remote
  attacker or web content.
- From iOS 16.4, Lockdown Mode's limit on web fonts does not apply to fonts inside SVG images. Hisn closes that on iOS 16
  only, so it is not counted for font bugs fixed after 16.4.
- Siri, Spotlight and others when Apple's text names the Lock Screen or physical access: at level 4, `reduced` when the text names
  Siri, otherwise `general`.
- The WebP and DNG checks count only for CVE-2023-41064 (widely taken to be the same WebP bug as CVE-2023-4863; Apple does not say so) and CVE-2025-43300. The TrueType check for CVE-2023-41990 exists only
  as a command (`hisnctl check`), so it does not count at any level.
- Kernel, driver and other system bugs: `none`.
- `detect` instead of `none` for every CVE of a campaign that has a path, file hash or process name in `ioc.json` (Coruna and DarkSword). It means that known
  traces of the kit can be found, not that exploitation of the bug itself is detected. Triangulation has none, so CVEs known only from there get no `detect`.

## Overrides
Format: `{cve: {"m":[...], "s":{"1":...}, "why":..., "specific":..., "conf":"high|medium|low", "absent":"16.5", "aka":"AirDrop", "surface":"web"}}`. `aka` is a name under which the
bug is known. `specific` says what shows that the closed path or removed technique affects this bug; without it, a `reduced` in
`s` becomes `general`. It is not copied into the database.

`blocked` means that the vulnerable code cannot be reached through the attack path that Hisn covers. It needs evidence from a
device (`tests/device/web`) or from the source, for every way in, including workers.

1. `webkit-evidence.json` sets the status of WebKit CVEs from their fix commits. An entry with `low` confidence or no `commit`
   is never `blocked`; it is capped at `reduced`. The next section shows how to write one.
2. `overrides.json` (optional, manual) is applied last. Entries without `high` or `medium` confidence are ignored.

## An entry in webkit-evidence.json
1. **Bugzilla number.** Apple's advisory lists it below the CVE ("WebKit Bugzilla: 238183"); it is `bz` in `hisn-db.json`.
2. **Commit.** WebKit names the bug in the commit message. Search for `show_bug.cgi?id=238183`, with your number, in the commits of
   [WebKit/WebKit](https://github.com/WebKit/WebKit) or in a copy without files:
   ```
   git clone --bare --single-branch --filter=tree:0 --shallow-since=2022-01-01 https://github.com/WebKit/WebKit.git
   git -C WebKit.git log -F --grep='show_bug.cgi?id=238183' --format='%H %cs %s'
   ```
   Leave out reverts, test changes and commits that only mention the bug.
3. **Read the change**, not only its title: which files, which process, and can a web page reach that code when the protection is on?
   Compare with the WebKit tag of an affected iOS version (`WebKit-7613.2.7` is iOS 15.5): is the old code there?
4. Add the entry, rebuild, and run `test_db.py`. Its messages say what is missing.

```json
"CVE-2022-26716": {
 "bz": 238183,
 "commit": "6f6be58bd505ee1c478c98676dad658456fbd3ab",
 "files": ["Source/JavaScriptCore/dfg/DFGIntegerRangeOptimizationPhase.cpp"],
 "tiers": ["dfg"],
 "m": ["WEB_JIT_OPT_OFF"],
 "s": {"1": "blocked", "2": "blocked", "3": "blocked", "4": "blocked"},
 "why": "The DFG compiler could work out a wrong number range because a sum overflowed. DFG and FTL are off at every level",
 "conf": "high"
}
```

| Field | Meaning |
|---|---|
| `commit` | The fix in WebKit's public repository, 40 or 12 hex digits; `null` if none was found |
| `files` | The corrected source files without tests (only the test if the commit found adds nothing else), at most six of the important ones; a folder if a whole library was replaced |
| `tiers` | The parts of WebKit that were corrected, in the words below. For readers only; it does not set the status |
| `m`, `s` | The protections that matter (`MITS` in `build_db.py`) and the status at each level |
| `why` | One or two sentences, up to 240 characters: what the bug is, and why the status follows from it |
| `specific` | Optional, but needed for `reduced`: what shows that the closed path or removed technique affects this bug, such as the fix changing code that is off. That a feature or compiler is off is not enough |
| `conf` | `high`: the change shows the bug. `medium`: it does not name the bug (a bundle, a rewrite), or the old code was not found in an affected version. `low`: the commit may not be the fix |
| `absent`, `absent_why` | Last iOS version without the vulnerable code, and what is missing there; only after checking the source |

| Tier | Part of WebKit | Usual status |
|---|---|---|
| `dfg`, `ftl`, `b3/air` | Optimizing compilers | `blocked` at every level, if no other part was corrected and nothing else uses the code |
| `wasm` | WebAssembly | `blocked` from level 3; at every level if the bug is only in OMG |
| `webgl/angle`, `webaudio` | WebGL, Web Audio | `blocked` from level 2 |
| `webrtc` | WebRTC | `blocked` at level 4; `reduced` or `general` if other components also use the vulnerable code |
| `yarr` | Regular expressions | `blocked` from level 3 only if the bug is in the compiler and not in the interpreter |
| `baseline`, `llint/interpreter`, `jsc-runtime`, `gc/heap` | First compiler, interpreter, built-in functions and memory of JavaScript | `general` from level 3 for memory bugs |
| `dom`, `css/layout`, `svg`, `canvas`, `media` | Page content | `general` from level 3 for memory bugs in the process of the web page |
| `policy` | Cross-origin rules, leaks, address bar spoofing | `none` |
| `networking`, `webkit-ipc/gpu-process`, `other` | Often another process than the web page's | `none` there, because turning the JavaScript compiler off does not help |

Memory bugs for which Apple names only a crash get `none` unless the vulnerable code itself cannot be reached. If in doubt, use the weaker status.

## ioc.json
Exact values from the two Google GTIG posts, with the source on each entry. `hisnctl scan` checks `paths`, `sha256` and `processes`; `domains` and `strings` (with their `rule` and `min`) are listed for reference and are not searched.
Entries with `legit: true` are normal iOS names or folders and are never a finding on their own; all current `processes` entries are of this kind.

# Hisn vulnerability database

`hisn-db.json` is generated. Do not edit it by hand; change the rules or an override file and rebuild.

```
python3 -I tools/fetch_advisories.py <folder>      # resumable; --refresh downloads every page again
python3 -I tools/build_db.py <folder>              # no network; --generated DATE sets the date, so the same input gives the same bytes
python3 tools/test_db.py
python3 tools/make_coverage.py                     # writes ../docs/COVERAGE.md and VERSIONS.md, the lists for readers
```

If the file has a `missing` list, those Apple advisories were not downloaded and their CVEs or older fix versions are absent.
`fetch_advisories.py` prints "read by hand" for pages about iOS whose title names no iOS version, such as background security
improvements. The builder cannot use them; compare their CVEs with the database yourself.

## Fields
`id`, `c` component, `fix` fixed version per major branch, `imp` impact category (our wording, not Apple's),
`exp` exploited according to Apple, to CISA's KEV list (`kev: true`) or to the published reports on Coruna, DarkSword and Triangulation (`camp`), `surface`, `m` mitigation ids, `s` status per level.
Optional: `absent` last iOS version known not to have the faulty code, `bz` WebKit Bugzilla number, `rsr` Rapid Security Response that also fixed it, `camp` exploit kit, `why` and `conf` from an override.

## Is a device affected?
`affected(cve, version)` in `tools/build_db.py`, checked in this order:

| Result | Rule |
|---|---|
| `absent` | The code did not exist, or Apple kept it switched off, up to this version. Set by hand, only where checked: from the WebKit sources, or because the iPhone does not have the part at all (CVE-2025-31200: iOS 16.5 has no APAC decoder); `absent_why` in `webkit-evidence.json` says what was missing. Where Apple lists a fix for code that the sources show as switched off, Apple is believed |
| `fixed` / `open` | The device's major branch has a fix: compare versions number by number (16.7.10 > 16.7.9) |
| `presumed-open` | No fix on this major, but a newer major has one |
| `fixed` | Only older majors have a fix, at least one in the main line (x.0 to x.6) |
| `unknown` | Only older majors have a fix, all in maintenance releases (x.7 and later) |

A CVE fixed in iOS N is **presumed open** on earlier versions. Apple does not say when a bug was introduced, so an earlier
version may not contain it. This applies to both results: `open` means the fix listed for this major is not installed, and
`presumed-open` is weaker because no fix is listed for this major at all. Neither means "proven vulnerable", and the UI must not
say so. The same sentence is in the `note` field of `hisn-db.json`.

A Rapid Security Response does not change the version number, so 16.5.1 (a) is reported like 16.5.1.
If Apple lists a CVE twice for one major, the higher version counts: the later release completed the fix or brought it to older
devices. iPadOS-only advisories (such as iPadOS 17.7.3 and later) count only when no iPhone release of that major has the fix.

## Status rules
The default is `none`. Except for libxslt, no rule assigns `blocked`; only the evidence or override files can.

- WebKit memory bugs: `reduced` from level 3 on (JIT off removes the RWX region), but `none` when Apple names only a crash as
  the impact, except where the evidence says more. If nothing more specific applies, COVERAGE.md calls this general hardening. Level 1 is `reduced` only when the text
  points to the JIT, JavaScriptCore or type confusion. This is inferred from the text, not from root cause.
- libxslt: `blocked` at every level. The three functions that web pages can reach are refused, which was tested with stylesheets
  from a script, from a file and inside the page. Other apps that use libxslt are not covered.
- WebGL/ANGLE and Web Audio: `reduced` from level 2. WebRTC: `reduced` at level 4.
- WebKit leaks, spoofing, cross-origin bugs and sandbox escapes: `none`.
- RawCamera, and ImageIO when Apple names a format that the allow-list refuses: `reduced`, only in covered processes.
- The allow-list does not count from iOS 17.2, where Apple sets its own, and Lockdown Mode and the block of PDF pictures do not count
  before iOS 16.
- ImageIO without a named format: `none` with `maybe: true`. The allow-list (56 -> 13 formats) may help, but nobody can confirm it from Apple's text.
- Repairs (`fixes/`) count only for the CVE in `shared/hisn_fixes.h`. `repaired` means that Hisn corrects the fault itself, as Apple's fix does, in the
  processes that load tweaks; the other parts of iOS keep it. It needs Apple's published fix or the faulty code as evidence. Where Apple's fix does more
  than the repair (CVE-2026-145459), the status stays `reduced`.
- Model I/O, RealityKit and ARKit: `reduced` from level 2, because Quick Look no longer opens 3D models; not when Apple says that an app is the attacker.
- Siri, Spotlight and others when Apple's text names the lock screen or physical access: `reduced` at level 4.
- The WebP and DNG checks count only for CVE-2023-41064 (the WebP flaw, which Google lists as CVE-2023-4863) and CVE-2025-43300. The TrueType check for CVE-2023-41990 exists only
  as a command (`hisnctl check`), so it does not count at any level.
- Kernel, driver and other system bugs: `none`.
- `detect` instead of `none` for every CVE of a campaign that has entries in `ioc.json` (Coruna and DarkSword). It means that known
  traces of the kit can be found, not that the bug itself is seen. Triangulation has none, so CVEs known only from there get no `detect`.

## Overrides
Format: `{cve: {"m":[...], "s":{"1":...}, "why":..., "conf":"high|medium|low", "absent":"16.5", "aka":"AirDrop"}}`. `aka` is a name under which people
know the flaw.

`blocked` means that the faulty code cannot be reached through the attack path Hisn covers. Before you use it, show that on a
device (`tests/device/web`) or from the source: every way in counts, workers included.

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
| `files` | The corrected source files without tests, at most six of the important ones; a folder if a whole library was replaced |
| `tiers` | The parts of WebKit that were corrected, in the words below. For readers only; it does not set the status |
| `m`, `s` | The protections that matter (`MITS` in `build_db.py`) and the status at each level |
| `why` | One or two plain sentences, up to 240 characters: what was faulty, and why the status follows from it |
| `conf` | `high`: the change shows the fault. `medium`: it does not name the fault (a bundle, a rewrite), or the old code was not found in an affected version. `low`: the commit may not be the fix |
| `absent`, `absent_why` | Last iOS version without the faulty code, and what is missing there; only after a look at the sources |

| Tier | Part of WebKit | Usual status |
|---|---|---|
| `dfg`, `ftl`, `b3/air` | Optimizing compilers | `blocked` at every level, if no other part was corrected and nothing else uses the code |
| `wasm` | WebAssembly | `blocked` from level 3; at every level only if the fault is in OMG alone |
| `webgl/angle`, `webaudio` | WebGL, Web Audio | `blocked` from level 2 |
| `webrtc` | WebRTC | `blocked` at level 4; `reduced` if the faulty code has other users |
| `yarr` | Regular expressions | `blocked` from level 3 only if the fault is in the compiler and not in the interpreter |
| `baseline`, `llint/interpreter`, `jsc-runtime`, `gc/heap` | First compiler, interpreter, built-in functions and memory of JavaScript | `reduced` from level 3 for memory bugs |
| `dom`, `css/layout`, `svg`, `canvas`, `media` | Page content | `reduced` from level 3 for memory bugs in the process of the web page |
| `policy` | Rules between sites, leaks, addresses that look like others | `none` |
| `networking`, `webkit-ipc/gpu-process`, `other` | Often another process than the web page's | `none` there, because turning the JavaScript compiler off does not help |

Memory bugs for which Apple names only a crash get `none` unless the faulty code itself cannot be reached. If in doubt, take the weaker status.

## ioc.json
Exact values from the two Google GTIG posts, with the source on each entry. `min` is how many strings of the same `rule` must match.
Entries with `legit: true` are normal iOS names or folders and are never a finding on their own.

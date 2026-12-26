# Hisn on every iOS version that Dopamine 3 supports

Generated from [`db/hisn-db.json`](../db/hisn-db.json) (2026-12-25) with `db/tools/make_coverage.py`. Do not edit by hand.

| iOS | Processors |
|---|---|
| 15.0 to 17.3.1 | all |
| 17.4 to 18.7.1 | up to A13 |
| 26.0 to 26.0.1 | A12 and A13 |

Dopamine also runs on some betas, such as 26.1 beta 1 to 3. Hisn treats a beta like the finished version, so it may count flaws as fixed that are still open. 17.7.12 is not confirmed with Dopamine yet.

**Only iOS 16.5 on an iPhone 14 was tested on a device.** Everything else on this page comes from reading: the published WebKit source of more than 25 releases from 15.0 to 26.0 and the lists of functions in Apple's SDKs from 15.2 to 26.0 (`python3 tests/compat/symbols.py` repeats this for the repairs). WebKit's source for 18.6 to 18.7.1 is not published; those entries follow from 18.5 and 26.0.

## Tried on devices

Names inside iOS differ by version and by kind of processor, so each box needs its own devices. Two complete reports without a problem, from two people, confirm a version for one kind of processor. If yours is still wanted: open **Settings → Hisn → Help Improve Hisn** and send the text with [this form](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml), or without a GitHub account to [@yousef_dev921](https://x.com/yousef_dev921) on X.

| iOS | A8 to A11 (arm64) | A12 and later (arm64e) |
|---|---|---|
| 15.0–15.3 | [wanted](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) | [wanted](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) |
| 15.4–15.8 | [wanted](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) | [wanted](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) |
| 16.0–16.3 | [wanted](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) | [wanted](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) |
| 16.4–16.7 | [wanted](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) | **16.5 confirmed** (iPhone14,7, level 1, 2, 3, 4) |
| 17.0–17.1 | [wanted](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) | [wanted](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) |
| 17.2–17.3 | [wanted](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) | [wanted](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) |
| 17.4–18.7 | [wanted](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) | [wanted](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) |
| 26.0 | not supported by Dopamine | [wanted](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) |

A8 to A11 on iOS 17 and 18 means iPads only.

### Most wanted reports

1. A8 to A11 on 16.7.x (iPhone 8, iPhone X) and on 15.8.x (iPhone 6s, iPhone 7, the first iPhone SE)
2. 15.0 to 15.3 on any device
3. 18.4 to 18.7.1 on A12 or A13
4. 26.0 to 26.0.1 on A12 or A13
5. 17.0 to 17.3.1 on A14 and later
6. iPads, on any version

## What should work where

| Protection | From level | 15.0–15.3 | 15.4–15.8 | 16.0–16.3 | 16.4–16.7 | 17.0–17.1 | 17.2–17.3 | 17.4–18.7 | 26.0 |
|---|---|---|---|---|---|---|---|---|---|
| Repair: server certificates (TLS) | 1 | yes | yes | yes | yes | yes | yes | check | check |
| Repair: compressed web data (brotli) | 1 | yes | yes | yes | yes | yes | yes | yes | yes |
| Repair: drawing of letters | 1 | yes | yes | yes | yes | yes | yes | yes | yes |
| Repair: animations on web pages | 1 | yes | yes | yes | yes | iOS | iOS | iOS | iOS |
| Repair: history of web pages | 1 | yes | iOS | iOS | iOS | iOS | iOS | iOS | iOS |
| Repair: colours in WebGL | 1 | – | – | – | yes | yes | yes | iOS | iOS |
| Repair: databases in backups | 1 | check | check | check | yes | check | check | check | check |
| Repair: iMessage sends again only what you wrote | 1 | check | check | check | yes | check | check | check | iOS |
| Repair: USB accessories stay blocked on a locked iPhone | 1 | check | check | check | yes | check | check | check | iOS |
| JavaScript and WebAssembly: optimizing compilers off | 1 | yes | yes | yes | yes | yes | yes | yes | yes |
| XSLT off | 1 | yes | yes | yes | yes | yes | yes | yes | yes |
| WebP and DNG structure checks | 1 | yes | yes | yes | yes | yes | yes | yes | yes |
| No automatic previews of passes in iMessage | 1 | check | check | check | yes | check | check | check | check |
| Common image formats only | 1 | yes | yes | yes | yes | yes | web | web | web |
| No PDF pictures in web pages | 1 | – | – | yes | yes | yes | yes | yes | yes |
| IOKit closed for web pages | 1 | – | – | yes | yes | iOS | iOS | iOS | iOS |
| No JavaScript compiler, no WebAssembly | 3 | yes | yes | yes | yes | yes | yes | yes | yes |
| WebGL, WebGPU, Web Audio and rarely used web features off | 2 | pages | yes | yes | yes | yes | yes | yes | yes |
| No restoring from a computer | 2 | check | check | check | yes | check | check | check | check |
| No previews of 3D models | 2 | check | check | check | yes | check | check | check | check |
| AirDrop asks before every file | 2 | check | check | check | yes | check | check | check | check |
| WebRTC off | 4 | yes | yes | yes | yes | yes | yes | yes | yes |
| MathML off | 4 | – | yes | yes | yes | yes | yes | yes | yes |
| Apple's Lockdown Mode for web pages | 4 | – | – | yes | yes | yes | yes | yes | yes |
| No Siri and no Today View on the lock screen | 4 | yes | yes | yes | yes | yes | yes | yes | yes |

- **yes**: all functions and switches that the protection needs exist in this version.
- **iOS**: iOS does this itself, with its own fix, list or sandbox, so Hisn leaves it alone. Every repair is also left out from the version on that has Apple's own fix, for example from 15.8.4, 16.7.11, 17.7.5 and 18.3.1 for iMessage and USB.
- **web**: WebKit has its own list for web pages; other apps open every format there.
- **pages**: works in pages; workers have no Web Audio or WebGL in these versions anyway.
- WebGPU has a switch from iOS 17.0 on. Link pings have none on iOS 26.
- **check**: the parts exist, but one detail inside iOS could only be confirmed elsewhere: names of methods that Apple does not publish on iOS 16.5, and the layout of the certificate list (needed from 18.4 on) on macOS 27. If a class or function is missing, Hisn changes nothing there, and `hisnctl verify` says so. A different layout of the certificate list, or a backup file without a readable path, is not noticed by `verify`.
- **–**: this version has no such switch, and Hisn does not count the protection there.

## Known flaws without a fix, by version

"No fix" does not mean proven vulnerable: Apple does not say when a flaw was introduced. ⚠️ counts the flaws used in real attacks.

| iOS | No fix | ⚠️ | Level 1: closed / repaired / harder | Level 2 | Level 3 | Level 4 |
|---|---|---|---|---|---|---|
| 15.0 | 2127 | 61 | 48 / 7 / 9 (⚠️ 9 / 6 / 4) | 71 / 7 / 76 (⚠️ 9 / 6 / 6) | 88 / 7 / 137 (⚠️ 12 / 6 / 11) | 90 / 7 / 173 (⚠️ 13 / 6 / 11) |
| 15.0.2 | 2126 | 60 | 49 / 7 / 9 (⚠️ 9 / 6 / 4) | 72 / 7 / 76 (⚠️ 9 / 6 / 6) | 89 / 7 / 137 (⚠️ 12 / 6 / 11) | 91 / 7 / 173 (⚠️ 13 / 6 / 11) |
| 15.1 | 2100 | 59 | 49 / 7 / 9 (⚠️ 9 / 6 / 4) | 72 / 7 / 74 (⚠️ 9 / 6 / 6) | 89 / 7 / 134 (⚠️ 12 / 6 / 11) | 91 / 7 / 169 (⚠️ 13 / 6 / 11) |
| 15.2 | 2051 | 57 | 49 / 7 / 8 (⚠️ 9 / 6 / 4) | 72 / 7 / 66 (⚠️ 9 / 6 / 6) | 89 / 7 / 120 (⚠️ 12 / 6 / 10) | 91 / 7 / 155 (⚠️ 13 / 6 / 10) |
| 15.2.1 | 2050 | 57 | 49 / 7 / 8 (⚠️ 9 / 6 / 4) | 72 / 7 / 66 (⚠️ 9 / 6 / 6) | 89 / 7 / 120 (⚠️ 12 / 6 / 10) | 91 / 7 / 155 (⚠️ 13 / 6 / 10) |
| 15.3 | 2040 | 56 | 49 / 7 / 8 (⚠️ 9 / 6 / 4) | 72 / 7 / 65 (⚠️ 9 / 6 / 6) | 89 / 7 / 118 (⚠️ 12 / 6 / 10) | 91 / 7 / 153 (⚠️ 13 / 6 / 10) |
| 15.3.1 | 2039 | 55 | 49 / 6 / 8 (⚠️ 9 / 5 / 4) | 72 / 6 / 65 (⚠️ 9 / 5 / 6) | 89 / 6 / 118 (⚠️ 12 / 5 / 10) | 91 / 6 / 153 (⚠️ 13 / 5 / 10) |
| 15.4 | 1997 | 55 | 49 / 6 / 8 (⚠️ 9 / 5 / 4) | 73 / 6 / 65 (⚠️ 9 / 5 / 6) | 90 / 6 / 116 (⚠️ 12 / 5 / 10) | 92 / 6 / 150 (⚠️ 13 / 5 / 10) |
| 15.4.1 | 1996 | 54 | 49 / 6 / 8 (⚠️ 9 / 5 / 4) | 73 / 6 / 65 (⚠️ 9 / 5 / 6) | 90 / 6 / 116 (⚠️ 12 / 5 / 10) | 92 / 6 / 150 (⚠️ 13 / 5 / 10) |
| 15.5 | 1956 | 53 | 46 / 6 / 8 (⚠️ 9 / 5 / 4) | 69 / 6 / 65 (⚠️ 9 / 5 / 6) | 86 / 6 / 115 (⚠️ 12 / 5 / 10) | 88 / 6 / 148 (⚠️ 13 / 5 / 10) |
| 15.6 | 1912 | 50 | 45 / 6 / 8 (⚠️ 9 / 5 / 4) | 68 / 6 / 65 (⚠️ 9 / 5 / 6) | 84 / 6 / 113 (⚠️ 11 / 5 / 10) | 85 / 6 / 146 (⚠️ 11 / 5 / 10) |
| 15.6.1 | 1910 | 48 | 45 / 6 / 8 (⚠️ 9 / 5 / 4) | 68 / 6 / 65 (⚠️ 9 / 5 / 6) | 84 / 6 / 112 (⚠️ 11 / 5 / 9) | 85 / 6 / 145 (⚠️ 11 / 5 / 9) |
| 15.7 | 1891 | 47 | 45 / 6 / 8 (⚠️ 9 / 5 / 4) | 67 / 6 / 65 (⚠️ 9 / 5 / 6) | 81 / 6 / 112 (⚠️ 11 / 5 / 9) | 82 / 6 / 145 (⚠️ 11 / 5 / 9) |
| 15.7.1 | 1873 | 46 | 44 / 6 / 8 (⚠️ 9 / 5 / 4) | 66 / 6 / 64 (⚠️ 9 / 5 / 6) | 80 / 6 / 111 (⚠️ 11 / 5 / 9) | 81 / 6 / 144 (⚠️ 11 / 5 / 9) |
| 15.7.2 | 1852 | 45 | 42 / 6 / 8 (⚠️ 8 / 5 / 4) | 64 / 6 / 64 (⚠️ 8 / 5 / 6) | 78 / 6 / 109 (⚠️ 10 / 5 / 9) | 79 / 6 / 142 (⚠️ 10 / 5 / 9) |
| 15.7.3 | 1847 | 45 | 42 / 6 / 8 (⚠️ 8 / 5 / 4) | 64 / 6 / 64 (⚠️ 8 / 5 / 6) | 78 / 6 / 109 (⚠️ 10 / 5 / 9) | 79 / 6 / 142 (⚠️ 10 / 5 / 9) |
| 15.7.4 | 1822 | 44 | 40 / 6 / 8 (⚠️ 7 / 5 / 4) | 62 / 6 / 62 (⚠️ 7 / 5 / 6) | 76 / 6 / 106 (⚠️ 9 / 5 / 9) | 77 / 6 / 139 (⚠️ 9 / 5 / 9) |
| 15.7.5 | 1820 | 42 | 40 / 6 / 8 (⚠️ 7 / 5 / 4) | 62 / 6 / 62 (⚠️ 7 / 5 / 6) | 76 / 6 / 105 (⚠️ 9 / 5 / 8) | 77 / 6 / 138 (⚠️ 9 / 5 / 8) |
| 15.7.6 | 1802 | 40 | 40 / 5 / 8 (⚠️ 7 / 4 / 4) | 62 / 5 / 62 (⚠️ 7 / 4 / 6) | 76 / 5 / 105 (⚠️ 9 / 4 / 8) | 77 / 5 / 138 (⚠️ 9 / 4 / 8) |
| 15.7.7 | 1800 | 38 | 39 / 5 / 8 (⚠️ 6 / 4 / 4) | 61 / 5 / 62 (⚠️ 6 / 4 / 6) | 74 / 5 / 105 (⚠️ 7 / 4 / 8) | 75 / 5 / 138 (⚠️ 7 / 4 / 8) |
| 15.7.8 | 1772 | 34 | 37 / 5 / 8 (⚠️ 5 / 4 / 4) | 59 / 5 / 62 (⚠️ 5 / 4 / 6) | 72 / 5 / 105 (⚠️ 6 / 4 / 8) | 73 / 5 / 138 (⚠️ 6 / 4 / 8) |
| 15.7.9 | 1771 | 33 | 37 / 5 / 7 (⚠️ 5 / 4 / 3) | 59 / 5 / 61 (⚠️ 5 / 4 / 5) | 72 / 5 / 104 (⚠️ 6 / 4 / 7) | 73 / 5 / 137 (⚠️ 6 / 4 / 7) |
| 15.8 | 1770 | 32 | 37 / 5 / 7 (⚠️ 5 / 4 / 3) | 59 / 5 / 61 (⚠️ 5 / 4 / 5) | 72 / 5 / 104 (⚠️ 6 / 4 / 7) | 73 / 5 / 137 (⚠️ 6 / 4 / 7) |
| 15.8.1 | 1769 | 30 | 36 / 5 / 7 (⚠️ 4 / 4 / 3) | 58 / 5 / 61 (⚠️ 4 / 4 / 5) | 71 / 5 / 105 (⚠️ 5 / 4 / 7) | 72 / 5 / 138 (⚠️ 5 / 4 / 7) |
| 15.8.4 | 1766 | 27 | 36 / 3 / 7 (⚠️ 4 / 2 / 3) | 58 / 3 / 60 (⚠️ 4 / 2 / 4) | 71 / 3 / 104 (⚠️ 5 / 2 / 6) | 72 / 3 / 137 (⚠️ 5 / 2 / 6) |
| 15.8.5 | 1765 | 26 | 36 / 3 / 6 (⚠️ 4 / 2 / 2) | 58 / 3 / 59 (⚠️ 4 / 2 / 3) | 71 / 3 / 103 (⚠️ 5 / 2 / 5) | 72 / 3 / 136 (⚠️ 5 / 2 / 5) |
| 15.8.7 | 1761 | 22 | 35 / 3 / 6 (⚠️ 3 / 2 / 2) | 57 / 3 / 59 (⚠️ 3 / 2 / 3) | 69 / 3 / 102 (⚠️ 3 / 2 / 4) | 70 / 3 / 135 (⚠️ 3 / 2 / 4) |
| 15.8.8 | 1760 | 22 | 35 / 3 / 6 (⚠️ 3 / 2 / 2) | 57 / 3 / 59 (⚠️ 3 / 2 / 3) | 69 / 3 / 102 (⚠️ 3 / 2 / 4) | 70 / 3 / 135 (⚠️ 3 / 2 / 4) |
| 16.0 | 1852 | 47 | 45 / 6 / 10 (⚠️ 9 / 5 / 4) | 67 / 6 / 65 (⚠️ 9 / 5 / 6) | 81 / 6 / 113 (⚠️ 11 / 5 / 9) | 85 / 6 / 159 (⚠️ 12 / 5 / 9) |
| 16.0.3 | 1851 | 47 | 45 / 6 / 10 (⚠️ 9 / 5 / 4) | 67 / 6 / 65 (⚠️ 9 / 5 / 6) | 81 / 6 / 113 (⚠️ 11 / 5 / 9) | 85 / 6 / 159 (⚠️ 12 / 5 / 9) |
| 16.1 | 1808 | 46 | 44 / 6 / 10 (⚠️ 9 / 5 / 4) | 66 / 6 / 64 (⚠️ 9 / 5 / 6) | 80 / 6 / 111 (⚠️ 11 / 5 / 9) | 84 / 6 / 157 (⚠️ 12 / 5 / 9) |
| 16.1.1 | 1806 | 46 | 44 / 6 / 10 (⚠️ 9 / 5 / 4) | 66 / 6 / 64 (⚠️ 9 / 5 / 6) | 80 / 6 / 111 (⚠️ 11 / 5 / 9) | 84 / 6 / 157 (⚠️ 12 / 5 / 9) |
| 16.2 | 1759 | 44 | 43 / 6 / 10 (⚠️ 8 / 5 / 4) | 65 / 6 / 64 (⚠️ 8 / 5 / 6) | 79 / 6 / 106 (⚠️ 10 / 5 / 9) | 83 / 6 / 152 (⚠️ 11 / 5 / 9) |
| 16.3 | 1738 | 43 | 42 / 6 / 10 (⚠️ 8 / 5 / 4) | 64 / 6 / 64 (⚠️ 8 / 5 / 6) | 78 / 6 / 103 (⚠️ 10 / 5 / 9) | 82 / 6 / 149 (⚠️ 11 / 5 / 9) |
| 16.3.1 | 1735 | 42 | 41 / 6 / 10 (⚠️ 7 / 5 / 4) | 63 / 6 / 64 (⚠️ 7 / 5 / 6) | 77 / 6 / 103 (⚠️ 9 / 5 / 9) | 81 / 6 / 149 (⚠️ 10 / 5 / 9) |
| 16.4 | 1686 | 42 | 41 / 7 / 10 (⚠️ 8 / 5 / 4) | 66 / 6 / 64 (⚠️ 8 / 5 / 6) | 79 / 6 / 102 (⚠️ 9 / 5 / 9) | 83 / 6 / 147 (⚠️ 10 / 5 / 9) |
| 16.4.1 | 1684 | 40 | 41 / 7 / 10 (⚠️ 8 / 5 / 4) | 66 / 6 / 64 (⚠️ 8 / 5 / 6) | 79 / 6 / 101 (⚠️ 9 / 5 / 8) | 83 / 6 / 146 (⚠️ 10 / 5 / 8) |
| 16.5 | 1639 | 37 | 41 / 6 / 10 (⚠️ 8 / 4 / 4) | 66 / 5 / 63 (⚠️ 8 / 4 / 6) | 79 / 5 / 100 (⚠️ 9 / 4 / 8) | 83 / 5 / 144 (⚠️ 10 / 4 / 8) |
| 16.5.1 | 1640 | 36 | 40 / 6 / 10 (⚠️ 7 / 4 / 4) | 65 / 5 / 63 (⚠️ 7 / 4 / 6) | 78 / 5 / 101 (⚠️ 8 / 4 / 8) | 82 / 5 / 145 (⚠️ 9 / 4 / 8) |
| 16.6 | 1595 | 33 | 37 / 6 / 10 (⚠️ 6 / 4 / 4) | 61 / 5 / 63 (⚠️ 6 / 4 / 6) | 74 / 5 / 98 (⚠️ 7 / 4 / 7) | 78 / 5 / 142 (⚠️ 8 / 4 / 7) |
| 16.6.1 | 1593 | 31 | 37 / 6 / 8 (⚠️ 6 / 4 / 2) | 61 / 5 / 61 (⚠️ 6 / 4 / 4) | 74 / 5 / 96 (⚠️ 7 / 4 / 5) | 78 / 5 / 140 (⚠️ 8 / 4 / 5) |
| 16.7 | 1572 | 28 | 35 / 6 / 8 (⚠️ 5 / 4 / 2) | 59 / 5 / 61 (⚠️ 5 / 4 / 4) | 72 / 5 / 96 (⚠️ 6 / 4 / 5) | 76 / 5 / 140 (⚠️ 7 / 4 / 5) |
| 16.7.1 | 1570 | 26 | 35 / 6 / 8 (⚠️ 5 / 4 / 2) | 59 / 5 / 61 (⚠️ 5 / 4 / 4) | 72 / 5 / 96 (⚠️ 6 / 4 / 5) | 75 / 5 / 140 (⚠️ 6 / 4 / 5) |
| 16.7.2 | 1547 | 26 | 35 / 6 / 8 (⚠️ 5 / 4 / 2) | 59 / 5 / 61 (⚠️ 5 / 4 / 4) | 72 / 5 / 94 (⚠️ 6 / 4 / 5) | 75 / 5 / 136 (⚠️ 6 / 4 / 5) |
| 16.7.3 | 1543 | 24 | 34 / 6 / 8 (⚠️ 4 / 4 / 2) | 65 / 5 / 61 (⚠️ 4 / 4 / 4) | 79 / 5 / 94 (⚠️ 5 / 4 / 5) | 82 / 5 / 136 (⚠️ 5 / 4 / 5) |
| 16.7.5 | 1534 | 23 | 33 / 5 / 8 (⚠️ 3 / 4 / 2) | 63 / 5 / 61 (⚠️ 3 / 4 / 4) | 77 / 5 / 93 (⚠️ 4 / 4 / 5) | 80 / 5 / 135 (⚠️ 4 / 4 / 5) |
| 16.7.6 | 1515 | 22 | 33 / 5 / 8 (⚠️ 3 / 4 / 2) | 63 / 5 / 61 (⚠️ 3 / 4 / 4) | 77 / 5 / 93 (⚠️ 4 / 4 / 5) | 80 / 5 / 134 (⚠️ 4 / 4 / 5) |
| 16.7.7 | 1514 | 22 | 33 / 5 / 8 (⚠️ 3 / 4 / 2) | 63 / 5 / 61 (⚠️ 3 / 4 / 4) | 77 / 5 / 93 (⚠️ 4 / 4 / 5) | 80 / 5 / 134 (⚠️ 4 / 4 / 5) |
| 16.7.8 | 1490 | 20 | 32 / 5 / 8 (⚠️ 3 / 4 / 2) | 62 / 5 / 61 (⚠️ 3 / 4 / 4) | 76 / 5 / 90 (⚠️ 4 / 4 / 4) | 79 / 5 / 131 (⚠️ 4 / 4 / 4) |
| 16.7.9 | 1463 | 20 | 32 / 5 / 8 (⚠️ 3 / 4 / 2) | 59 / 5 / 61 (⚠️ 3 / 4 / 4) | 73 / 5 / 90 (⚠️ 4 / 4 / 4) | 76 / 5 / 129 (⚠️ 4 / 4 / 4) |
| 16.7.11 | 1460 | 17 | 32 / 3 / 8 (⚠️ 3 / 2 / 2) | 59 / 3 / 60 (⚠️ 3 / 2 / 3) | 73 / 3 / 89 (⚠️ 4 / 2 / 3) | 76 / 3 / 128 (⚠️ 4 / 2 / 3) |
| 16.7.12 | 1459 | 16 | 32 / 3 / 7 (⚠️ 3 / 2 / 1) | 59 / 3 / 59 (⚠️ 3 / 2 / 2) | 73 / 3 / 88 (⚠️ 4 / 2 / 2) | 76 / 3 / 127 (⚠️ 4 / 2 / 2) |
| 16.7.15 | 1458 | 15 | 32 / 3 / 7 (⚠️ 3 / 2 / 1) | 59 / 3 / 59 (⚠️ 3 / 2 / 2) | 72 / 3 / 88 (⚠️ 3 / 2 / 2) | 75 / 3 / 127 (⚠️ 3 / 2 / 2) |
| 16.7.16 | 1457 | 15 | 32 / 3 / 7 (⚠️ 3 / 2 / 1) | 59 / 3 / 59 (⚠️ 3 / 2 / 2) | 72 / 3 / 88 (⚠️ 3 / 2 / 2) | 75 / 3 / 127 (⚠️ 3 / 2 / 2) |
| 17.0 | 1517 | 30 | 33 / 6 / 8 (⚠️ 6 / 4 / 2) | 64 / 5 / 61 (⚠️ 6 / 4 / 4) | 78 / 5 / 92 (⚠️ 7 / 4 / 5) | 82 / 5 / 136 (⚠️ 8 / 4 / 5) |
| 17.0.1 | 1514 | 27 | 32 / 6 / 8 (⚠️ 5 / 4 / 2) | 63 / 5 / 61 (⚠️ 5 / 4 / 4) | 77 / 5 / 92 (⚠️ 6 / 4 / 5) | 81 / 5 / 136 (⚠️ 7 / 4 / 5) |
| 17.0.3 | 1512 | 25 | 32 / 6 / 8 (⚠️ 5 / 4 / 2) | 63 / 5 / 61 (⚠️ 5 / 4 / 4) | 77 / 5 / 92 (⚠️ 6 / 4 / 5) | 80 / 5 / 136 (⚠️ 6 / 4 / 5) |
| 17.1 | 1474 | 25 | 32 / 6 / 8 (⚠️ 5 / 4 / 2) | 63 / 5 / 61 (⚠️ 5 / 4 / 4) | 77 / 5 / 90 (⚠️ 6 / 4 / 5) | 80 / 5 / 131 (⚠️ 6 / 4 / 5) |
| 17.1.2 | 1475 | 23 | 31 / 6 / 8 (⚠️ 4 / 4 / 2) | 62 / 5 / 61 (⚠️ 4 / 4 / 4) | 79 / 5 / 90 (⚠️ 5 / 4 / 5) | 82 / 5 / 131 (⚠️ 5 / 4 / 5) |
| 17.2 | 1452 | 22 | 31 / 6 / 7 (⚠️ 4 / 4 / 2) | 62 / 5 / 60 (⚠️ 4 / 4 / 4) | 78 / 5 / 88 (⚠️ 4 / 4 / 5) | 81 / 5 / 128 (⚠️ 4 / 4 / 5) |
| 17.3 | 1432 | 21 | 30 / 5 / 7 (⚠️ 3 / 4 / 2) | 60 / 5 / 60 (⚠️ 3 / 4 / 4) | 76 / 5 / 87 (⚠️ 3 / 4 / 5) | 79 / 5 / 127 (⚠️ 3 / 4 / 5) |
| 17.4 | 1394 | 20 | 31 / 5 / 7 (⚠️ 3 / 4 / 2) | 59 / 5 / 61 (⚠️ 3 / 4 / 5) | 75 / 5 / 88 (⚠️ 3 / 4 / 6) | 78 / 5 / 126 (⚠️ 3 / 4 / 6) |
| 17.4.1 | 1393 | 20 | 31 / 5 / 7 (⚠️ 3 / 4 / 2) | 59 / 5 / 61 (⚠️ 3 / 4 / 5) | 75 / 5 / 88 (⚠️ 3 / 4 / 6) | 78 / 5 / 126 (⚠️ 3 / 4 / 6) |
| 17.5 | 1344 | 19 | 29 / 5 / 7 (⚠️ 3 / 4 / 2) | 55 / 5 / 61 (⚠️ 3 / 4 / 5) | 70 / 5 / 85 (⚠️ 3 / 4 / 5) | 73 / 5 / 122 (⚠️ 3 / 4 / 5) |
| 17.6 | 1304 | 19 | 29 / 5 / 7 (⚠️ 3 / 4 / 2) | 51 / 5 / 61 (⚠️ 3 / 4 / 5) | 65 / 5 / 85 (⚠️ 3 / 4 / 5) | 68 / 5 / 119 (⚠️ 3 / 4 / 5) |
| 17.7 | 1296 | 19 | 30 / 5 / 7 (⚠️ 3 / 4 / 2) | 52 / 5 / 60 (⚠️ 3 / 4 / 5) | 72 / 5 / 85 (⚠️ 3 / 4 / 5) | 75 / 5 / 118 (⚠️ 3 / 4 / 5) |
| 17.7.1 | 1273 | 19 | 30 / 5 / 7 (⚠️ 3 / 4 / 2) | 51 / 5 / 58 (⚠️ 3 / 4 / 5) | 71 / 5 / 83 (⚠️ 3 / 4 / 5) | 74 / 5 / 113 (⚠️ 3 / 4 / 5) |
| 17.7.2 | 1271 | 17 | 29 / 5 / 7 (⚠️ 2 / 4 / 2) | 50 / 5 / 58 (⚠️ 2 / 4 / 5) | 70 / 5 / 83 (⚠️ 2 / 4 / 5) | 73 / 5 / 113 (⚠️ 2 / 4 / 5) |
| 17.7.3 | 1254 | 17 | 28 / 5 / 7 (⚠️ 2 / 4 / 2) | 49 / 5 / 58 (⚠️ 2 / 4 / 5) | 68 / 5 / 83 (⚠️ 2 / 4 / 5) | 71 / 5 / 112 (⚠️ 2 / 4 / 5) |
| 17.7.4 | 1235 | 17 | 26 / 5 / 7 (⚠️ 2 / 4 / 2) | 47 / 5 / 56 (⚠️ 2 / 4 / 5) | 66 / 5 / 81 (⚠️ 2 / 4 / 5) | 69 / 5 / 110 (⚠️ 2 / 4 / 5) |
| 17.7.5 | 1233 | 15 | 26 / 3 / 7 (⚠️ 2 / 2 / 2) | 47 / 3 / 56 (⚠️ 2 / 2 / 5) | 66 / 3 / 81 (⚠️ 2 / 2 / 5) | 69 / 3 / 110 (⚠️ 2 / 2 / 5) |
| 17.7.6 | 1183 | 13 | 25 / 3 / 7 (⚠️ 2 / 2 / 2) | 46 / 3 / 55 (⚠️ 2 / 2 / 4) | 62 / 3 / 79 (⚠️ 2 / 2 / 4) | 65 / 3 / 106 (⚠️ 2 / 2 / 4) |
| 17.7.7 | 1153 | 13 | 23 / 3 / 7 (⚠️ 2 / 2 / 2) | 42 / 3 / 55 (⚠️ 2 / 2 / 4) | 58 / 3 / 79 (⚠️ 2 / 2 / 4) | 61 / 3 / 106 (⚠️ 2 / 2 / 4) |
| 17.7.9 | 1134 | 12 | 20 / 3 / 7 (⚠️ 2 / 2 / 2) | 38 / 3 / 54 (⚠️ 2 / 2 / 3) | 54 / 3 / 78 (⚠️ 2 / 2 / 3) | 57 / 3 / 105 (⚠️ 2 / 2 / 3) |
| 17.7.10 | 1133 | 11 | 20 / 3 / 6 (⚠️ 2 / 2 / 1) | 38 / 3 / 53 (⚠️ 2 / 2 / 2) | 54 / 3 / 77 (⚠️ 2 / 2 / 2) | 57 / 3 / 104 (⚠️ 2 / 2 / 2) |
| 17.7.11 | 1132 | 11 | 20 / 3 / 6 (⚠️ 2 / 2 / 1) | 38 / 3 / 53 (⚠️ 2 / 2 / 2) | 54 / 3 / 77 (⚠️ 2 / 2 / 2) | 57 / 3 / 104 (⚠️ 2 / 2 / 2) |
| 17.7.12 | 1131 | 11 | 20 / 2 / 6 (⚠️ 2 / 2 / 1) | 38 / 2 / 53 (⚠️ 2 / 2 / 2) | 54 / 2 / 77 (⚠️ 2 / 2 / 2) | 57 / 2 / 104 (⚠️ 2 / 2 / 2) |
| 18.0 | 1251 | 19 | 30 / 5 / 7 (⚠️ 3 / 4 / 2) | 52 / 5 / 59 (⚠️ 3 / 4 / 5) | 72 / 5 / 84 (⚠️ 3 / 4 / 5) | 75 / 5 / 113 (⚠️ 3 / 4 / 5) |
| 18.0.1 | 1250 | 19 | 30 / 5 / 7 (⚠️ 3 / 4 / 2) | 52 / 5 / 59 (⚠️ 3 / 4 / 5) | 72 / 5 / 85 (⚠️ 3 / 4 / 5) | 76 / 5 / 113 (⚠️ 3 / 4 / 5) |
| 18.1 | 1206 | 19 | 30 / 5 / 7 (⚠️ 3 / 4 / 2) | 51 / 5 / 57 (⚠️ 3 / 4 / 5) | 71 / 5 / 83 (⚠️ 3 / 4 / 5) | 75 / 5 / 105 (⚠️ 3 / 4 / 5) |
| 18.1.1 | 1218 | 17 | 32 / 5 / 7 (⚠️ 2 / 4 / 2) | 53 / 5 / 57 (⚠️ 2 / 4 / 5) | 84 / 5 / 83 (⚠️ 2 / 4 / 5) | 88 / 5 / 105 (⚠️ 2 / 4 / 5) |
| 18.2 | 1177 | 17 | 30 / 5 / 7 (⚠️ 2 / 4 / 2) | 51 / 5 / 56 (⚠️ 2 / 4 / 5) | 80 / 5 / 81 (⚠️ 2 / 4 / 5) | 84 / 5 / 102 (⚠️ 2 / 4 / 5) |
| 18.3 | 1139 | 16 | 28 / 5 / 7 (⚠️ 2 / 4 / 2) | 49 / 5 / 54 (⚠️ 2 / 4 / 5) | 75 / 5 / 79 (⚠️ 2 / 4 / 5) | 79 / 5 / 100 (⚠️ 2 / 4 / 5) |
| 18.3.1 | 1137 | 14 | 28 / 3 / 7 (⚠️ 2 / 2 / 2) | 49 / 3 / 54 (⚠️ 2 / 2 / 5) | 75 / 3 / 79 (⚠️ 2 / 2 / 5) | 79 / 3 / 100 (⚠️ 2 / 2 / 5) |
| 18.3.2 | 1136 | 13 | 28 / 3 / 7 (⚠️ 2 / 2 / 2) | 49 / 3 / 53 (⚠️ 2 / 2 / 4) | 75 / 3 / 78 (⚠️ 2 / 2 / 4) | 79 / 3 / 99 (⚠️ 2 / 2 / 4) |
| 18.4 | 1060 | 13 | 29 / 3 / 7 (⚠️ 2 / 2 / 2) | 50 / 3 / 53 (⚠️ 2 / 2 / 4) | 75 / 3 / 78 (⚠️ 2 / 2 / 4) | 79 / 3 / 95 (⚠️ 2 / 2 / 4) |
| 18.4.1 | 1065 | 12 | 32 / 3 / 7 (⚠️ 2 / 2 / 2) | 53 / 3 / 53 (⚠️ 2 / 2 / 4) | 80 / 3 / 79 (⚠️ 2 / 2 / 5) | 85 / 3 / 96 (⚠️ 2 / 2 / 5) |
| 18.5 | 1028 | 12 | 30 / 3 / 7 (⚠️ 2 / 2 / 2) | 49 / 3 / 53 (⚠️ 2 / 2 / 4) | 75 / 3 / 76 (⚠️ 2 / 2 / 5) | 80 / 3 / 93 (⚠️ 2 / 2 / 5) |
| 18.6 | 1006 | 10 | 30 / 3 / 7 (⚠️ 2 / 2 / 2) | 51 / 3 / 49 (⚠️ 2 / 2 / 3) | 76 / 3 / 70 (⚠️ 2 / 2 / 3) | 81 / 3 / 87 (⚠️ 2 / 2 / 3) |
| 18.6.2 | 1005 | 9 | 30 / 3 / 6 (⚠️ 2 / 2 / 1) | 51 / 3 / 48 (⚠️ 2 / 2 / 2) | 76 / 3 / 69 (⚠️ 2 / 2 / 2) | 81 / 3 / 86 (⚠️ 2 / 2 / 2) |
| 18.7 | 991 | 9 | 29 / 3 / 6 (⚠️ 2 / 2 / 1) | 50 / 3 / 48 (⚠️ 2 / 2 / 2) | 75 / 3 / 69 (⚠️ 2 / 2 / 2) | 79 / 3 / 86 (⚠️ 2 / 2 / 2) |
| 18.7.1 | 990 | 9 | 29 / 3 / 6 (⚠️ 2 / 2 / 1) | 50 / 3 / 48 (⚠️ 2 / 2 / 2) | 75 / 3 / 69 (⚠️ 2 / 2 / 2) | 79 / 3 / 85 (⚠️ 2 / 2 / 2) |
| 26.0 | 945 | 9 | 28 / 3 / 6 (⚠️ 2 / 2 / 1) | 48 / 3 / 46 (⚠️ 2 / 2 / 2) | 73 / 3 / 67 (⚠️ 2 / 2 / 2) | 77 / 3 / 84 (⚠️ 2 / 2 / 2) |
| 26.0.1 | 944 | 9 | 28 / 3 / 6 (⚠️ 2 / 2 / 1) | 48 / 3 / 46 (⚠️ 2 / 2 / 2) | 73 / 3 / 67 (⚠️ 2 / 2 / 2) | 77 / 3 / 83 (⚠️ 2 / 2 / 2) |

Releases that changed nothing are left out. `python3 db/tools/make_coverage.py --version 17.0` prints every CVE behind a line; on the phone, `hisnctl audit --all` does.

## Flaws used in attacks, by version

**fixed**: iOS has the fix. **1** to **4**: closed from this level. **R**: repaired at every level. **1+** to **4+**: made harder from this level. **no**: not fixed and not addressed; only an update helps. **?**: Apple does not say. **n/a**: the faulty code is not in this version.

| CVE | Component | 15.4.1 | 15.8.6 | 16.5 | 16.6.1 | 17.0 | 17.3.1 | 18.7.1 | 26.0.1 |
|---|---|---|---|---|---|---|---|---|---|
| [CVE-2022-2294](https://nvd.nist.gov/vuln/detail/CVE-2022-2294) | WebRTC | **4** | fixed | fixed | fixed | fixed | fixed | fixed | fixed |
| [CVE-2022-26771](https://nvd.nist.gov/vuln/detail/CVE-2022-26771) | IOSurfaceAccelerator | no | fixed | fixed | fixed | fixed | fixed | fixed | fixed |
| [CVE-2022-32793](https://nvd.nist.gov/vuln/detail/CVE-2022-32793) | GPU Drivers | no | fixed | fixed | fixed | fixed | fixed | fixed | fixed |
| [CVE-2022-32893](https://nvd.nist.gov/vuln/detail/CVE-2022-32893) | WebKit | 3+ | fixed | fixed | fixed | fixed | fixed | fixed | fixed |
| [CVE-2022-32894](https://nvd.nist.gov/vuln/detail/CVE-2022-32894) | Kernel | no | fixed | fixed | fixed | fixed | fixed | fixed | fixed |
| [CVE-2022-32917](https://nvd.nist.gov/vuln/detail/CVE-2022-32917) | Kernel | no | fixed | fixed | fixed | fixed | fixed | fixed | fixed |
| [CVE-2022-42827](https://nvd.nist.gov/vuln/detail/CVE-2022-42827) | Kernel | no | fixed | fixed | fixed | fixed | fixed | fixed | fixed |
| [CVE-2022-42856](https://nvd.nist.gov/vuln/detail/CVE-2022-42856) | WebKit | **1** | fixed | fixed | fixed | fixed | fixed | fixed | fixed |
| [CVE-2022-48503](https://nvd.nist.gov/vuln/detail/CVE-2022-48503) | JavaScriptCore | **3** | fixed | fixed | fixed | fixed | fixed | fixed | fixed |
| [CVE-2022-48618](https://nvd.nist.gov/vuln/detail/CVE-2022-48618) | Kernel | no | no | fixed | fixed | fixed | fixed | fixed | fixed |
| [CVE-2023-5217](https://nvd.nist.gov/vuln/detail/CVE-2023-5217) | WebRTC | no | no | **4** | **4** | **4** | fixed | fixed | fixed |
| [CVE-2023-23529](https://nvd.nist.gov/vuln/detail/CVE-2023-23529) | WebKit | **1** | fixed | fixed | fixed | fixed | fixed | fixed | fixed |
| [CVE-2023-28204](https://nvd.nist.gov/vuln/detail/CVE-2023-28204) | WebKit | no | fixed | fixed | fixed | fixed | fixed | fixed | fixed |
| [CVE-2023-28205](https://nvd.nist.gov/vuln/detail/CVE-2023-28205) | WebKit | 3+ | fixed | fixed | fixed | fixed | fixed | fixed | fixed |
| [CVE-2023-28206](https://nvd.nist.gov/vuln/detail/CVE-2023-28206) | IOSurfaceAccelerator | no | fixed | fixed | fixed | fixed | fixed | fixed | fixed |
| [CVE-2023-32373](https://nvd.nist.gov/vuln/detail/CVE-2023-32373) | WebKit | **R** | fixed | fixed | fixed | fixed | fixed | fixed | fixed |
| [CVE-2023-32409](https://nvd.nist.gov/vuln/detail/CVE-2023-32409) | WebKit | no | fixed | fixed | fixed | fixed | fixed | fixed | fixed |
| [CVE-2023-32434](https://nvd.nist.gov/vuln/detail/CVE-2023-32434) | Kernel | no | fixed | no | fixed | fixed | fixed | fixed | fixed |
| [CVE-2023-32435](https://nvd.nist.gov/vuln/detail/CVE-2023-32435) | WebKit | **3** | fixed | fixed | fixed | fixed | fixed | fixed | fixed |
| [CVE-2023-32439](https://nvd.nist.gov/vuln/detail/CVE-2023-32439) | WebKit | **1** | fixed | **1** | fixed | fixed | fixed | fixed | fixed |
| [CVE-2023-37450](https://nvd.nist.gov/vuln/detail/CVE-2023-37450) | WebKit | **1** | fixed | **1** | fixed | fixed | fixed | fixed | fixed |
| [CVE-2023-38606](https://nvd.nist.gov/vuln/detail/CVE-2023-38606) | Kernel | no | fixed | no | fixed | fixed | fixed | fixed | fixed |
| [CVE-2023-41061](https://nvd.nist.gov/vuln/detail/CVE-2023-41061) | Wallet | 1+ | 1+ | 1+ | fixed | fixed | fixed | fixed | fixed |
| [CVE-2023-41064](https://nvd.nist.gov/vuln/detail/CVE-2023-41064) | ImageIO | 1+ | fixed | 1+ | fixed | fixed | fixed | fixed | fixed |
| [CVE-2023-41974](https://nvd.nist.gov/vuln/detail/CVE-2023-41974) | Kernel | no | no | no | no | fixed | fixed | fixed | fixed |
| [CVE-2023-41990](https://nvd.nist.gov/vuln/detail/CVE-2023-41990) | FontParser | no | fixed | fixed | fixed | fixed | fixed | fixed | fixed |
| [CVE-2023-41991](https://nvd.nist.gov/vuln/detail/CVE-2023-41991) | Security | no | no | no | no | no | fixed | fixed | fixed |
| [CVE-2023-41992](https://nvd.nist.gov/vuln/detail/CVE-2023-41992) | Kernel | no | no | no | no | no | fixed | fixed | fixed |
| [CVE-2023-41993](https://nvd.nist.gov/vuln/detail/CVE-2023-41993) | WebKit | **1** | **1** | **1** | **1** | **1** | fixed | fixed | fixed |
| [CVE-2023-42824](https://nvd.nist.gov/vuln/detail/CVE-2023-42824) | Kernel | no | no | no | no | no | fixed | fixed | fixed |
| [CVE-2023-42916](https://nvd.nist.gov/vuln/detail/CVE-2023-42916) | WebKit | no | fixed | no | no | no | fixed | fixed | fixed |
| [CVE-2023-42917](https://nvd.nist.gov/vuln/detail/CVE-2023-42917) | WebKit | **1** | fixed | **1** | **1** | **1** | fixed | fixed | fixed |
| [CVE-2023-43000](https://nvd.nist.gov/vuln/detail/CVE-2023-43000) | WebKit | 3+ | 3+ | 3+ | fixed | fixed | fixed | fixed | fixed |
| [CVE-2023-43010](https://nvd.nist.gov/vuln/detail/CVE-2023-43010) | WebKit | **3** | **3** | **3** | **3** | **3** | fixed | fixed | fixed |
| [CVE-2024-23222](https://nvd.nist.gov/vuln/detail/CVE-2024-23222) | WebKit | **1** | **1** | **1** | **1** | **1** | fixed | fixed | fixed |
| [CVE-2024-23225](https://nvd.nist.gov/vuln/detail/CVE-2024-23225) | Kernel | no | no | no | no | no | no | fixed | fixed |
| [CVE-2024-23296](https://nvd.nist.gov/vuln/detail/CVE-2024-23296) | RTKit | no | no | no | no | no | no | fixed | fixed |
| [CVE-2024-27834](https://nvd.nist.gov/vuln/detail/CVE-2024-27834) | WebKit | 3+ | 3+ | 3+ | 3+ | 3+ | 3+ | fixed | fixed |
| [CVE-2024-44308](https://nvd.nist.gov/vuln/detail/CVE-2024-44308) | JavaScriptCore | n/a | n/a | **1** | **1** | **1** | **1** | fixed | fixed |
| [CVE-2024-44309](https://nvd.nist.gov/vuln/detail/CVE-2024-44309) | WebKit | no | no | no | no | no | no | fixed | fixed |
| [CVE-2025-6558](https://nvd.nist.gov/vuln/detail/CVE-2025-6558) | WebKit | 2+ | 2+ | 2+ | 2+ | 2+ | 2+ | fixed | fixed |
| [CVE-2025-14174](https://nvd.nist.gov/vuln/detail/CVE-2025-14174) | WebKit | n/a | n/a | n/a | n/a | n/a | n/a | 2+ | 2+ |
| [CVE-2025-24085](https://nvd.nist.gov/vuln/detail/CVE-2025-24085) | CoreMedia | no | no | no | no | no | no | fixed | fixed |
| [CVE-2025-24200](https://nvd.nist.gov/vuln/detail/CVE-2025-24200) | Accessibility | **R** | fixed | **R** | **R** | **R** | **R** | fixed | fixed |
| [CVE-2025-24201](https://nvd.nist.gov/vuln/detail/CVE-2025-24201) | WebKit | 2+ | fixed | 2+ | 2+ | 2+ | 2+ | fixed | fixed |
| [CVE-2025-31200](https://nvd.nist.gov/vuln/detail/CVE-2025-31200) | CoreAudio | n/a | n/a | n/a | no | no | no | fixed | fixed |
| [CVE-2025-31201](https://nvd.nist.gov/vuln/detail/CVE-2025-31201) | RPAC | no | no | no | no | no | no | fixed | fixed |
| [CVE-2025-31277](https://nvd.nist.gov/vuln/detail/CVE-2025-31277) | WebKit | n/a | n/a | n/a | n/a | n/a | n/a | fixed | fixed |
| [CVE-2025-43200](https://nvd.nist.gov/vuln/detail/CVE-2025-43200) | Messages | **R** | fixed | **R** | **R** | **R** | **R** | fixed | fixed |
| [CVE-2025-43300](https://nvd.nist.gov/vuln/detail/CVE-2025-43300) | ImageIO | 1+ | fixed | 1+ | 1+ | 1+ | 1+ | fixed | fixed |
| [CVE-2025-43510](https://nvd.nist.gov/vuln/detail/CVE-2025-43510) | Kernel | no | no | no | no | no | no | no | no |
| [CVE-2025-43520](https://nvd.nist.gov/vuln/detail/CVE-2025-43520) | Kernel | no | no | no | no | no | no | no | no |
| [CVE-2025-43529](https://nvd.nist.gov/vuln/detail/CVE-2025-43529) | WebKit | **1** | **1** | **1** | **1** | **1** | **1** | **1** | **1** |
| [CVE-2026-20700](https://nvd.nist.gov/vuln/detail/CVE-2026-20700) | dyld | no | no | no | no | no | no | no | no |
| [CVE-2026-86950](https://nvd.nist.gov/vuln/detail/CVE-2026-86950) | CoreGraphics | **R** | **R** | **R** | **R** | **R** | **R** | **R** | **R** |
| [CVE-2026-111497](https://nvd.nist.gov/vuln/detail/CVE-2026-111497) | brotli | **R** | **R** | **R** | **R** | **R** | **R** | **R** | **R** |
| [CVE-2026-125350](https://nvd.nist.gov/vuln/detail/CVE-2026-125350) | libxslt | **1** | **1** | **1** | **1** | **1** | **1** | **1** | **1** |
| [CVE-2026-145459](https://nvd.nist.gov/vuln/detail/CVE-2026-145459) | MobileBackup | 1+ | 1+ | 1+ | 1+ | 1+ | 1+ | 1+ | 1+ |

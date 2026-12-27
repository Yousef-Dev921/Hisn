[Hisn](../README.md) · [CVE list](COVERAGE.md) · **Supported versions** · [Design](DESIGN.md) · [Testing](TESTING.md) · [Adding a patch](ADDING_A_FIX.md) · [CVE database](../db/README.md)

# Supported iOS versions

Generated from [`db/hisn-db.json`](../db/hisn-db.json) (2026-12-25) with `db/tools/make_coverage.py`. Do not edit manually.

| iOS | Processors |
|---|---|
| 15.0 to 17.3.1 | all |
| 17.4 to 18.7.1 | up to A13 |
| 26.0 to 26.0.1 | A12 and A13 |

These are the versions that Dopamine 3 supports. Dopamine also runs on some betas, such as 26.1 beta 1 to 3. Hisn treats a beta like the final release, so it may count CVEs as fixed that are still open. 17.7.12 is not confirmed with Dopamine yet.

Hisn was tested on an iPhone 14 with iOS 16.5. The other entries on this page are based on the published WebKit source of more than 25 releases from 15.0 to 26.0 and on the symbol lists in Apple's SDKs from 15.2 to 26.0 (`python3 tests/compat/symbols.py` repeats this for the patches). The WebKit source for 18.6 to 18.7.1 is not published; those entries follow from 18.5 and 26.0.

## Confirmed on devices

iOS internals differ by version and processor type. Two complete reports without a problem, from two different people, confirm a version for one processor type; the developer's own test also counts. [How to send a report](../README.md#compatibility-reports).

| iOS | A8 to A11 (arm64) | A12 and later (arm64e) |
|---|---|---|
| 15.0–15.3 | [wanted](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) | [wanted](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) |
| 15.4–15.8 | [wanted](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) | [wanted](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) |
| 16.0–16.3 | [wanted](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) | [wanted](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) |
| 16.4–16.7 | [wanted](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) | **16.5 confirmed** (iPhone14,7, levels 1, 2, 3, 4, tested by the developer) |
| 17.0–17.1 | [wanted](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) | [wanted](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) |
| 17.2–17.3 | [wanted](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) | [wanted](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) |
| 17.4–18.7 | [wanted](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) | [wanted](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) |
| 26.0 | not supported by Dopamine | [wanted](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) |

On iOS 17 and 18, A8 to A11 only exist in iPads.

### Most wanted reports

1. A8 to A11 on 16.7.x (iPhone 8, iPhone X) and on 15.8.x (iPhone 6s, iPhone 7, the first iPhone SE)
2. 15.0 to 15.3 on any device
3. 18.4 to 18.7.1 on A12 or A13
4. 26.0 to 26.0.1 on A12 or A13
5. 17.0 to 17.3.1 on A14 and later
6. iPads, on any version

## Protections by version

| Protection | From level | 15.0–15.3 | 15.4–15.8 | 16.0–16.3 | 16.4–16.7 | 17.0–17.1 | 17.2–17.3 | 17.4–18.7 | 26.0 |
|---|---|---|---|---|---|---|---|---|---|
| Patch: TLS certificates | 1 | yes | yes | yes | yes | yes | yes | check | check |
| Patch: Brotli decompression | 1 | yes | yes | yes | yes | yes | yes | yes | yes |
| Patch: font rendering | 1 | yes | yes | yes | yes | yes | yes | yes | yes |
| Patch: WebKit animations | 1 | yes | yes | yes | yes | iOS | iOS | iOS | iOS |
| Patch: WebKit history | 1 | yes | iOS | iOS | iOS | iOS | iOS | iOS | iOS |
| Patch: WebGL color space | 1 | – | – | – | yes | yes | yes | iOS | iOS |
| Patch: backup databases | 1 | check | check | check | yes | check | check | check | check |
| Patch: iMessage resend | 1 | check | check | check | yes | check | check | check | iOS |
| Patch: USB Restricted Mode | 1 | check | check | check | yes | check | check | check | iOS |
| Optimizing JIT compilers off | 1 | yes | yes | yes | yes | yes | yes | yes | yes |
| XSLT off | 1 | yes | yes | yes | yes | yes | yes | yes | yes |
| WebP and DNG structure checks | 1 | yes | yes | yes | yes | yes | yes | yes | yes |
| No automatic previews of passes in iMessage | 1 | check | check | check | yes | check | check | check | check |
| Common image formats only | 1 | yes | yes | yes | yes | yes | web | web | web |
| No PDF images in web pages | 1 | – | – | yes | yes | yes | yes | yes | yes |
| IOKit blocked for web pages | 1 | – | – | yes | yes | iOS | iOS | iOS | iOS |
| WebGL, WebGPU, Web Audio and rarely used web features off | 2 | pages | yes | yes | yes | yes | yes | yes | yes |
| Restoring from a computer blocked | 2 | check | check | check | yes | check | check | check | check |
| 3D model previews blocked | 2 | check | check | check | yes | check | check | check | check |
| AirDrop asks before every file | 2 | check | check | check | yes | check | check | check | check |
| JIT and WebAssembly off | 3 | yes | yes | yes | yes | yes | yes | yes | yes |
| WebRTC off | 4 | yes | yes | yes | yes | yes | yes | yes | yes |
| MathML off | 4 | – | yes | yes | yes | yes | yes | yes | yes |
| Apple's Lockdown Mode for web pages | 4 | – | – | yes | yes | yes | yes | yes | yes |
| No Siri, Today View or Search on the Lock Screen | 4 | yes | yes | yes | yes | yes | yes | yes | yes |

- yes: all functions and switches that the protection needs exist in this version.
- iOS: this version already has its own fix, format list or sandbox rule, so Hisn does nothing. Every patch is also skipped from the first version with Apple's fix, for example from 15.8.4, 16.7.11, 17.7.5 and 18.3.1 for iMessage and USB.
- web: WebKit has its own format list for web pages; other apps are not limited.
- pages: off in pages; workers have no Web Audio or WebGL in these versions anyway.
- WebGPU can be turned off from iOS 17.0 on. Link pings cannot be turned off on iOS 26.
- check: expected to work, but one internal detail was only confirmed elsewhere: private method names on iOS 16.5, or the layout of the certificate list (needed from 18.4 on) on macOS 27. If a class or function is missing, Hisn changes nothing there and `hisnctl verify` reports it. `verify` does not detect a different layout of the certificate list or a backup file without a readable path.
- –: not available in this version and not counted.

## CVE counts by version

CVEs that the version lacks Apple's fix for. ⚠️ counts those exploited in the wild.

| iOS | Not fixed | ⚠️ | Level 1: blocked / patched / mitigated | Level 2 | Level 3 | Level 4 |
|---|---|---|---|---|---|---|
| 15.0 | 2127 | 61 | 49 / 7 / 8 (⚠️ 9 / 6 / 4) | 72 / 7 / 75 (⚠️ 9 / 6 / 6) | 88 / 7 / 137 (⚠️ 12 / 6 / 11) | 90 / 7 / 173 (⚠️ 13 / 6 / 11) |
| 15.0.2 | 2126 | 60 | 50 / 7 / 8 (⚠️ 9 / 6 / 4) | 73 / 7 / 75 (⚠️ 9 / 6 / 6) | 89 / 7 / 137 (⚠️ 12 / 6 / 11) | 91 / 7 / 173 (⚠️ 13 / 6 / 11) |
| 15.1 | 2100 | 59 | 50 / 7 / 8 (⚠️ 9 / 6 / 4) | 73 / 7 / 73 (⚠️ 9 / 6 / 6) | 89 / 7 / 134 (⚠️ 12 / 6 / 11) | 91 / 7 / 169 (⚠️ 13 / 6 / 11) |
| 15.2 | 2051 | 57 | 50 / 7 / 7 (⚠️ 9 / 6 / 4) | 73 / 7 / 65 (⚠️ 9 / 6 / 6) | 89 / 7 / 120 (⚠️ 12 / 6 / 10) | 91 / 7 / 155 (⚠️ 13 / 6 / 10) |
| 15.2.1 | 2050 | 57 | 50 / 7 / 7 (⚠️ 9 / 6 / 4) | 73 / 7 / 65 (⚠️ 9 / 6 / 6) | 89 / 7 / 120 (⚠️ 12 / 6 / 10) | 91 / 7 / 155 (⚠️ 13 / 6 / 10) |
| 15.3 | 2040 | 56 | 50 / 7 / 7 (⚠️ 9 / 6 / 4) | 73 / 7 / 64 (⚠️ 9 / 6 / 6) | 89 / 7 / 118 (⚠️ 12 / 6 / 10) | 91 / 7 / 153 (⚠️ 13 / 6 / 10) |
| 15.3.1 | 2039 | 55 | 50 / 6 / 7 (⚠️ 9 / 5 / 4) | 73 / 6 / 64 (⚠️ 9 / 5 / 6) | 89 / 6 / 118 (⚠️ 12 / 5 / 10) | 91 / 6 / 153 (⚠️ 13 / 5 / 10) |
| 15.4 | 1997 | 55 | 50 / 6 / 7 (⚠️ 9 / 5 / 4) | 74 / 6 / 64 (⚠️ 9 / 5 / 6) | 90 / 6 / 116 (⚠️ 12 / 5 / 10) | 92 / 6 / 150 (⚠️ 13 / 5 / 10) |
| 15.4.1 | 1996 | 54 | 50 / 6 / 7 (⚠️ 9 / 5 / 4) | 74 / 6 / 64 (⚠️ 9 / 5 / 6) | 90 / 6 / 116 (⚠️ 12 / 5 / 10) | 92 / 6 / 150 (⚠️ 13 / 5 / 10) |
| 15.5 | 1956 | 53 | 47 / 6 / 7 (⚠️ 9 / 5 / 4) | 70 / 6 / 64 (⚠️ 9 / 5 / 6) | 86 / 6 / 115 (⚠️ 12 / 5 / 10) | 88 / 6 / 148 (⚠️ 13 / 5 / 10) |
| 15.6 | 1912 | 50 | 46 / 6 / 7 (⚠️ 9 / 5 / 4) | 69 / 6 / 64 (⚠️ 9 / 5 / 6) | 84 / 6 / 113 (⚠️ 11 / 5 / 10) | 85 / 6 / 146 (⚠️ 11 / 5 / 10) |
| 15.6.1 | 1910 | 48 | 46 / 6 / 7 (⚠️ 9 / 5 / 4) | 69 / 6 / 64 (⚠️ 9 / 5 / 6) | 84 / 6 / 112 (⚠️ 11 / 5 / 9) | 85 / 6 / 145 (⚠️ 11 / 5 / 9) |
| 15.7 | 1891 | 47 | 46 / 6 / 7 (⚠️ 9 / 5 / 4) | 68 / 6 / 64 (⚠️ 9 / 5 / 6) | 81 / 6 / 112 (⚠️ 11 / 5 / 9) | 82 / 6 / 145 (⚠️ 11 / 5 / 9) |
| 15.7.1 | 1873 | 46 | 45 / 6 / 7 (⚠️ 9 / 5 / 4) | 67 / 6 / 63 (⚠️ 9 / 5 / 6) | 80 / 6 / 111 (⚠️ 11 / 5 / 9) | 81 / 6 / 144 (⚠️ 11 / 5 / 9) |
| 15.7.2 | 1852 | 45 | 43 / 6 / 7 (⚠️ 8 / 5 / 4) | 65 / 6 / 63 (⚠️ 8 / 5 / 6) | 78 / 6 / 109 (⚠️ 10 / 5 / 9) | 79 / 6 / 142 (⚠️ 10 / 5 / 9) |
| 15.7.3 | 1847 | 45 | 43 / 6 / 7 (⚠️ 8 / 5 / 4) | 65 / 6 / 63 (⚠️ 8 / 5 / 6) | 78 / 6 / 109 (⚠️ 10 / 5 / 9) | 79 / 6 / 142 (⚠️ 10 / 5 / 9) |
| 15.7.4 | 1822 | 44 | 41 / 6 / 7 (⚠️ 7 / 5 / 4) | 63 / 6 / 61 (⚠️ 7 / 5 / 6) | 76 / 6 / 106 (⚠️ 9 / 5 / 9) | 77 / 6 / 139 (⚠️ 9 / 5 / 9) |
| 15.7.5 | 1820 | 42 | 41 / 6 / 7 (⚠️ 7 / 5 / 4) | 63 / 6 / 61 (⚠️ 7 / 5 / 6) | 76 / 6 / 105 (⚠️ 9 / 5 / 8) | 77 / 6 / 138 (⚠️ 9 / 5 / 8) |
| 15.7.6 | 1802 | 40 | 41 / 5 / 7 (⚠️ 7 / 4 / 4) | 63 / 5 / 61 (⚠️ 7 / 4 / 6) | 76 / 5 / 105 (⚠️ 9 / 4 / 8) | 77 / 5 / 138 (⚠️ 9 / 4 / 8) |
| 15.7.7 | 1800 | 38 | 40 / 5 / 7 (⚠️ 6 / 4 / 4) | 62 / 5 / 61 (⚠️ 6 / 4 / 6) | 74 / 5 / 105 (⚠️ 7 / 4 / 8) | 75 / 5 / 138 (⚠️ 7 / 4 / 8) |
| 15.7.8 | 1772 | 34 | 38 / 5 / 7 (⚠️ 5 / 4 / 4) | 60 / 5 / 61 (⚠️ 5 / 4 / 6) | 72 / 5 / 105 (⚠️ 6 / 4 / 8) | 73 / 5 / 138 (⚠️ 6 / 4 / 8) |
| 15.7.9 | 1771 | 33 | 38 / 5 / 6 (⚠️ 5 / 4 / 3) | 60 / 5 / 60 (⚠️ 5 / 4 / 5) | 72 / 5 / 104 (⚠️ 6 / 4 / 7) | 73 / 5 / 137 (⚠️ 6 / 4 / 7) |
| 15.8 | 1770 | 32 | 38 / 5 / 6 (⚠️ 5 / 4 / 3) | 60 / 5 / 60 (⚠️ 5 / 4 / 5) | 72 / 5 / 104 (⚠️ 6 / 4 / 7) | 73 / 5 / 137 (⚠️ 6 / 4 / 7) |
| 15.8.1 | 1769 | 30 | 37 / 5 / 6 (⚠️ 4 / 4 / 3) | 59 / 5 / 60 (⚠️ 4 / 4 / 5) | 71 / 5 / 105 (⚠️ 5 / 4 / 7) | 72 / 5 / 138 (⚠️ 5 / 4 / 7) |
| 15.8.4 | 1766 | 27 | 37 / 3 / 6 (⚠️ 4 / 2 / 3) | 59 / 3 / 59 (⚠️ 4 / 2 / 4) | 71 / 3 / 104 (⚠️ 5 / 2 / 6) | 72 / 3 / 137 (⚠️ 5 / 2 / 6) |
| 15.8.5 | 1765 | 26 | 37 / 3 / 5 (⚠️ 4 / 2 / 2) | 59 / 3 / 58 (⚠️ 4 / 2 / 3) | 71 / 3 / 103 (⚠️ 5 / 2 / 5) | 72 / 3 / 136 (⚠️ 5 / 2 / 5) |
| 15.8.7 | 1761 | 22 | 36 / 3 / 5 (⚠️ 3 / 2 / 2) | 58 / 3 / 58 (⚠️ 3 / 2 / 3) | 69 / 3 / 102 (⚠️ 3 / 2 / 4) | 70 / 3 / 135 (⚠️ 3 / 2 / 4) |
| 15.8.8 | 1760 | 22 | 36 / 3 / 5 (⚠️ 3 / 2 / 2) | 58 / 3 / 58 (⚠️ 3 / 2 / 3) | 69 / 3 / 102 (⚠️ 3 / 2 / 4) | 70 / 3 / 135 (⚠️ 3 / 2 / 4) |
| 16.0 | 1852 | 47 | 46 / 6 / 9 (⚠️ 9 / 5 / 4) | 68 / 6 / 64 (⚠️ 9 / 5 / 6) | 81 / 6 / 113 (⚠️ 11 / 5 / 9) | 85 / 6 / 159 (⚠️ 12 / 5 / 9) |
| 16.0.3 | 1851 | 47 | 46 / 6 / 9 (⚠️ 9 / 5 / 4) | 68 / 6 / 64 (⚠️ 9 / 5 / 6) | 81 / 6 / 113 (⚠️ 11 / 5 / 9) | 85 / 6 / 159 (⚠️ 12 / 5 / 9) |
| 16.1 | 1808 | 46 | 45 / 6 / 9 (⚠️ 9 / 5 / 4) | 67 / 6 / 63 (⚠️ 9 / 5 / 6) | 80 / 6 / 111 (⚠️ 11 / 5 / 9) | 84 / 6 / 157 (⚠️ 12 / 5 / 9) |
| 16.1.1 | 1806 | 46 | 45 / 6 / 9 (⚠️ 9 / 5 / 4) | 67 / 6 / 63 (⚠️ 9 / 5 / 6) | 80 / 6 / 111 (⚠️ 11 / 5 / 9) | 84 / 6 / 157 (⚠️ 12 / 5 / 9) |
| 16.2 | 1759 | 44 | 44 / 6 / 9 (⚠️ 8 / 5 / 4) | 66 / 6 / 63 (⚠️ 8 / 5 / 6) | 79 / 6 / 106 (⚠️ 10 / 5 / 9) | 83 / 6 / 152 (⚠️ 11 / 5 / 9) |
| 16.3 | 1738 | 43 | 43 / 6 / 9 (⚠️ 8 / 5 / 4) | 65 / 6 / 63 (⚠️ 8 / 5 / 6) | 78 / 6 / 103 (⚠️ 10 / 5 / 9) | 82 / 6 / 149 (⚠️ 11 / 5 / 9) |
| 16.3.1 | 1735 | 42 | 42 / 6 / 9 (⚠️ 7 / 5 / 4) | 64 / 6 / 63 (⚠️ 7 / 5 / 6) | 77 / 6 / 103 (⚠️ 9 / 5 / 9) | 81 / 6 / 149 (⚠️ 10 / 5 / 9) |
| 16.4 | 1686 | 42 | 42 / 7 / 9 (⚠️ 8 / 5 / 4) | 67 / 6 / 63 (⚠️ 8 / 5 / 6) | 79 / 6 / 102 (⚠️ 9 / 5 / 9) | 83 / 6 / 147 (⚠️ 10 / 5 / 9) |
| 16.4.1 | 1684 | 40 | 42 / 7 / 9 (⚠️ 8 / 5 / 4) | 67 / 6 / 63 (⚠️ 8 / 5 / 6) | 79 / 6 / 101 (⚠️ 9 / 5 / 8) | 83 / 6 / 146 (⚠️ 10 / 5 / 8) |
| 16.5 | 1639 | 37 | 42 / 6 / 9 (⚠️ 8 / 4 / 4) | 67 / 5 / 62 (⚠️ 8 / 4 / 6) | 79 / 5 / 100 (⚠️ 9 / 4 / 8) | 83 / 5 / 144 (⚠️ 10 / 4 / 8) |
| 16.5.1 | 1640 | 36 | 41 / 6 / 9 (⚠️ 7 / 4 / 4) | 66 / 5 / 62 (⚠️ 7 / 4 / 6) | 78 / 5 / 101 (⚠️ 8 / 4 / 8) | 82 / 5 / 145 (⚠️ 9 / 4 / 8) |
| 16.6 | 1595 | 33 | 38 / 6 / 9 (⚠️ 6 / 4 / 4) | 62 / 5 / 62 (⚠️ 6 / 4 / 6) | 74 / 5 / 98 (⚠️ 7 / 4 / 7) | 78 / 5 / 142 (⚠️ 8 / 4 / 7) |
| 16.6.1 | 1593 | 31 | 38 / 6 / 7 (⚠️ 6 / 4 / 2) | 62 / 5 / 60 (⚠️ 6 / 4 / 4) | 74 / 5 / 96 (⚠️ 7 / 4 / 5) | 78 / 5 / 140 (⚠️ 8 / 4 / 5) |
| 16.7 | 1572 | 28 | 36 / 6 / 7 (⚠️ 5 / 4 / 2) | 60 / 5 / 60 (⚠️ 5 / 4 / 4) | 72 / 5 / 96 (⚠️ 6 / 4 / 5) | 76 / 5 / 140 (⚠️ 7 / 4 / 5) |
| 16.7.1 | 1570 | 26 | 36 / 6 / 7 (⚠️ 5 / 4 / 2) | 60 / 5 / 60 (⚠️ 5 / 4 / 4) | 72 / 5 / 96 (⚠️ 6 / 4 / 5) | 75 / 5 / 140 (⚠️ 6 / 4 / 5) |
| 16.7.2 | 1547 | 26 | 36 / 6 / 7 (⚠️ 5 / 4 / 2) | 60 / 5 / 60 (⚠️ 5 / 4 / 4) | 72 / 5 / 94 (⚠️ 6 / 4 / 5) | 75 / 5 / 136 (⚠️ 6 / 4 / 5) |
| 16.7.3 | 1543 | 24 | 35 / 6 / 7 (⚠️ 4 / 4 / 2) | 66 / 5 / 60 (⚠️ 4 / 4 / 4) | 79 / 5 / 94 (⚠️ 5 / 4 / 5) | 82 / 5 / 136 (⚠️ 5 / 4 / 5) |
| 16.7.5 | 1534 | 23 | 34 / 5 / 7 (⚠️ 3 / 4 / 2) | 64 / 5 / 60 (⚠️ 3 / 4 / 4) | 77 / 5 / 93 (⚠️ 4 / 4 / 5) | 80 / 5 / 135 (⚠️ 4 / 4 / 5) |
| 16.7.6 | 1515 | 22 | 34 / 5 / 7 (⚠️ 3 / 4 / 2) | 64 / 5 / 60 (⚠️ 3 / 4 / 4) | 77 / 5 / 93 (⚠️ 4 / 4 / 5) | 80 / 5 / 134 (⚠️ 4 / 4 / 5) |
| 16.7.7 | 1514 | 22 | 34 / 5 / 7 (⚠️ 3 / 4 / 2) | 64 / 5 / 60 (⚠️ 3 / 4 / 4) | 77 / 5 / 93 (⚠️ 4 / 4 / 5) | 80 / 5 / 134 (⚠️ 4 / 4 / 5) |
| 16.7.8 | 1490 | 20 | 33 / 5 / 7 (⚠️ 3 / 4 / 2) | 63 / 5 / 60 (⚠️ 3 / 4 / 4) | 76 / 5 / 90 (⚠️ 4 / 4 / 4) | 79 / 5 / 131 (⚠️ 4 / 4 / 4) |
| 16.7.9 | 1463 | 20 | 33 / 5 / 7 (⚠️ 3 / 4 / 2) | 60 / 5 / 60 (⚠️ 3 / 4 / 4) | 73 / 5 / 90 (⚠️ 4 / 4 / 4) | 76 / 5 / 129 (⚠️ 4 / 4 / 4) |
| 16.7.11 | 1460 | 17 | 33 / 3 / 7 (⚠️ 3 / 2 / 2) | 60 / 3 / 59 (⚠️ 3 / 2 / 3) | 73 / 3 / 89 (⚠️ 4 / 2 / 3) | 76 / 3 / 128 (⚠️ 4 / 2 / 3) |
| 16.7.12 | 1459 | 16 | 33 / 3 / 6 (⚠️ 3 / 2 / 1) | 60 / 3 / 58 (⚠️ 3 / 2 / 2) | 73 / 3 / 88 (⚠️ 4 / 2 / 2) | 76 / 3 / 127 (⚠️ 4 / 2 / 2) |
| 16.7.15 | 1458 | 15 | 33 / 3 / 6 (⚠️ 3 / 2 / 1) | 60 / 3 / 58 (⚠️ 3 / 2 / 2) | 72 / 3 / 88 (⚠️ 3 / 2 / 2) | 75 / 3 / 127 (⚠️ 3 / 2 / 2) |
| 16.7.16 | 1457 | 15 | 33 / 3 / 6 (⚠️ 3 / 2 / 1) | 60 / 3 / 58 (⚠️ 3 / 2 / 2) | 72 / 3 / 88 (⚠️ 3 / 2 / 2) | 75 / 3 / 127 (⚠️ 3 / 2 / 2) |
| 17.0 | 1517 | 30 | 34 / 6 / 7 (⚠️ 6 / 4 / 2) | 65 / 5 / 60 (⚠️ 6 / 4 / 4) | 78 / 5 / 92 (⚠️ 7 / 4 / 5) | 82 / 5 / 136 (⚠️ 8 / 4 / 5) |
| 17.0.1 | 1514 | 27 | 33 / 6 / 7 (⚠️ 5 / 4 / 2) | 64 / 5 / 60 (⚠️ 5 / 4 / 4) | 77 / 5 / 92 (⚠️ 6 / 4 / 5) | 81 / 5 / 136 (⚠️ 7 / 4 / 5) |
| 17.0.3 | 1512 | 25 | 33 / 6 / 7 (⚠️ 5 / 4 / 2) | 64 / 5 / 60 (⚠️ 5 / 4 / 4) | 77 / 5 / 92 (⚠️ 6 / 4 / 5) | 80 / 5 / 136 (⚠️ 6 / 4 / 5) |
| 17.1 | 1474 | 25 | 33 / 6 / 7 (⚠️ 5 / 4 / 2) | 64 / 5 / 60 (⚠️ 5 / 4 / 4) | 77 / 5 / 90 (⚠️ 6 / 4 / 5) | 80 / 5 / 131 (⚠️ 6 / 4 / 5) |
| 17.1.2 | 1475 | 23 | 32 / 6 / 7 (⚠️ 4 / 4 / 2) | 63 / 5 / 60 (⚠️ 4 / 4 / 4) | 79 / 5 / 90 (⚠️ 5 / 4 / 5) | 82 / 5 / 131 (⚠️ 5 / 4 / 5) |
| 17.2 | 1452 | 22 | 32 / 6 / 6 (⚠️ 4 / 4 / 2) | 63 / 5 / 59 (⚠️ 4 / 4 / 4) | 78 / 5 / 88 (⚠️ 4 / 4 / 5) | 81 / 5 / 128 (⚠️ 4 / 4 / 5) |
| 17.3 | 1432 | 21 | 31 / 5 / 6 (⚠️ 3 / 4 / 2) | 61 / 5 / 59 (⚠️ 3 / 4 / 4) | 76 / 5 / 87 (⚠️ 3 / 4 / 5) | 79 / 5 / 127 (⚠️ 3 / 4 / 5) |
| 17.4 | 1394 | 20 | 32 / 5 / 6 (⚠️ 3 / 4 / 2) | 60 / 5 / 60 (⚠️ 3 / 4 / 5) | 75 / 5 / 88 (⚠️ 3 / 4 / 6) | 78 / 5 / 126 (⚠️ 3 / 4 / 6) |
| 17.4.1 | 1393 | 20 | 32 / 5 / 6 (⚠️ 3 / 4 / 2) | 60 / 5 / 60 (⚠️ 3 / 4 / 5) | 75 / 5 / 88 (⚠️ 3 / 4 / 6) | 78 / 5 / 126 (⚠️ 3 / 4 / 6) |
| 17.5 | 1344 | 19 | 30 / 5 / 6 (⚠️ 3 / 4 / 2) | 56 / 5 / 60 (⚠️ 3 / 4 / 5) | 70 / 5 / 85 (⚠️ 3 / 4 / 5) | 73 / 5 / 122 (⚠️ 3 / 4 / 5) |
| 17.6 | 1304 | 19 | 30 / 5 / 6 (⚠️ 3 / 4 / 2) | 52 / 5 / 60 (⚠️ 3 / 4 / 5) | 65 / 5 / 85 (⚠️ 3 / 4 / 5) | 68 / 5 / 119 (⚠️ 3 / 4 / 5) |
| 17.7 | 1296 | 19 | 31 / 5 / 6 (⚠️ 3 / 4 / 2) | 53 / 5 / 59 (⚠️ 3 / 4 / 5) | 72 / 5 / 85 (⚠️ 3 / 4 / 5) | 75 / 5 / 118 (⚠️ 3 / 4 / 5) |
| 17.7.1 | 1273 | 19 | 31 / 5 / 6 (⚠️ 3 / 4 / 2) | 52 / 5 / 57 (⚠️ 3 / 4 / 5) | 71 / 5 / 83 (⚠️ 3 / 4 / 5) | 74 / 5 / 113 (⚠️ 3 / 4 / 5) |
| 17.7.2 | 1271 | 17 | 30 / 5 / 6 (⚠️ 2 / 4 / 2) | 51 / 5 / 57 (⚠️ 2 / 4 / 5) | 70 / 5 / 83 (⚠️ 2 / 4 / 5) | 73 / 5 / 113 (⚠️ 2 / 4 / 5) |
| 17.7.3 | 1254 | 17 | 29 / 5 / 6 (⚠️ 2 / 4 / 2) | 50 / 5 / 57 (⚠️ 2 / 4 / 5) | 68 / 5 / 83 (⚠️ 2 / 4 / 5) | 71 / 5 / 112 (⚠️ 2 / 4 / 5) |
| 17.7.4 | 1235 | 17 | 27 / 5 / 6 (⚠️ 2 / 4 / 2) | 48 / 5 / 55 (⚠️ 2 / 4 / 5) | 66 / 5 / 81 (⚠️ 2 / 4 / 5) | 69 / 5 / 110 (⚠️ 2 / 4 / 5) |
| 17.7.5 | 1233 | 15 | 27 / 3 / 6 (⚠️ 2 / 2 / 2) | 48 / 3 / 55 (⚠️ 2 / 2 / 5) | 66 / 3 / 81 (⚠️ 2 / 2 / 5) | 69 / 3 / 110 (⚠️ 2 / 2 / 5) |
| 17.7.6 | 1183 | 13 | 26 / 3 / 6 (⚠️ 2 / 2 / 2) | 47 / 3 / 54 (⚠️ 2 / 2 / 4) | 62 / 3 / 79 (⚠️ 2 / 2 / 4) | 65 / 3 / 106 (⚠️ 2 / 2 / 4) |
| 17.7.7 | 1153 | 13 | 24 / 3 / 6 (⚠️ 2 / 2 / 2) | 43 / 3 / 54 (⚠️ 2 / 2 / 4) | 58 / 3 / 79 (⚠️ 2 / 2 / 4) | 61 / 3 / 106 (⚠️ 2 / 2 / 4) |
| 17.7.9 | 1134 | 12 | 21 / 3 / 6 (⚠️ 2 / 2 / 2) | 39 / 3 / 53 (⚠️ 2 / 2 / 3) | 54 / 3 / 78 (⚠️ 2 / 2 / 3) | 57 / 3 / 105 (⚠️ 2 / 2 / 3) |
| 17.7.10 | 1133 | 11 | 21 / 3 / 5 (⚠️ 2 / 2 / 1) | 39 / 3 / 52 (⚠️ 2 / 2 / 2) | 54 / 3 / 77 (⚠️ 2 / 2 / 2) | 57 / 3 / 104 (⚠️ 2 / 2 / 2) |
| 17.7.11 | 1132 | 11 | 21 / 3 / 5 (⚠️ 2 / 2 / 1) | 39 / 3 / 52 (⚠️ 2 / 2 / 2) | 54 / 3 / 77 (⚠️ 2 / 2 / 2) | 57 / 3 / 104 (⚠️ 2 / 2 / 2) |
| 17.7.12 | 1131 | 11 | 21 / 2 / 5 (⚠️ 2 / 2 / 1) | 39 / 2 / 52 (⚠️ 2 / 2 / 2) | 54 / 2 / 77 (⚠️ 2 / 2 / 2) | 57 / 2 / 104 (⚠️ 2 / 2 / 2) |
| 18.0 | 1251 | 19 | 31 / 5 / 6 (⚠️ 3 / 4 / 2) | 53 / 5 / 58 (⚠️ 3 / 4 / 5) | 72 / 5 / 84 (⚠️ 3 / 4 / 5) | 75 / 5 / 113 (⚠️ 3 / 4 / 5) |
| 18.0.1 | 1250 | 19 | 31 / 5 / 6 (⚠️ 3 / 4 / 2) | 53 / 5 / 58 (⚠️ 3 / 4 / 5) | 72 / 5 / 85 (⚠️ 3 / 4 / 5) | 76 / 5 / 113 (⚠️ 3 / 4 / 5) |
| 18.1 | 1206 | 19 | 31 / 5 / 6 (⚠️ 3 / 4 / 2) | 52 / 5 / 56 (⚠️ 3 / 4 / 5) | 71 / 5 / 83 (⚠️ 3 / 4 / 5) | 75 / 5 / 105 (⚠️ 3 / 4 / 5) |
| 18.1.1 | 1218 | 17 | 33 / 5 / 6 (⚠️ 2 / 4 / 2) | 54 / 5 / 56 (⚠️ 2 / 4 / 5) | 84 / 5 / 83 (⚠️ 2 / 4 / 5) | 88 / 5 / 105 (⚠️ 2 / 4 / 5) |
| 18.2 | 1177 | 17 | 31 / 5 / 6 (⚠️ 2 / 4 / 2) | 52 / 5 / 55 (⚠️ 2 / 4 / 5) | 80 / 5 / 81 (⚠️ 2 / 4 / 5) | 84 / 5 / 102 (⚠️ 2 / 4 / 5) |
| 18.3 | 1139 | 16 | 29 / 5 / 6 (⚠️ 2 / 4 / 2) | 50 / 5 / 53 (⚠️ 2 / 4 / 5) | 75 / 5 / 79 (⚠️ 2 / 4 / 5) | 79 / 5 / 100 (⚠️ 2 / 4 / 5) |
| 18.3.1 | 1137 | 14 | 29 / 3 / 6 (⚠️ 2 / 2 / 2) | 50 / 3 / 53 (⚠️ 2 / 2 / 5) | 75 / 3 / 79 (⚠️ 2 / 2 / 5) | 79 / 3 / 100 (⚠️ 2 / 2 / 5) |
| 18.3.2 | 1136 | 13 | 29 / 3 / 6 (⚠️ 2 / 2 / 2) | 50 / 3 / 52 (⚠️ 2 / 2 / 4) | 75 / 3 / 78 (⚠️ 2 / 2 / 4) | 79 / 3 / 99 (⚠️ 2 / 2 / 4) |
| 18.4 | 1060 | 13 | 30 / 3 / 6 (⚠️ 2 / 2 / 2) | 51 / 3 / 52 (⚠️ 2 / 2 / 4) | 75 / 3 / 78 (⚠️ 2 / 2 / 4) | 79 / 3 / 95 (⚠️ 2 / 2 / 4) |
| 18.4.1 | 1065 | 12 | 33 / 3 / 6 (⚠️ 2 / 2 / 2) | 54 / 3 / 52 (⚠️ 2 / 2 / 4) | 80 / 3 / 79 (⚠️ 2 / 2 / 5) | 85 / 3 / 96 (⚠️ 2 / 2 / 5) |
| 18.5 | 1028 | 12 | 31 / 3 / 6 (⚠️ 2 / 2 / 2) | 50 / 3 / 52 (⚠️ 2 / 2 / 4) | 75 / 3 / 76 (⚠️ 2 / 2 / 5) | 80 / 3 / 93 (⚠️ 2 / 2 / 5) |
| 18.6 | 1006 | 10 | 31 / 3 / 6 (⚠️ 2 / 2 / 2) | 52 / 3 / 48 (⚠️ 2 / 2 / 3) | 76 / 3 / 70 (⚠️ 2 / 2 / 3) | 81 / 3 / 87 (⚠️ 2 / 2 / 3) |
| 18.6.2 | 1005 | 9 | 31 / 3 / 5 (⚠️ 2 / 2 / 1) | 52 / 3 / 47 (⚠️ 2 / 2 / 2) | 76 / 3 / 69 (⚠️ 2 / 2 / 2) | 81 / 3 / 86 (⚠️ 2 / 2 / 2) |
| 18.7 | 991 | 9 | 30 / 3 / 5 (⚠️ 2 / 2 / 1) | 51 / 3 / 47 (⚠️ 2 / 2 / 2) | 75 / 3 / 69 (⚠️ 2 / 2 / 2) | 79 / 3 / 86 (⚠️ 2 / 2 / 2) |
| 18.7.1 | 990 | 9 | 30 / 3 / 5 (⚠️ 2 / 2 / 1) | 51 / 3 / 47 (⚠️ 2 / 2 / 2) | 75 / 3 / 69 (⚠️ 2 / 2 / 2) | 79 / 3 / 85 (⚠️ 2 / 2 / 2) |
| 26.0 | 945 | 9 | 29 / 3 / 5 (⚠️ 2 / 2 / 1) | 49 / 3 / 45 (⚠️ 2 / 2 / 2) | 73 / 3 / 67 (⚠️ 2 / 2 / 2) | 77 / 3 / 84 (⚠️ 2 / 2 / 2) |
| 26.0.1 | 944 | 9 | 29 / 3 / 5 (⚠️ 2 / 2 / 1) | 49 / 3 / 45 (⚠️ 2 / 2 / 2) | 73 / 3 / 67 (⚠️ 2 / 2 / 2) | 77 / 3 / 83 (⚠️ 2 / 2 / 2) |

Releases with the same counts as the one before are left out. `python3 db/tools/make_coverage.py --version 17.0` prints every CVE of a version; on a device, use `hisnctl audit --all`.

## CVEs exploited in the wild, by version

fixed: fixed by Apple. **1** to **4**: blocked from this level. **P**: patched at every level. 1+ to 4+: mitigated from this level. no: not covered, needs an iOS update. ?: not stated by Apple. n/a: the vulnerable code is not in this version.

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
| [CVE-2023-32373](https://nvd.nist.gov/vuln/detail/CVE-2023-32373) | WebKit | **P** | fixed | fixed | fixed | fixed | fixed | fixed | fixed |
| [CVE-2023-32409](https://nvd.nist.gov/vuln/detail/CVE-2023-32409) | WebKit | no | fixed | fixed | fixed | fixed | fixed | fixed | fixed |
| [CVE-2023-32434](https://nvd.nist.gov/vuln/detail/CVE-2023-32434) | Kernel | no | fixed | no | fixed | fixed | fixed | fixed | fixed |
| [CVE-2023-32435](https://nvd.nist.gov/vuln/detail/CVE-2023-32435) | WebKit | **3** | fixed | fixed | fixed | fixed | fixed | fixed | fixed |
| [CVE-2023-32439](https://nvd.nist.gov/vuln/detail/CVE-2023-32439) | WebKit | **1** | fixed | **1** | fixed | fixed | fixed | fixed | fixed |
| [CVE-2023-37450](https://nvd.nist.gov/vuln/detail/CVE-2023-37450) | WebKit | **1** | fixed | **1** | fixed | fixed | fixed | fixed | fixed |
| [CVE-2023-38606](https://nvd.nist.gov/vuln/detail/CVE-2023-38606) | Kernel | no | fixed | no | fixed | fixed | fixed | fixed | fixed |
| [CVE-2023-41061](https://nvd.nist.gov/vuln/detail/CVE-2023-41061) | Wallet (BLASTPASS) | 1+ | 1+ | 1+ | fixed | fixed | fixed | fixed | fixed |
| [CVE-2023-41064](https://nvd.nist.gov/vuln/detail/CVE-2023-41064) | ImageIO (BLASTPASS) | 1+ | fixed | 1+ | fixed | fixed | fixed | fixed | fixed |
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
| [CVE-2025-24200](https://nvd.nist.gov/vuln/detail/CVE-2025-24200) | Accessibility | **P** | fixed | **P** | **P** | **P** | **P** | fixed | fixed |
| [CVE-2025-24201](https://nvd.nist.gov/vuln/detail/CVE-2025-24201) | WebKit | 2+ | fixed | 2+ | 2+ | 2+ | 2+ | fixed | fixed |
| [CVE-2025-31200](https://nvd.nist.gov/vuln/detail/CVE-2025-31200) | CoreAudio | n/a | n/a | n/a | no | no | no | fixed | fixed |
| [CVE-2025-31201](https://nvd.nist.gov/vuln/detail/CVE-2025-31201) | RPAC | no | no | no | no | no | no | fixed | fixed |
| [CVE-2025-31277](https://nvd.nist.gov/vuln/detail/CVE-2025-31277) | WebKit | n/a | n/a | n/a | n/a | n/a | n/a | fixed | fixed |
| [CVE-2025-43200](https://nvd.nist.gov/vuln/detail/CVE-2025-43200) | Messages | **P** | fixed | **P** | **P** | **P** | **P** | fixed | fixed |
| [CVE-2025-43300](https://nvd.nist.gov/vuln/detail/CVE-2025-43300) | ImageIO | 1+ | fixed | 1+ | 1+ | 1+ | 1+ | fixed | fixed |
| [CVE-2025-43510](https://nvd.nist.gov/vuln/detail/CVE-2025-43510) | Kernel | no | no | no | no | no | no | no | no |
| [CVE-2025-43520](https://nvd.nist.gov/vuln/detail/CVE-2025-43520) | Kernel | no | no | no | no | no | no | no | no |
| [CVE-2025-43529](https://nvd.nist.gov/vuln/detail/CVE-2025-43529) | WebKit | **1** | **1** | **1** | **1** | **1** | **1** | **1** | **1** |
| [CVE-2026-20700](https://nvd.nist.gov/vuln/detail/CVE-2026-20700) | dyld | no | no | no | no | no | no | no | no |
| [CVE-2026-86950](https://nvd.nist.gov/vuln/detail/CVE-2026-86950) | CoreGraphics | **P** | **P** | **P** | **P** | **P** | **P** | **P** | **P** |
| [CVE-2026-111497](https://nvd.nist.gov/vuln/detail/CVE-2026-111497) | brotli | **P** | **P** | **P** | **P** | **P** | **P** | **P** | **P** |
| [CVE-2026-125350](https://nvd.nist.gov/vuln/detail/CVE-2026-125350) | libxslt | **1** | **1** | **1** | **1** | **1** | **1** | **1** | **1** |
| [CVE-2026-145459](https://nvd.nist.gov/vuln/detail/CVE-2026-145459) | MobileBackup | 1+ | 1+ | 1+ | 1+ | 1+ | 1+ | 1+ | 1+ |

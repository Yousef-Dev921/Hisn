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

iOS internals differ by version and processor type. Two complete reports without a problem, from two different people, confirm a version for one processor type, and one report of a problem withdraws that. The developer's own test also counts and stays, with any reported problem next to it. A confirmation belongs to the Hisn version named with it and stays, so named, after a new version. [How to send a report](../README.md#compatibility-reports).

| iOS | A8 to A11 (arm64) | A12 and later (arm64e) |
|---|---|---|
| 15.0–15.3 | [wanted](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) | [wanted](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) |
| 15.4–15.8 | [wanted](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) | [wanted](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) |
| 16.0–16.3 | [wanted](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) | [wanted](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) |
| 16.4–16.7 | [wanted](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) | **16.5 confirmed** with Hisn 1.0.0 (iPhone14,7, levels 1, 2, 3, 4, tested by the developer); **16.5 confirmed** with Hisn 1.0.1 (iPhone14,7, level 4, tested by the developer); **16.5 confirmed** with Hisn 1.0.2 (iPhone14,7, level 4, tested by the developer); **16.5 confirmed** with Hisn 1.0.3 (iPhone14,7, level 4, tested by the developer) |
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
| Patch: TLS certificates <!--NET_TLS_LEAF--> | 1 | yes | yes | yes | yes | yes | yes | check, iOS from 17.7.12, check from 18.0 | check |
| Patch: Brotli decompression <!--NET_BROTLI--> | 1 | yes | yes | yes | yes | yes | yes | yes | yes |
| Patch: font rendering <!--TEXT_GLYPHS--> | 1 | yes | yes | yes | yes | yes | yes | yes | yes |
| Patch: WebKit animations <!--WEB_ANIMATION--> | 1 | yes | yes, iOS from 15.7.6 | yes | yes, iOS from 16.5 | iOS | iOS | iOS | iOS |
| Patch: WebKit history <!--WEB_HISTORY--> | 1 | yes, iOS from 15.3.1 | iOS | iOS | iOS | iOS | iOS | iOS | iOS |
| Patch: WebGL color space <!--WEB_COLOR--> | 1 | iOS | iOS | iOS | yes, iOS from 16.7.5 | yes | yes, iOS from 17.3 | iOS | iOS |
| Patch: backup databases <!--BACKUP_FILES--> | 1 | check | check | check | yes | check | check | check | check |
| Patch: iMessage resend <!--MSG_RESEND--> | 1 | check | check, iOS from 15.8.4 | check | yes, iOS from 16.7.11 | check | check | check, iOS from 17.7.5, check from 18.0, iOS from 18.3.1 | iOS |
| Patch: USB Restricted Mode <!--LOCK_USB--> | 1 | check | check, iOS from 15.8.4 | check | yes, iOS from 16.7.11 | check | check | check, iOS from 17.7.5, check from 18.0, iOS from 18.3.1 | iOS |
| Optimizing JIT compilers off <!--WEB_JIT_OPT_OFF--> | 1 | yes | yes | yes | yes | yes | yes | yes | yes |
| XSLT off <!--WEB_XSLT_OFF--> | 1 | yes | yes | yes | yes | yes | yes | yes | yes |
| WebP and DNG structure checks <!--IMG_VERIFY_WEBP IMG_VERIFY_DNG--> | 1 | yes | yes | yes | yes | yes | yes | yes | yes |
| No automatic previews of passes in iMessage <!--MSG_RARE_PREVIEW_OFF--> | 1 | check | check | check | yes | check | check | check | check |
| Common image formats only <!--IMG_TYPE_ALLOWLIST--> | 1 | yes | yes | yes | yes | yes | web | web | web |
| No PDF images in web pages <!--WEB_PDF_OFF--> | 1 | – | – | yes | yes | yes | yes | yes | yes |
| IOKit blocked for web pages <!--WEB_SANDBOX_IOKIT--> | 1 | – | – | yes | yes | iOS | iOS | iOS | iOS |
| WebGL, WebGPU, Web Audio and rarely used web features off <!--WEB_WEBGL_OFF WEB_WEBAUDIO_OFF WEB_EXTRAS_OFF--> | 2 | pages | yes | yes | yes | yes | yes | yes | yes |
| Restoring from a computer blocked <!--BACKUP_RESTORE_OFF--> | 2 | check | check | check | yes | check | check | check | check |
| USDZ and Reality previews blocked <!--MODEL_PREVIEW_OFF--> | 2 | check | check | check | yes | check | check | check | check |
| AirDrop asks before every file <!--AIRDROP_ASK--> | 2 | check | check | check | yes | check | check | check | check |
| JIT and WebAssembly off <!--WEB_JIT_OFF WEB_WASM_OFF--> | 3 | yes | yes | yes | yes | yes | yes | yes | yes |
| WebRTC off <!--WEB_WEBRTC_OFF--> | 4 | yes | yes | yes | yes | yes | yes | yes | yes |
| MathML off <!--web.mathml--> | 4 | – | yes | yes | yes | yes | yes | yes | yes |
| Apple's Lockdown Mode for web pages <!--WEB_LDM_NATIVE--> | 4 | – | – | yes | yes | yes | yes | yes | yes |
| No Siri, Today View or Search on the Lock Screen <!--LOCK_SCREEN_OFF--> | 4 | yes | yes | yes | yes | yes | yes | yes | yes |

- yes: all functions and switches that the protection needs exist in this version.
- iOS: this version does not have the vulnerable code, has Apple's fix or does the same by itself, so Hisn does nothing.
- "yes, iOS from 16.5": yes before iOS 16.5, and iOS from that version on.
- web: WebKit has its own format list for web pages; other apps are not limited.
- pages: off in pages; workers have no Web Audio or WebGL in these versions anyway.
- WebGPU can be turned off from iOS 17.0 on. Link pings cannot be turned off on iOS 26.
- check: expected to work, but one internal detail was only confirmed elsewhere: private method names on iOS 16.5, or the layout of the certificate list (needed after 18.1) on macOS 27. If a class or function is missing, Hisn changes nothing there and `hisnctl verify` reports it. `verify` does not detect a different layout of the certificate list or a backup file without a readable path.
- –: not available in this version and not counted.

## CVE counts by version

CVEs that the version lacks Apple's fix for. ⚠️ counts those exploited in the wild.

| iOS | Not fixed | ⚠️ | Level 1: blocked / patched / mitigated | Level 2 | Level 3 | Level 4 |
|---|---|---|---|---|---|---|
| 15.0 | 2128 | 62 | 48 / 3 / 12 (⚠️ 9 / 2 / 8) | 69 / 3 / 18 (⚠️ 9 / 2 / 9) | 84 / 3 / 19 (⚠️ 11 / 2 / 10) | 86 / 3 / 35 (⚠️ 12 / 2 / 10) |
| 15.0.2 | 2126 | 61 | 49 / 3 / 12 (⚠️ 9 / 2 / 8) | 70 / 3 / 18 (⚠️ 9 / 2 / 9) | 85 / 3 / 19 (⚠️ 11 / 2 / 10) | 87 / 3 / 35 (⚠️ 12 / 2 / 10) |
| 15.1 | 2101 | 60 | 49 / 3 / 12 (⚠️ 9 / 2 / 8) | 70 / 3 / 18 (⚠️ 9 / 2 / 9) | 85 / 3 / 19 (⚠️ 11 / 2 / 10) | 87 / 3 / 35 (⚠️ 12 / 2 / 10) |
| 15.2 | 2051 | 58 | 49 / 3 / 12 (⚠️ 9 / 2 / 8) | 70 / 3 / 18 (⚠️ 9 / 2 / 9) | 85 / 3 / 19 (⚠️ 11 / 2 / 10) | 87 / 3 / 35 (⚠️ 12 / 2 / 10) |
| 15.2.1 | 2050 | 58 | 49 / 3 / 12 (⚠️ 9 / 2 / 8) | 70 / 3 / 18 (⚠️ 9 / 2 / 9) | 85 / 3 / 19 (⚠️ 11 / 2 / 10) | 87 / 3 / 35 (⚠️ 12 / 2 / 10) |
| 15.3 | 2040 | 57 | 49 / 3 / 12 (⚠️ 9 / 2 / 8) | 70 / 3 / 18 (⚠️ 9 / 2 / 9) | 85 / 3 / 19 (⚠️ 11 / 2 / 10) | 87 / 3 / 35 (⚠️ 12 / 2 / 10) |
| 15.3.1 | 2039 | 56 | 49 / 2 / 12 (⚠️ 9 / 1 / 8) | 70 / 2 / 18 (⚠️ 9 / 1 / 9) | 85 / 2 / 19 (⚠️ 11 / 1 / 10) | 87 / 2 / 35 (⚠️ 12 / 1 / 10) |
| 15.4 | 1998 | 56 | 49 / 2 / 12 (⚠️ 9 / 1 / 8) | 71 / 2 / 18 (⚠️ 9 / 1 / 9) | 86 / 2 / 19 (⚠️ 11 / 1 / 10) | 88 / 2 / 34 (⚠️ 12 / 1 / 10) |
| 15.4.1 | 1997 | 55 | 49 / 2 / 12 (⚠️ 9 / 1 / 8) | 71 / 2 / 18 (⚠️ 9 / 1 / 9) | 86 / 2 / 19 (⚠️ 11 / 1 / 10) | 88 / 2 / 34 (⚠️ 12 / 1 / 10) |
| 15.5 | 1957 | 54 | 46 / 2 / 12 (⚠️ 9 / 1 / 8) | 67 / 2 / 18 (⚠️ 9 / 1 / 9) | 82 / 2 / 19 (⚠️ 11 / 1 / 10) | 84 / 2 / 33 (⚠️ 12 / 1 / 10) |
| 15.6 | 1913 | 51 | 45 / 2 / 12 (⚠️ 9 / 1 / 8) | 66 / 2 / 18 (⚠️ 9 / 1 / 9) | 80 / 2 / 19 (⚠️ 10 / 1 / 10) | 81 / 2 / 33 (⚠️ 10 / 1 / 10) |
| 15.6.1 | 1911 | 49 | 45 / 2 / 12 (⚠️ 9 / 1 / 8) | 66 / 2 / 18 (⚠️ 9 / 1 / 9) | 80 / 2 / 19 (⚠️ 10 / 1 / 10) | 81 / 2 / 33 (⚠️ 10 / 1 / 10) |
| 15.7 | 1892 | 48 | 45 / 2 / 12 (⚠️ 9 / 1 / 8) | 65 / 2 / 18 (⚠️ 9 / 1 / 9) | 78 / 2 / 19 (⚠️ 10 / 1 / 10) | 79 / 2 / 33 (⚠️ 10 / 1 / 10) |
| 15.7.1 | 1874 | 47 | 44 / 2 / 12 (⚠️ 9 / 1 / 8) | 64 / 2 / 18 (⚠️ 9 / 1 / 9) | 77 / 2 / 19 (⚠️ 10 / 1 / 10) | 78 / 2 / 33 (⚠️ 10 / 1 / 10) |
| 15.7.2 | 1853 | 46 | 42 / 2 / 12 (⚠️ 8 / 1 / 8) | 62 / 2 / 18 (⚠️ 8 / 1 / 9) | 75 / 2 / 19 (⚠️ 9 / 1 / 10) | 76 / 2 / 33 (⚠️ 9 / 1 / 10) |
| 15.7.3 | 1848 | 46 | 42 / 2 / 12 (⚠️ 8 / 1 / 8) | 62 / 2 / 18 (⚠️ 8 / 1 / 9) | 75 / 2 / 19 (⚠️ 9 / 1 / 10) | 76 / 2 / 33 (⚠️ 9 / 1 / 10) |
| 15.7.4 | 1823 | 45 | 40 / 2 / 12 (⚠️ 7 / 1 / 8) | 60 / 2 / 18 (⚠️ 7 / 1 / 9) | 73 / 2 / 19 (⚠️ 8 / 1 / 10) | 74 / 2 / 33 (⚠️ 8 / 1 / 10) |
| 15.7.5 | 1821 | 43 | 40 / 2 / 12 (⚠️ 7 / 1 / 8) | 60 / 2 / 18 (⚠️ 7 / 1 / 9) | 73 / 2 / 19 (⚠️ 8 / 1 / 10) | 74 / 2 / 33 (⚠️ 8 / 1 / 10) |
| 15.7.6 | 1803 | 41 | 40 / 1 / 12 (⚠️ 7 / 0 / 8) | 60 / 1 / 18 (⚠️ 7 / 0 / 9) | 73 / 1 / 19 (⚠️ 8 / 0 / 10) | 74 / 1 / 33 (⚠️ 8 / 0 / 10) |
| 15.7.7 | 1800 | 38 | 39 / 1 / 12 (⚠️ 6 / 0 / 8) | 59 / 1 / 18 (⚠️ 6 / 0 / 9) | 71 / 1 / 19 (⚠️ 6 / 0 / 10) | 72 / 1 / 33 (⚠️ 6 / 0 / 10) |
| 15.7.8 | 1772 | 34 | 37 / 1 / 12 (⚠️ 5 / 0 / 8) | 57 / 1 / 18 (⚠️ 5 / 0 / 9) | 69 / 1 / 19 (⚠️ 5 / 0 / 10) | 70 / 1 / 33 (⚠️ 5 / 0 / 10) |
| 15.7.9 | 1771 | 33 | 37 / 1 / 11 (⚠️ 5 / 0 / 7) | 57 / 1 / 17 (⚠️ 5 / 0 / 8) | 69 / 1 / 18 (⚠️ 5 / 0 / 9) | 70 / 1 / 32 (⚠️ 5 / 0 / 9) |
| 15.8.1 | 1770 | 31 | 36 / 1 / 11 (⚠️ 4 / 0 / 7) | 56 / 1 / 17 (⚠️ 4 / 0 / 8) | 68 / 1 / 18 (⚠️ 4 / 0 / 9) | 69 / 1 / 32 (⚠️ 4 / 0 / 9) |
| 15.8.4 | 1767 | 28 | 36 / 1 / 9 (⚠️ 4 / 0 / 5) | 56 / 1 / 15 (⚠️ 4 / 0 / 6) | 68 / 1 / 16 (⚠️ 4 / 0 / 7) | 69 / 1 / 30 (⚠️ 4 / 0 / 7) |
| 15.8.5 | 1766 | 27 | 36 / 1 / 8 (⚠️ 4 / 0 / 4) | 56 / 1 / 14 (⚠️ 4 / 0 / 5) | 68 / 1 / 15 (⚠️ 4 / 0 / 6) | 69 / 1 / 29 (⚠️ 4 / 0 / 6) |
| 15.8.7 | 1762 | 23 | 35 / 1 / 8 (⚠️ 3 / 0 / 4) | 55 / 1 / 14 (⚠️ 3 / 0 / 5) | 67 / 1 / 15 (⚠️ 3 / 0 / 6) | 68 / 1 / 29 (⚠️ 3 / 0 / 6) |
| 15.8.8 | 1761 | 23 | 35 / 1 / 8 (⚠️ 3 / 0 / 4) | 55 / 1 / 14 (⚠️ 3 / 0 / 5) | 67 / 1 / 15 (⚠️ 3 / 0 / 6) | 68 / 1 / 29 (⚠️ 3 / 0 / 6) |
| 16.0 | 1853 | 48 | 45 / 2 / 14 (⚠️ 9 / 1 / 8) | 65 / 2 / 20 (⚠️ 9 / 1 / 9) | 78 / 2 / 21 (⚠️ 10 / 1 / 10) | 82 / 2 / 34 (⚠️ 11 / 1 / 11) |
| 16.0.3 | 1852 | 48 | 45 / 2 / 14 (⚠️ 9 / 1 / 8) | 65 / 2 / 20 (⚠️ 9 / 1 / 9) | 78 / 2 / 21 (⚠️ 10 / 1 / 10) | 82 / 2 / 34 (⚠️ 11 / 1 / 11) |
| 16.1 | 1810 | 47 | 44 / 2 / 14 (⚠️ 9 / 1 / 8) | 64 / 2 / 20 (⚠️ 9 / 1 / 9) | 77 / 2 / 21 (⚠️ 10 / 1 / 10) | 81 / 2 / 34 (⚠️ 11 / 1 / 11) |
| 16.1.1 | 1808 | 47 | 44 / 2 / 14 (⚠️ 9 / 1 / 8) | 64 / 2 / 20 (⚠️ 9 / 1 / 9) | 77 / 2 / 21 (⚠️ 10 / 1 / 10) | 81 / 2 / 34 (⚠️ 11 / 1 / 11) |
| 16.1.2 | 1807 | 46 | 43 / 2 / 14 (⚠️ 8 / 1 / 8) | 63 / 2 / 20 (⚠️ 8 / 1 / 9) | 76 / 2 / 21 (⚠️ 9 / 1 / 10) | 80 / 2 / 34 (⚠️ 10 / 1 / 11) |
| 16.2 | 1760 | 45 | 43 / 2 / 14 (⚠️ 8 / 1 / 8) | 63 / 2 / 20 (⚠️ 8 / 1 / 9) | 76 / 2 / 21 (⚠️ 9 / 1 / 10) | 80 / 2 / 34 (⚠️ 10 / 1 / 11) |
| 16.3 | 1739 | 44 | 42 / 2 / 14 (⚠️ 8 / 1 / 8) | 62 / 2 / 20 (⚠️ 8 / 1 / 9) | 75 / 2 / 21 (⚠️ 9 / 1 / 10) | 79 / 2 / 34 (⚠️ 10 / 1 / 11) |
| 16.3.1 | 1736 | 43 | 41 / 2 / 14 (⚠️ 7 / 1 / 8) | 61 / 2 / 20 (⚠️ 7 / 1 / 9) | 74 / 2 / 21 (⚠️ 8 / 1 / 10) | 78 / 2 / 34 (⚠️ 9 / 1 / 11) |
| 16.4 | 1689 | 43 | 42 / 2 / 14 (⚠️ 8 / 1 / 8) | 64 / 2 / 20 (⚠️ 8 / 1 / 9) | 76 / 2 / 21 (⚠️ 8 / 1 / 10) | 80 / 2 / 34 (⚠️ 9 / 1 / 11) |
| 16.4.1 | 1687 | 41 | 42 / 2 / 14 (⚠️ 8 / 1 / 8) | 64 / 2 / 20 (⚠️ 8 / 1 / 9) | 76 / 2 / 21 (⚠️ 8 / 1 / 10) | 80 / 2 / 34 (⚠️ 9 / 1 / 11) |
| 16.5 | 1642 | 38 | 42 / 1 / 14 (⚠️ 8 / 0 / 8) | 64 / 1 / 20 (⚠️ 8 / 0 / 9) | 76 / 1 / 21 (⚠️ 8 / 0 / 10) | 80 / 1 / 34 (⚠️ 9 / 0 / 11) |
| 16.5.1 | 1642 | 36 | 41 / 1 / 14 (⚠️ 7 / 0 / 8) | 63 / 1 / 20 (⚠️ 7 / 0 / 9) | 75 / 1 / 21 (⚠️ 7 / 0 / 10) | 79 / 1 / 34 (⚠️ 8 / 0 / 11) |
| 16.6 | 1597 | 33 | 38 / 1 / 14 (⚠️ 6 / 0 / 8) | 59 / 1 / 20 (⚠️ 6 / 0 / 9) | 71 / 1 / 21 (⚠️ 6 / 0 / 10) | 75 / 1 / 34 (⚠️ 7 / 0 / 11) |
| 16.6.1 | 1595 | 31 | 38 / 1 / 12 (⚠️ 6 / 0 / 6) | 59 / 1 / 18 (⚠️ 6 / 0 / 7) | 71 / 1 / 19 (⚠️ 6 / 0 / 8) | 75 / 1 / 32 (⚠️ 7 / 0 / 9) |
| 16.7 | 1574 | 28 | 36 / 1 / 12 (⚠️ 5 / 0 / 6) | 57 / 1 / 18 (⚠️ 5 / 0 / 7) | 69 / 1 / 19 (⚠️ 5 / 0 / 8) | 73 / 1 / 32 (⚠️ 6 / 0 / 9) |
| 16.7.1 | 1572 | 26 | 36 / 1 / 12 (⚠️ 5 / 0 / 6) | 57 / 1 / 18 (⚠️ 5 / 0 / 7) | 69 / 1 / 19 (⚠️ 5 / 0 / 8) | 72 / 1 / 32 (⚠️ 5 / 0 / 9) |
| 16.7.2 | 1549 | 26 | 36 / 1 / 12 (⚠️ 5 / 0 / 6) | 57 / 1 / 18 (⚠️ 5 / 0 / 7) | 69 / 1 / 19 (⚠️ 5 / 0 / 8) | 72 / 1 / 30 (⚠️ 5 / 0 / 9) |
| 16.7.3 | 1544 | 24 | 35 / 1 / 12 (⚠️ 4 / 0 / 6) | 62 / 1 / 18 (⚠️ 4 / 0 / 7) | 75 / 1 / 19 (⚠️ 4 / 0 / 8) | 78 / 1 / 30 (⚠️ 4 / 0 / 9) |
| 16.7.5 | 1535 | 23 | 33 / 1 / 12 (⚠️ 3 / 0 / 6) | 60 / 1 / 18 (⚠️ 3 / 0 / 7) | 73 / 1 / 19 (⚠️ 3 / 0 / 8) | 76 / 1 / 30 (⚠️ 3 / 0 / 9) |
| 16.7.6 | 1516 | 22 | 33 / 1 / 12 (⚠️ 3 / 0 / 6) | 60 / 1 / 18 (⚠️ 3 / 0 / 7) | 73 / 1 / 19 (⚠️ 3 / 0 / 8) | 76 / 1 / 29 (⚠️ 3 / 0 / 9) |
| 16.7.7 | 1515 | 22 | 33 / 1 / 12 (⚠️ 3 / 0 / 6) | 60 / 1 / 18 (⚠️ 3 / 0 / 7) | 73 / 1 / 19 (⚠️ 3 / 0 / 8) | 76 / 1 / 29 (⚠️ 3 / 0 / 9) |
| 16.7.8 | 1491 | 20 | 32 / 1 / 12 (⚠️ 3 / 0 / 6) | 59 / 1 / 18 (⚠️ 3 / 0 / 7) | 72 / 1 / 18 (⚠️ 3 / 0 / 7) | 75 / 1 / 28 (⚠️ 3 / 0 / 8) |
| 16.7.9 | 1464 | 20 | 32 / 1 / 12 (⚠️ 3 / 0 / 6) | 56 / 1 / 18 (⚠️ 3 / 0 / 7) | 69 / 1 / 18 (⚠️ 3 / 0 / 7) | 72 / 1 / 27 (⚠️ 3 / 0 / 8) |
| 16.7.11 | 1461 | 17 | 32 / 1 / 10 (⚠️ 3 / 0 / 4) | 56 / 1 / 16 (⚠️ 3 / 0 / 5) | 69 / 1 / 16 (⚠️ 3 / 0 / 5) | 72 / 1 / 24 (⚠️ 3 / 0 / 5) |
| 16.7.12 | 1460 | 16 | 32 / 1 / 9 (⚠️ 3 / 0 / 3) | 56 / 1 / 15 (⚠️ 3 / 0 / 4) | 69 / 1 / 15 (⚠️ 3 / 0 / 4) | 72 / 1 / 23 (⚠️ 3 / 0 / 4) |
| 16.7.15 | 1459 | 15 | 32 / 1 / 9 (⚠️ 3 / 0 / 3) | 56 / 1 / 15 (⚠️ 3 / 0 / 4) | 69 / 1 / 15 (⚠️ 3 / 0 / 4) | 72 / 1 / 23 (⚠️ 3 / 0 / 4) |
| 16.7.16 | 1458 | 15 | 32 / 1 / 9 (⚠️ 3 / 0 / 3) | 56 / 1 / 15 (⚠️ 3 / 0 / 4) | 69 / 1 / 15 (⚠️ 3 / 0 / 4) | 72 / 1 / 23 (⚠️ 3 / 0 / 4) |
| 17.0 | 1518 | 30 | 34 / 1 / 12 (⚠️ 6 / 0 / 6) | 61 / 1 / 18 (⚠️ 6 / 0 / 7) | 74 / 1 / 19 (⚠️ 6 / 0 / 8) | 78 / 1 / 32 (⚠️ 7 / 0 / 9) |
| 17.0.1 | 1515 | 27 | 33 / 1 / 12 (⚠️ 5 / 0 / 6) | 60 / 1 / 18 (⚠️ 5 / 0 / 7) | 73 / 1 / 19 (⚠️ 5 / 0 / 8) | 77 / 1 / 32 (⚠️ 6 / 0 / 9) |
| 17.0.3 | 1513 | 25 | 33 / 1 / 12 (⚠️ 5 / 0 / 6) | 60 / 1 / 18 (⚠️ 5 / 0 / 7) | 73 / 1 / 19 (⚠️ 5 / 0 / 8) | 76 / 1 / 32 (⚠️ 5 / 0 / 9) |
| 17.1 | 1475 | 25 | 33 / 1 / 12 (⚠️ 5 / 0 / 6) | 60 / 1 / 18 (⚠️ 5 / 0 / 7) | 73 / 1 / 19 (⚠️ 5 / 0 / 8) | 76 / 1 / 29 (⚠️ 5 / 0 / 9) |
| 17.1.2 | 1476 | 23 | 32 / 1 / 12 (⚠️ 4 / 0 / 6) | 59 / 1 / 18 (⚠️ 4 / 0 / 7) | 75 / 1 / 19 (⚠️ 4 / 0 / 8) | 78 / 1 / 29 (⚠️ 4 / 0 / 9) |
| 17.2 | 1452 | 22 | 32 / 1 / 11 (⚠️ 4 / 0 / 6) | 59 / 1 / 17 (⚠️ 4 / 0 / 7) | 75 / 1 / 18 (⚠️ 4 / 0 / 8) | 78 / 1 / 27 (⚠️ 4 / 0 / 9) |
| 17.3 | 1432 | 21 | 30 / 1 / 11 (⚠️ 3 / 0 / 6) | 57 / 1 / 17 (⚠️ 3 / 0 / 7) | 73 / 1 / 18 (⚠️ 3 / 0 / 8) | 76 / 1 / 27 (⚠️ 3 / 0 / 9) |
| 17.4 | 1394 | 20 | 31 / 1 / 11 (⚠️ 3 / 0 / 6) | 56 / 1 / 18 (⚠️ 3 / 0 / 8) | 72 / 1 / 19 (⚠️ 3 / 0 / 9) | 75 / 1 / 26 (⚠️ 3 / 0 / 10) |
| 17.4.1 | 1393 | 20 | 31 / 1 / 11 (⚠️ 3 / 0 / 6) | 56 / 1 / 18 (⚠️ 3 / 0 / 8) | 72 / 1 / 19 (⚠️ 3 / 0 / 9) | 75 / 1 / 26 (⚠️ 3 / 0 / 10) |
| 17.5 | 1345 | 19 | 29 / 1 / 11 (⚠️ 3 / 0 / 6) | 52 / 1 / 18 (⚠️ 3 / 0 / 8) | 67 / 1 / 18 (⚠️ 3 / 0 / 8) | 70 / 1 / 25 (⚠️ 3 / 0 / 9) |
| 17.6 | 1305 | 19 | 29 / 1 / 11 (⚠️ 3 / 0 / 6) | 48 / 1 / 18 (⚠️ 3 / 0 / 8) | 62 / 1 / 18 (⚠️ 3 / 0 / 8) | 65 / 1 / 23 (⚠️ 3 / 0 / 9) |
| 17.7 | 1298 | 19 | 30 / 1 / 11 (⚠️ 3 / 0 / 6) | 49 / 1 / 18 (⚠️ 3 / 0 / 8) | 70 / 1 / 18 (⚠️ 3 / 0 / 8) | 73 / 1 / 23 (⚠️ 3 / 0 / 9) |
| 17.7.1 | 1275 | 19 | 30 / 1 / 11 (⚠️ 3 / 0 / 6) | 48 / 1 / 16 (⚠️ 3 / 0 / 8) | 69 / 1 / 16 (⚠️ 3 / 0 / 8) | 72 / 1 / 21 (⚠️ 3 / 0 / 9) |
| 17.7.2 | 1273 | 17 | 29 / 1 / 11 (⚠️ 2 / 0 / 6) | 47 / 1 / 16 (⚠️ 2 / 0 / 8) | 68 / 1 / 16 (⚠️ 2 / 0 / 8) | 71 / 1 / 21 (⚠️ 2 / 0 / 9) |
| 17.7.3 | 1256 | 17 | 28 / 1 / 11 (⚠️ 2 / 0 / 6) | 46 / 1 / 16 (⚠️ 2 / 0 / 8) | 66 / 1 / 16 (⚠️ 2 / 0 / 8) | 69 / 1 / 21 (⚠️ 2 / 0 / 9) |
| 17.7.4 | 1237 | 17 | 26 / 1 / 11 (⚠️ 2 / 0 / 6) | 44 / 1 / 15 (⚠️ 2 / 0 / 8) | 64 / 1 / 15 (⚠️ 2 / 0 / 8) | 67 / 1 / 20 (⚠️ 2 / 0 / 9) |
| 17.7.5 | 1235 | 15 | 26 / 1 / 9 (⚠️ 2 / 0 / 4) | 44 / 1 / 13 (⚠️ 2 / 0 / 6) | 64 / 1 / 13 (⚠️ 2 / 0 / 6) | 67 / 1 / 18 (⚠️ 2 / 0 / 7) |
| 17.7.6 | 1185 | 13 | 25 / 1 / 9 (⚠️ 2 / 0 / 4) | 43 / 1 / 13 (⚠️ 2 / 0 / 6) | 60 / 1 / 13 (⚠️ 2 / 0 / 6) | 63 / 1 / 16 (⚠️ 2 / 0 / 6) |
| 17.7.7 | 1155 | 13 | 23 / 1 / 9 (⚠️ 2 / 0 / 4) | 40 / 1 / 13 (⚠️ 2 / 0 / 6) | 57 / 1 / 13 (⚠️ 2 / 0 / 6) | 60 / 1 / 16 (⚠️ 2 / 0 / 6) |
| 17.7.9 | 1136 | 12 | 20 / 1 / 9 (⚠️ 2 / 0 / 4) | 36 / 1 / 12 (⚠️ 2 / 0 / 5) | 53 / 1 / 12 (⚠️ 2 / 0 / 5) | 56 / 1 / 15 (⚠️ 2 / 0 / 5) |
| 17.7.10 | 1135 | 11 | 20 / 1 / 8 (⚠️ 2 / 0 / 3) | 36 / 1 / 11 (⚠️ 2 / 0 / 4) | 53 / 1 / 11 (⚠️ 2 / 0 / 4) | 56 / 1 / 14 (⚠️ 2 / 0 / 4) |
| 17.7.11 | 1134 | 11 | 20 / 1 / 8 (⚠️ 2 / 0 / 3) | 36 / 1 / 11 (⚠️ 2 / 0 / 4) | 53 / 1 / 11 (⚠️ 2 / 0 / 4) | 56 / 1 / 14 (⚠️ 2 / 0 / 4) |
| 17.7.12 | 1133 | 11 | 20 / 0 / 8 (⚠️ 2 / 0 / 3) | 36 / 0 / 11 (⚠️ 2 / 0 / 4) | 53 / 0 / 11 (⚠️ 2 / 0 / 4) | 56 / 0 / 14 (⚠️ 2 / 0 / 4) |
| 18.0 | 1253 | 19 | 30 / 1 / 11 (⚠️ 3 / 0 / 6) | 49 / 1 / 18 (⚠️ 3 / 0 / 8) | 70 / 1 / 18 (⚠️ 3 / 0 / 8) | 73 / 1 / 21 (⚠️ 3 / 0 / 9) |
| 18.0.1 | 1252 | 19 | 30 / 1 / 11 (⚠️ 3 / 0 / 6) | 49 / 1 / 18 (⚠️ 3 / 0 / 8) | 70 / 1 / 18 (⚠️ 3 / 0 / 8) | 74 / 1 / 21 (⚠️ 3 / 0 / 9) |
| 18.1 | 1208 | 19 | 30 / 1 / 11 (⚠️ 3 / 0 / 6) | 48 / 1 / 16 (⚠️ 3 / 0 / 8) | 69 / 1 / 16 (⚠️ 3 / 0 / 8) | 73 / 1 / 19 (⚠️ 3 / 0 / 9) |
| 18.1.1 | 1218 | 17 | 32 / 1 / 11 (⚠️ 2 / 0 / 6) | 50 / 1 / 16 (⚠️ 2 / 0 / 8) | 80 / 1 / 16 (⚠️ 2 / 0 / 8) | 84 / 1 / 19 (⚠️ 2 / 0 / 9) |
| 18.2 | 1177 | 17 | 30 / 1 / 11 (⚠️ 2 / 0 / 6) | 48 / 1 / 15 (⚠️ 2 / 0 / 8) | 76 / 1 / 15 (⚠️ 2 / 0 / 8) | 80 / 1 / 18 (⚠️ 2 / 0 / 9) |
| 18.3 | 1139 | 16 | 28 / 1 / 11 (⚠️ 2 / 0 / 6) | 46 / 1 / 14 (⚠️ 2 / 0 / 8) | 71 / 1 / 14 (⚠️ 2 / 0 / 8) | 75 / 1 / 17 (⚠️ 2 / 0 / 9) |
| 18.3.1 | 1137 | 14 | 28 / 1 / 9 (⚠️ 2 / 0 / 4) | 46 / 1 / 12 (⚠️ 2 / 0 / 6) | 71 / 1 / 12 (⚠️ 2 / 0 / 6) | 75 / 1 / 15 (⚠️ 2 / 0 / 7) |
| 18.3.2 | 1136 | 13 | 28 / 1 / 9 (⚠️ 2 / 0 / 4) | 46 / 1 / 12 (⚠️ 2 / 0 / 6) | 71 / 1 / 12 (⚠️ 2 / 0 / 6) | 75 / 1 / 14 (⚠️ 2 / 0 / 6) |
| 18.4 | 1065 | 14 | 31 / 1 / 9 (⚠️ 2 / 0 / 4) | 49 / 1 / 12 (⚠️ 2 / 0 / 6) | 75 / 1 / 12 (⚠️ 2 / 0 / 6) | 79 / 1 / 12 (⚠️ 2 / 0 / 6) |
| 18.4.1 | 1065 | 12 | 32 / 1 / 9 (⚠️ 2 / 0 / 4) | 50 / 1 / 12 (⚠️ 2 / 0 / 6) | 76 / 1 / 12 (⚠️ 2 / 0 / 6) | 81 / 1 / 12 (⚠️ 2 / 0 / 6) |
| 18.5 | 1028 | 12 | 30 / 1 / 9 (⚠️ 2 / 0 / 4) | 47 / 1 / 12 (⚠️ 2 / 0 / 6) | 72 / 1 / 12 (⚠️ 2 / 0 / 6) | 77 / 1 / 12 (⚠️ 2 / 0 / 6) |
| 18.6 | 1006 | 10 | 31 / 1 / 8 (⚠️ 2 / 0 / 4) | 50 / 1 / 10 (⚠️ 2 / 0 / 5) | 74 / 1 / 10 (⚠️ 2 / 0 / 5) | 79 / 1 / 10 (⚠️ 2 / 0 / 5) |
| 18.6.2 | 1005 | 9 | 31 / 1 / 7 (⚠️ 2 / 0 / 3) | 50 / 1 / 9 (⚠️ 2 / 0 / 4) | 74 / 1 / 9 (⚠️ 2 / 0 / 4) | 79 / 1 / 9 (⚠️ 2 / 0 / 4) |
| 18.7 | 991 | 9 | 30 / 1 / 7 (⚠️ 2 / 0 / 3) | 49 / 1 / 9 (⚠️ 2 / 0 / 4) | 73 / 1 / 9 (⚠️ 2 / 0 / 4) | 77 / 1 / 9 (⚠️ 2 / 0 / 4) |
| 18.7.1 | 990 | 9 | 30 / 1 / 7 (⚠️ 2 / 0 / 3) | 49 / 1 / 9 (⚠️ 2 / 0 / 4) | 73 / 1 / 9 (⚠️ 2 / 0 / 4) | 77 / 1 / 9 (⚠️ 2 / 0 / 4) |
| 26.0 | 945 | 9 | 29 / 1 / 7 (⚠️ 2 / 0 / 3) | 47 / 1 / 9 (⚠️ 2 / 0 / 4) | 71 / 1 / 9 (⚠️ 2 / 0 / 4) | 75 / 1 / 9 (⚠️ 2 / 0 / 4) |
| 26.0.1 | 944 | 9 | 29 / 1 / 7 (⚠️ 2 / 0 / 3) | 47 / 1 / 9 (⚠️ 2 / 0 / 4) | 71 / 1 / 9 (⚠️ 2 / 0 / 4) | 75 / 1 / 9 (⚠️ 2 / 0 / 4) |

Releases with the same counts as the one before are left out. `python3 db/tools/make_coverage.py --version 17.0` prints every CVE of a version; on a device, use `hisnctl audit --all`.

## CVEs exploited in the wild, by version

fixed: fixed by Apple. **1** to **4**: blocked from this level. **P**: patched at every level. 1+ to 4+: mitigated from this level. general: only general hardening, not counted. no: not covered, needs an iOS update. ?: not stated by Apple. n/a: the vulnerable code is not in this version.

| CVE | Component | 15.4.1 | 15.8.6 | 16.5 | 16.6.1 | 17.0 | 17.3.1 | 18.7.1 | 26.0.1 |
|---|---|---|---|---|---|---|---|---|---|
| [CVE-2022-2294](https://nvd.nist.gov/vuln/detail/CVE-2022-2294) | WebRTC | **4** | fixed | fixed | fixed | fixed | fixed | fixed | fixed |
| [CVE-2022-26771](https://nvd.nist.gov/vuln/detail/CVE-2022-26771) | IOSurfaceAccelerator | no | fixed | fixed | fixed | fixed | fixed | fixed | fixed |
| [CVE-2022-32793](https://nvd.nist.gov/vuln/detail/CVE-2022-32793) | GPU Drivers | no | fixed | fixed | fixed | fixed | fixed | fixed | fixed |
| [CVE-2022-32893](https://nvd.nist.gov/vuln/detail/CVE-2022-32893) | WebKit | general | fixed | fixed | fixed | fixed | fixed | fixed | fixed |
| [CVE-2022-32894](https://nvd.nist.gov/vuln/detail/CVE-2022-32894) | Kernel | no | fixed | fixed | fixed | fixed | fixed | fixed | fixed |
| [CVE-2022-32917](https://nvd.nist.gov/vuln/detail/CVE-2022-32917) | Kernel | no | fixed | fixed | fixed | fixed | fixed | fixed | fixed |
| [CVE-2022-42827](https://nvd.nist.gov/vuln/detail/CVE-2022-42827) | Kernel | no | fixed | fixed | fixed | fixed | fixed | fixed | fixed |
| [CVE-2022-42856](https://nvd.nist.gov/vuln/detail/CVE-2022-42856) | WebKit | **1** | fixed | fixed | fixed | fixed | fixed | fixed | fixed |
| [CVE-2022-48503](https://nvd.nist.gov/vuln/detail/CVE-2022-48503) | JavaScriptCore | **3** | fixed | fixed | fixed | fixed | fixed | fixed | fixed |
| [CVE-2022-48618](https://nvd.nist.gov/vuln/detail/CVE-2022-48618) | Kernel | no | no | fixed | fixed | fixed | fixed | fixed | fixed |
| [CVE-2023-5217](https://nvd.nist.gov/vuln/detail/CVE-2023-5217) | WebRTC | no | no | **4** | **4** | **4** | fixed | fixed | fixed |
| [CVE-2023-23529](https://nvd.nist.gov/vuln/detail/CVE-2023-23529) | WebKit | **1** | fixed | fixed | fixed | fixed | fixed | fixed | fixed |
| [CVE-2023-28204](https://nvd.nist.gov/vuln/detail/CVE-2023-28204) | WebKit | no | fixed | fixed | fixed | fixed | fixed | fixed | fixed |
| [CVE-2023-28205](https://nvd.nist.gov/vuln/detail/CVE-2023-28205) | WebKit | general | fixed | fixed | fixed | fixed | fixed | fixed | fixed |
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
| [CVE-2023-43000](https://nvd.nist.gov/vuln/detail/CVE-2023-43000) | WebKit | general | general | general | fixed | fixed | fixed | fixed | fixed |
| [CVE-2023-43010](https://nvd.nist.gov/vuln/detail/CVE-2023-43010) | WebKit | general | general | general | general | general | fixed | fixed | fixed |
| [CVE-2024-23222](https://nvd.nist.gov/vuln/detail/CVE-2024-23222) | WebKit | **1** | **1** | **1** | **1** | **1** | fixed | fixed | fixed |
| [CVE-2024-23225](https://nvd.nist.gov/vuln/detail/CVE-2024-23225) | Kernel | no | no | no | no | no | no | fixed | fixed |
| [CVE-2024-23296](https://nvd.nist.gov/vuln/detail/CVE-2024-23296) | RTKit | no | no | no | no | no | no | fixed | fixed |
| [CVE-2024-27834](https://nvd.nist.gov/vuln/detail/CVE-2024-27834) | WebKit | 3+ | 3+ | 3+ | 3+ | 3+ | 3+ | fixed | fixed |
| [CVE-2024-44308](https://nvd.nist.gov/vuln/detail/CVE-2024-44308) | JavaScriptCore | n/a | n/a | **1** | **1** | **1** | **1** | fixed | fixed |
| [CVE-2024-44309](https://nvd.nist.gov/vuln/detail/CVE-2024-44309) | WebKit | no | no | no | no | no | no | fixed | fixed |
| [CVE-2025-6558](https://nvd.nist.gov/vuln/detail/CVE-2025-6558) | WebKit | 2+ | 2+ | 2+ | 2+ | 2+ | 2+ | fixed | fixed |
| [CVE-2025-14174](https://nvd.nist.gov/vuln/detail/CVE-2025-14174) | WebKit | n/a | n/a | n/a | n/a | n/a | n/a | 2+ | 2+ |
| [CVE-2025-24085](https://nvd.nist.gov/vuln/detail/CVE-2025-24085) | CoreMedia | no | no | no | no | no | no | fixed | fixed |
| [CVE-2025-24200](https://nvd.nist.gov/vuln/detail/CVE-2025-24200) | Accessibility | 1+ | fixed | 1+ | 1+ | 1+ | 1+ | fixed | fixed |
| [CVE-2025-24201](https://nvd.nist.gov/vuln/detail/CVE-2025-24201) | WebKit | no | fixed | 4+ | 4+ | 4+ | 4+ | fixed | fixed |
| [CVE-2025-31200](https://nvd.nist.gov/vuln/detail/CVE-2025-31200) | CoreAudio | no | no | no | no | no | no | fixed | fixed |
| [CVE-2025-31201](https://nvd.nist.gov/vuln/detail/CVE-2025-31201) | RPAC | no | no | no | no | no | no | fixed | fixed |
| [CVE-2025-31277](https://nvd.nist.gov/vuln/detail/CVE-2025-31277) | WebKit | n/a | n/a | n/a | n/a | n/a | n/a | fixed | fixed |
| [CVE-2025-43200](https://nvd.nist.gov/vuln/detail/CVE-2025-43200) | Messages | 1+ | fixed | 1+ | 1+ | 1+ | 1+ | fixed | fixed |
| [CVE-2025-43300](https://nvd.nist.gov/vuln/detail/CVE-2025-43300) | ImageIO | 1+ | fixed | 1+ | 1+ | 1+ | 1+ | fixed | fixed |
| [CVE-2025-43510](https://nvd.nist.gov/vuln/detail/CVE-2025-43510) | Kernel | no | no | no | no | no | no | no | no |
| [CVE-2025-43520](https://nvd.nist.gov/vuln/detail/CVE-2025-43520) | Kernel | no | no | no | no | no | no | no | no |
| [CVE-2025-43529](https://nvd.nist.gov/vuln/detail/CVE-2025-43529) | WebKit | **1** | **1** | **1** | **1** | **1** | **1** | **1** | **1** |
| [CVE-2026-20700](https://nvd.nist.gov/vuln/detail/CVE-2026-20700) | dyld | no | no | no | no | no | no | no | no |
| [CVE-2026-86950](https://nvd.nist.gov/vuln/detail/CVE-2026-86950) | CoreGraphics | 1+ | 1+ | 1+ | 1+ | 1+ | 1+ | 1+ | 1+ |
| [CVE-2026-111497](https://nvd.nist.gov/vuln/detail/CVE-2026-111497) | brotli | 1+ | 1+ | 1+ | 1+ | 1+ | 1+ | 1+ | 1+ |
| [CVE-2026-125350](https://nvd.nist.gov/vuln/detail/CVE-2026-125350) | libxslt | **1** | **1** | **1** | **1** | **1** | **1** | **1** | **1** |
| [CVE-2026-145459](https://nvd.nist.gov/vuln/detail/CVE-2026-145459) | MobileBackup | 1+ | 1+ | 1+ | 1+ | 1+ | 1+ | 1+ | 1+ |

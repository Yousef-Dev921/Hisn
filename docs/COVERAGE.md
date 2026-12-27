[Hisn](../README.md) · **CVE list** · [Supported versions](VERSIONS.md) · [Design](DESIGN.md) · [Testing](TESTING.md) · [Adding a patch](ADDING_A_FIX.md) · [CVE database](../db/README.md)

# CVE coverage

Generated from [`db/hisn-db.json`](../db/hisn-db.json) (2026-12-25) with `db/tools/make_coverage.py`. Do not edit manually.

The database has 2205 CVEs from 125 Apple security advisories. Hisn covers 196 of them on at least one supported iOS version and level: 159 are blocked or patched, 37 are mitigated. For 158 more there is only general hardening, which is not counted: nothing shows that it affects them. For 9 more, only published traces can be detected. All others need an iOS update.

| Status | Meaning |
|---|---|
| Blocked | The vulnerable code cannot be reached through the attack path that Hisn covers, or malformed data is rejected before it gets there |
| Patched | Hisn corrects the bug in memory in the apps and services that load tweaks. Other services stay vulnerable |
| Mitigated | The bug is still there. Something about this CVE shows that a path that Hisn closes, or a technique that it removes, affects it |
| General hardening | A feature or a compiler is off, but nothing shows that this affects the bug. Not counted as mitigated or covered |
| Detection Only | No protection. `hisnctl scan` looks for published traces of the exploit chains that used the CVE |
| ⚠️ | Exploited in the wild according to Apple, CISA or the published reports on Coruna, DarkSword and Triangulation |

| Evidence | Meaning |
|---|---|
| Tested | The bug itself, or a file with exactly its malformed structure, was tested on an iPhone 14 with iOS 16.5 and rejected |
| Feature off | iOS 16.5 is affected, and the feature with the vulnerable code was not available when tested on that iPhone. That the bug is in this feature comes from Apple's advisory and, where one is recorded, the fix commit |
| Patch active | iOS 16.5 is affected, and the patch was active on that iPhone. Valid data gave the same results as before. The bug itself was not triggered |
| Source | This CVE was not tested on a device. Based on Apple's advisory and WebKit's public fix commit |
| Advisory | This CVE was not tested on a device. Based on Apple's advisory; no fix commit is recorded |

An empty cell means detection only, or only general hardening: there is no evidence that Hisn affects the bug.

No real exploit was used. For WebKit CVEs whose fix commit was found, the published source of iOS 16.5 was searched for the vulnerable code; a CVE whose code is missing or disabled in this version is not counted for it.

## Totals by iOS version

| iOS | Not fixed by Apple | Exploited in the wild | Level 1: blocked / patched / mitigated | Level 2 | Level 3 | Level 4 |
|---|---|---|---|---|---|---|
| 15.4.1 | 1996 | 54 | 50 / 6 / 7 (⚠️ 9 / 5 / 4) | 74 / 6 / 17 (⚠️ 9 / 5 / 5), 47 general | 90 / 6 / 18 (⚠️ 12 / 5 / 6), 98 general | 92 / 6 / 33 (⚠️ 13 / 5 / 6), 117 general |
| 15.8.6 | 1765 | 26 | 37 / 3 / 5 (⚠️ 4 / 2 / 2) | 59 / 3 / 15 (⚠️ 4 / 2 / 3), 43 general | 71 / 3 / 16 (⚠️ 5 / 2 / 4), 87 general | 72 / 3 / 30 (⚠️ 5 / 2 / 4), 106 general |
| 16.5 | 1639 | 37 | 42 / 6 / 9 (⚠️ 8 / 4 / 4) | 67 / 5 / 19 (⚠️ 8 / 4 / 5), 43 general | 79 / 5 / 20 (⚠️ 9 / 4 / 6), 80 general | 83 / 5 / 32 (⚠️ 10 / 4 / 6), 112 general |
| 16.6.1 | 1593 | 31 | 38 / 6 / 7 (⚠️ 6 / 4 / 2) | 62 / 5 / 17 (⚠️ 6 / 4 / 3), 43 general | 74 / 5 / 18 (⚠️ 7 / 4 / 4), 78 general | 78 / 5 / 30 (⚠️ 8 / 4 / 4), 110 general |
| 17.0 | 1517 | 30 | 34 / 6 / 7 (⚠️ 6 / 4 / 2) | 65 / 5 / 17 (⚠️ 6 / 4 / 3), 43 general | 78 / 5 / 18 (⚠️ 7 / 4 / 4), 74 general | 82 / 5 / 30 (⚠️ 8 / 4 / 4), 106 general |
| 17.3.1 | 1432 | 21 | 31 / 5 / 6 (⚠️ 3 / 4 / 2) | 61 / 5 / 16 (⚠️ 3 / 4 / 3), 43 general | 76 / 5 / 17 (⚠️ 3 / 4 / 4), 70 general | 79 / 5 / 25 (⚠️ 3 / 4 / 4), 102 general |
| 18.7.1 | 990 | 9 | 30 / 3 / 5 (⚠️ 2 / 2 / 1) | 51 / 3 / 11 (⚠️ 2 / 2 / 2), 36 general | 75 / 3 / 11 (⚠️ 2 / 2 / 2), 58 general | 79 / 3 / 11 (⚠️ 2 / 2 / 2), 74 general |
| 26.0.1 | 944 | 9 | 29 / 3 / 5 (⚠️ 2 / 2 / 1) | 49 / 3 / 10 (⚠️ 2 / 2 / 2), 35 general | 73 / 3 / 10 (⚠️ 2 / 2 / 2), 57 general | 77 / 3 / 10 (⚠️ 2 / 2 / 2), 73 general |

"General" counts the CVEs with general hardening only. They are not part of the mitigated count.

A CVE counts as not fixed if the version lacks Apple's fix. Apple does not publish when a bug was introduced, so an older version may not have it. Only iOS 16.5 was tested on a device.

## CVEs by level

### Level 1

**Blocked (65):** CVE-2022-26700, CVE-2022-26716, CVE-2022-26719, CVE-2022-32792, CVE-2022-32923, ⚠️ CVE-2022-42856, CVE-2023-23496, ⚠️ CVE-2023-23529, CVE-2023-28198, ⚠️ CVE-2023-32439, CVE-2023-35074, ⚠️ CVE-2023-37450, CVE-2023-38594, CVE-2023-38595, CVE-2023-40403, CVE-2023-41074, ⚠️ CVE-2023-41993, CVE-2023-42833, ⚠️ CVE-2023-42917, ⚠️ CVE-2024-23222, CVE-2024-27833, CVE-2024-27851, ⚠️ CVE-2024-44308, CVE-2024-54505, CVE-2024-54543, CVE-2024-55549, CVE-2025-7424, CVE-2025-7425, CVE-2025-24855, CVE-2025-31206, CVE-2025-31215, CVE-2025-31278, CVE-2025-43211, CVE-2025-43212, CVE-2025-43342, CVE-2025-43343, CVE-2025-43421, CVE-2025-43425, CVE-2025-43438, CVE-2025-43440, CVE-2025-43441, CVE-2025-43457, ⚠️ CVE-2025-43529, CVE-2025-43541, CVE-2025-46298, CVE-2026-28903, CVE-2026-28905, CVE-2026-28984, CVE-2026-43663, CVE-2026-43703, CVE-2026-43706, CVE-2026-64715, CVE-2026-64780, CVE-2026-65331, CVE-2026-65333, CVE-2026-65334, CVE-2026-65338, CVE-2026-86922, CVE-2026-86986, CVE-2026-112653, CVE-2026-112659, ⚠️ CVE-2026-125350, CVE-2026-132519, CVE-2026-132528, CVE-2026-145404

**Patched (8):** ⚠️ CVE-2022-22620, ⚠️ CVE-2023-32373, CVE-2024-23214, ⚠️ CVE-2025-24200, ⚠️ CVE-2025-43200, ⚠️ CVE-2026-86950, ⚠️ CVE-2026-111497, CVE-2026-114015

**Mitigated (9):** ⚠️ CVE-2023-41061, ⚠️ CVE-2023-41064, ⚠️ CVE-2025-43300, CVE-2026-65335, CVE-2026-84627, CVE-2026-112610, CVE-2026-112611, CVE-2026-112673, ⚠️ CVE-2026-145459

**General hardening, not counted (1):** CVE-2021-30954

### Level 2 adds

**Blocked (38):** CVE-2022-22629, CVE-2022-26717, CVE-2022-32912, CVE-2023-38611, CVE-2024-4558, CVE-2024-23214, CVE-2024-23226, CVE-2024-27830, CVE-2024-27850, CVE-2024-27859, CVE-2024-40776, CVE-2024-40779, CVE-2024-40780, CVE-2024-44296, CVE-2025-24213, CVE-2025-31217, CVE-2025-43216, CVE-2025-43392, CVE-2025-43419, CVE-2026-20652, CVE-2026-28913, CVE-2026-28917, CVE-2026-28944, CVE-2026-39872, CVE-2026-43670, CVE-2026-43700, CVE-2026-43709, CVE-2026-43726, CVE-2026-43735, CVE-2026-43742, CVE-2026-43794, CVE-2026-64718, CVE-2026-64783, CVE-2026-112639, CVE-2026-112680, CVE-2026-112695, CVE-2026-112699, CVE-2026-145405

**Mitigated (11):** CVE-2024-44252, CVE-2024-44258, CVE-2024-54525, ⚠️ CVE-2025-6558, ⚠️ CVE-2025-14174, CVE-2025-24104, CVE-2025-43537, CVE-2026-28940, CVE-2026-28941, CVE-2026-43729, CVE-2026-43733

**General hardening, not counted (57):** CVE-2021-30910, CVE-2021-30911, CVE-2021-30929, CVE-2021-30940, CVE-2021-30941, CVE-2021-30971, CVE-2021-30973, CVE-2021-30979, CVE-2021-31009, CVE-2022-22579, CVE-2022-42810, CVE-2023-5841, CVE-2023-27949, CVE-2023-27950, CVE-2023-32368, CVE-2024-44126, CVE-2025-24127, ⚠️ CVE-2025-24201, CVE-2025-31281, CVE-2025-43221, CVE-2025-43224, CVE-2025-43383, CVE-2025-43384, CVE-2025-43385, CVE-2025-43386, CVE-2026-20616, CVE-2026-28966, CVE-2026-64722, CVE-2026-64768, CVE-2026-64769, CVE-2026-64770, CVE-2026-64771, CVE-2026-64772, CVE-2026-64774, CVE-2026-84497, CVE-2026-84532, CVE-2026-112413, CVE-2026-112449, CVE-2026-112461, CVE-2026-112485, CVE-2026-112486, CVE-2026-112491, CVE-2026-112565, CVE-2026-113893, CVE-2026-113953, CVE-2026-113959, CVE-2026-113962, CVE-2026-113999, CVE-2026-132305, CVE-2026-132313, CVE-2026-132314, CVE-2026-132323, CVE-2026-132330, CVE-2026-132436, CVE-2026-132551, CVE-2026-132552, CVE-2026-145430

### Level 3 adds

**Blocked (42):** CVE-2022-32886, CVE-2022-32888, ⚠️ CVE-2022-48503, ⚠️ CVE-2023-32435, ⚠️ CVE-2023-43010, CVE-2024-27808, CVE-2024-44185, CVE-2024-54479, CVE-2024-54508, CVE-2025-24158, CVE-2025-24162, CVE-2025-24189, CVE-2025-24264, CVE-2025-30427, CVE-2025-31204, CVE-2025-43213, CVE-2025-43214, CVE-2025-43265, CVE-2025-43430, CVE-2025-43431, CVE-2025-43432, CVE-2025-43434, CVE-2025-43535, CVE-2025-43536, CVE-2026-20644, CVE-2026-28901, CVE-2026-28947, CVE-2026-28953, CVE-2026-43658, CVE-2026-43712, CVE-2026-43740, CVE-2026-43745, CVE-2026-65332, CVE-2026-65336, CVE-2026-65340, CVE-2026-86974, CVE-2026-86985, CVE-2026-112623, CVE-2026-113903, CVE-2026-132406, CVE-2026-132518, CVE-2026-145397

**Mitigated (1):** ⚠️ CVE-2024-27834

**General hardening, not counted (66):** CVE-2021-30889, CVE-2021-30934, CVE-2021-30936, CVE-2021-30951, ⚠️ CVE-2021-30952, CVE-2021-30953, CVE-2021-30984, CVE-2022-22590, CVE-2022-22624, CVE-2022-22628, CVE-2022-26710, CVE-2022-32863, CVE-2022-32885, ⚠️ CVE-2022-32893, CVE-2022-42826, CVE-2022-42867, CVE-2022-46691, CVE-2022-46696, CVE-2022-46699, CVE-2022-46700, CVE-2023-23517, CVE-2023-23518, CVE-2023-28201, ⚠️ CVE-2023-28205, CVE-2023-32393, CVE-2023-38600, CVE-2023-39434, CVE-2023-40414, CVE-2023-41976, CVE-2023-42852, CVE-2023-42866, CVE-2023-42875, CVE-2023-42950, CVE-2023-42970, ⚠️ CVE-2023-43000, CVE-2024-23213, CVE-2024-27820, CVE-2024-27856, CVE-2024-54534, CVE-2025-24223, CVE-2025-31223, CVE-2025-31238, CVE-2025-31273, ⚠️ CVE-2025-31277, CVE-2025-43433, CVE-2026-43705, CVE-2026-43715, CVE-2026-65341, CVE-2026-65391, CVE-2026-112626, CVE-2026-112637, CVE-2026-112640, CVE-2026-112651, CVE-2026-112655, CVE-2026-112697, CVE-2026-113949, CVE-2026-132415, CVE-2026-132509, CVE-2026-132512, CVE-2026-132515, CVE-2026-132517, CVE-2026-132520, CVE-2026-132521, CVE-2026-145377, CVE-2026-145409, CVE-2026-145410

### Level 4 adds

**Blocked (7):** ⚠️ CVE-2022-2294, ⚠️ CVE-2023-5217, CVE-2025-43356, CVE-2026-65391, CVE-2026-113901, CVE-2026-132513, CVE-2026-132520

**Mitigated (16):** CVE-2022-22599, CVE-2022-22677, CVE-2022-32870, CVE-2022-32871, CVE-2023-41982, CVE-2023-41988, CVE-2023-41997, CVE-2023-42897, CVE-2024-23289, CVE-2024-23293, CVE-2024-40813, CVE-2024-40818, CVE-2024-40840, CVE-2024-40853, CVE-2025-24198, CVE-2025-30436

**General hardening, not counted (36):** CVE-2021-30875, CVE-2023-32366, CVE-2023-32394, CVE-2024-27819, CVE-2024-40822, CVE-2024-40851, CVE-2024-44139, CVE-2024-44179, CVE-2024-44180, CVE-2024-44235, CVE-2024-44240, CVE-2024-44251, CVE-2024-44302, CVE-2024-54470, CVE-2024-54486, CVE-2025-24182, CVE-2025-24244, CVE-2025-43400, CVE-2025-43418, CVE-2026-28856, CVE-2026-28979, CVE-2026-43717, CVE-2026-43718, CVE-2026-43746, CVE-2026-64719, CVE-2026-65390, CVE-2026-84524, CVE-2026-84596, CVE-2026-84597, CVE-2026-84614, CVE-2026-86970, CVE-2026-112642, CVE-2026-112656, CVE-2026-112683, CVE-2026-113950, CVE-2026-114026

## Details by protection

### Patch: TLS certificates

From level 1. Tested on the iPhone: An unreadable first certificate is rejected; ten HTTPS sites work as before.

| CVE | Component | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|
| [CVE-2026-114015](https://nvd.nist.gov/vuln/detail/CVE-2026-114015) | boringssl (AirDrop) | Network interception | 17.7.12, 18.7.13, 26.7.5, 27.3.1 | Patched | Patched | Patched | Patched | Tested |

### Patch: Brotli decompression

From level 1. Tested on the iPhone: Google's fixed decoder is active in apps and web pages; downloads are identical with and without it.

| CVE | Component | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|
| ⚠️ [CVE-2026-111497](https://nvd.nist.gov/vuln/detail/CVE-2026-111497) | brotli | Memory corruption | 26.7.3, 27.2.1 | Patched | Patched | Patched | Patched | Patch active |

### Patch: font rendering

From level 1. Tested on the iPhone: The check is active; 16 texts in four fonts and four sizes are identical with and without it.

| CVE | Component | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|
| ⚠️ [CVE-2026-86950](https://nvd.nist.gov/vuln/detail/CVE-2026-86950) | CoreGraphics | Code execution | 18.7.11, 26.7.1 | Patched | Patched | Patched | Patched | Patch active |

### Patch: WebKit animations (up to iOS 16.4)

From level 1. Tested on the iPhone: iOS 16.5 has Apple's fix, so a test build of the patch treated the iPhone as iOS 16.4: it was active, and 21 ordinary uses of animations gave the same results with and without it.

| CVE | Component | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|
| ⚠️ [CVE-2023-32373](https://nvd.nist.gov/vuln/detail/CVE-2023-32373) | WebKit | Code execution | 15.7.6, 16.5 | Patched | Patched | Patched | Patched | Source |

### Patch: WebKit history (iOS 15.0 to 15.3)

From level 1. Not tested on a device, because iOS 16.5 no longer has the vulnerable function. Its logic was tested on a Mac.

| CVE | Component | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|
| ⚠️ [CVE-2022-22620](https://nvd.nist.gov/vuln/detail/CVE-2022-22620) | WebKit | Code execution | 15.3.1 | Patched | Patched | Patched | Patched | Advisory |

### Patch: backup databases

From level 1. Tested on the iPhone: Active in the iOS backup service. In a test program, Apple's backup code copies 24 ordinary databases with the same content, no longer opens received files as databases, and still leaves out deleted rows. A complete backup was not compared.

| CVE | Component | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|
| ⚠️ [CVE-2026-145459](https://nvd.nist.gov/vuln/detail/CVE-2026-145459) | MobileBackup | Code execution | 27.3.1 | Mitigated | Mitigated | Mitigated | Mitigated | Advisory |

### Patch: iMessage resend

From level 1. Tested on the iPhone: The check is active in `imagent`; its logic was tested on a Mac.

| CVE | Component | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|
| ⚠️ [CVE-2025-43200](https://nvd.nist.gov/vuln/detail/CVE-2025-43200) | Messages | Other | 15.8.4, 16.7.11, 17.7.5, 18.3.1 | Patched | Patched | Patched | Patched | Patch active |

### Patch: USB Restricted Mode

From level 1. Tested on the iPhone: The check is active in `profiled`, and other settings can still be changed; its logic for a locked device was tested on a Mac.

| CVE | Component | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|
| ⚠️ [CVE-2025-24200](https://nvd.nist.gov/vuln/detail/CVE-2025-24200) | Accessibility | Lock screen / physical access | 15.8.4, 16.7.11, 17.7.5, 18.3.1 | Patched | Patched | Patched | Patched | Patch active |

### Optimizing JIT compilers off (DFG and FTL for JavaScript, OMG for WebAssembly)

From level 1. Tested on the iPhone: Loops take 2 to 10 times as long in JavaScript and twice as long in WebAssembly, which shows that the compilers are off.

| CVE | Component | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|
| ⚠️ [CVE-2022-42856](https://nvd.nist.gov/vuln/detail/CVE-2022-42856) | WebKit | Code execution | 15.7.2, 16.2 | Blocked | Blocked | Blocked | Blocked | Source |
| ⚠️ [CVE-2023-23529](https://nvd.nist.gov/vuln/detail/CVE-2023-23529) | WebKit | Code execution | 15.7.4, 16.3.1 | Blocked | Blocked | Blocked | Blocked | Source |
| ⚠️ [CVE-2023-32439](https://nvd.nist.gov/vuln/detail/CVE-2023-32439) | WebKit | Code execution | 15.7.7, 16.5.1 | Blocked | Blocked | Blocked | Blocked | Feature off |
| ⚠️ [CVE-2023-37450](https://nvd.nist.gov/vuln/detail/CVE-2023-37450) | WebKit | Code execution | 15.7.8, 16.6 | Blocked | Blocked | Blocked | Blocked | Feature off |
| ⚠️ [CVE-2023-41993](https://nvd.nist.gov/vuln/detail/CVE-2023-41993) | WebKit | Code execution | 16.7, 17.0.1 | Blocked | Blocked | Blocked | Blocked | Feature off |
| ⚠️ [CVE-2023-42917](https://nvd.nist.gov/vuln/detail/CVE-2023-42917) | WebKit | Code execution | 15.8.1, 16.7.3, 17.1.2 | Blocked | Blocked | Blocked | Blocked | Feature off |
| ⚠️ [CVE-2024-23222](https://nvd.nist.gov/vuln/detail/CVE-2024-23222) | WebKit | Code execution | 15.8.7, 16.7.5, 17.3 | Blocked | Blocked | Blocked | Blocked | Feature off |
| ⚠️ [CVE-2024-44308](https://nvd.nist.gov/vuln/detail/CVE-2024-44308) | JavaScriptCore | Code execution | 17.7.2, 18.1.1 | Blocked | Blocked | Blocked | Blocked | Feature off |
| ⚠️ [CVE-2025-43529](https://nvd.nist.gov/vuln/detail/CVE-2025-43529) | WebKit | Code execution | 18.7.3, 26.2 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2021-30954](https://nvd.nist.gov/vuln/detail/CVE-2021-30954) | WebKit | Code execution | 15.2 | General hardening | General hardening | General hardening | General hardening |  |
| [CVE-2022-26700](https://nvd.nist.gov/vuln/detail/CVE-2022-26700) | WebKit | Code execution | 15.5 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2022-26716](https://nvd.nist.gov/vuln/detail/CVE-2022-26716) | WebKit | Code execution | 15.5 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2022-26719](https://nvd.nist.gov/vuln/detail/CVE-2022-26719) | WebKit | Code execution | 15.5 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2022-32792](https://nvd.nist.gov/vuln/detail/CVE-2022-32792) | WebKit | Code execution | 15.6 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2022-32923](https://nvd.nist.gov/vuln/detail/CVE-2022-32923) | WebKit | Data exposure | 15.7.1, 16.1 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2023-23496](https://nvd.nist.gov/vuln/detail/CVE-2023-23496) | WebKit | Code execution | 15.7.2, 16.3 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2023-28198](https://nvd.nist.gov/vuln/detail/CVE-2023-28198) | WebKit | Code execution | 15.7.4, 16.4 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2023-35074](https://nvd.nist.gov/vuln/detail/CVE-2023-35074) | WebKit | Code execution | 17 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2023-38594](https://nvd.nist.gov/vuln/detail/CVE-2023-38594) | WebKit | Code execution | 15.7.8, 16.6 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2023-38595](https://nvd.nist.gov/vuln/detail/CVE-2023-38595) | WebKit | Code execution | 16.6 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2023-41074](https://nvd.nist.gov/vuln/detail/CVE-2023-41074) | WebKit | Code execution | 17 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2023-42833](https://nvd.nist.gov/vuln/detail/CVE-2023-42833) | WebKit | Code execution | 17 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2024-27833](https://nvd.nist.gov/vuln/detail/CVE-2024-27833) | WebKit | Code execution | 16.7.8, 17.5 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2024-27851](https://nvd.nist.gov/vuln/detail/CVE-2024-27851) | WebKit | Code execution | 17.5 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2024-54505](https://nvd.nist.gov/vuln/detail/CVE-2024-54505) | WebKit | Memory corruption | 17.7.3, 18.2 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2024-54543](https://nvd.nist.gov/vuln/detail/CVE-2024-54543) | WebKit | Memory corruption | 17.7.6, 18.2 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2025-31206](https://nvd.nist.gov/vuln/detail/CVE-2025-31206) | WebKit | Crash / denial of service | 17.7.7, 18.5 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2025-31215](https://nvd.nist.gov/vuln/detail/CVE-2025-31215) | WebKit | Crash / denial of service | 17.7.7, 18.5 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2025-31278](https://nvd.nist.gov/vuln/detail/CVE-2025-31278) | WebKit | Memory corruption | 17.7.9, 18.6 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2025-43211](https://nvd.nist.gov/vuln/detail/CVE-2025-43211) | WebKit | Crash / denial of service | 17.7.9, 18.6 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2025-43212](https://nvd.nist.gov/vuln/detail/CVE-2025-43212) | WebKit | Crash / denial of service | 18.6 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2025-43342](https://nvd.nist.gov/vuln/detail/CVE-2025-43342) | WebKit | Crash / denial of service | 18.7, 26 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2025-43343](https://nvd.nist.gov/vuln/detail/CVE-2025-43343) | WebKit | Crash / denial of service | 26 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2025-43421](https://nvd.nist.gov/vuln/detail/CVE-2025-43421) | WebKit | Crash / denial of service | 26.1 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2025-43425](https://nvd.nist.gov/vuln/detail/CVE-2025-43425) | WebKit | Crash / denial of service | 26.1 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2025-43438](https://nvd.nist.gov/vuln/detail/CVE-2025-43438) | WebKit | Crash / denial of service | 18.7.2, 26.1 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2025-43440](https://nvd.nist.gov/vuln/detail/CVE-2025-43440) | WebKit | Crash / denial of service | 26.1 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2025-43441](https://nvd.nist.gov/vuln/detail/CVE-2025-43441) | WebKit | Crash / denial of service | 18.7.2, 26.1 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2025-43457](https://nvd.nist.gov/vuln/detail/CVE-2025-43457) | WebKit | Crash / denial of service | 26.1 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2025-43541](https://nvd.nist.gov/vuln/detail/CVE-2025-43541) | WebKit | Crash / denial of service | 18.7.3, 26.2 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2025-46298](https://nvd.nist.gov/vuln/detail/CVE-2025-46298) | WebKit | Crash / denial of service | 26.2 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2026-28903](https://nvd.nist.gov/vuln/detail/CVE-2026-28903) | WebKit | Crash / denial of service | 18.7.9, 26.5 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-28905](https://nvd.nist.gov/vuln/detail/CVE-2026-28905) | WebKit | Crash / denial of service | 26.5 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2026-28984](https://nvd.nist.gov/vuln/detail/CVE-2026-28984) | WebKit | Crash / denial of service | 18.7.10, 26.5 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2026-43663](https://nvd.nist.gov/vuln/detail/CVE-2026-43663) | WebKit | Crash / denial of service | 18.7.10, 26.5.2 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-64715](https://nvd.nist.gov/vuln/detail/CVE-2026-64715) | WebKit | Crash / denial of service | 18.7.10, 26.6.1 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-64780](https://nvd.nist.gov/vuln/detail/CVE-2026-64780) | WebKit | Crash / denial of service | 18.7.10, 26.6.1 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-65331](https://nvd.nist.gov/vuln/detail/CVE-2026-65331) | WebKit | Crash / denial of service | 18.7.10, 26.6.1 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-65333](https://nvd.nist.gov/vuln/detail/CVE-2026-65333) | WebKit | Crash / denial of service | 18.7.10, 26.6.1 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-65334](https://nvd.nist.gov/vuln/detail/CVE-2026-65334) | WebKit | Crash / denial of service | 18.7.10, 26.6.1 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-65335](https://nvd.nist.gov/vuln/detail/CVE-2026-65335) | WebKit | Crash / denial of service | 18.7.10, 26.6.1 | Mitigated | Mitigated | Mitigated | Mitigated | Source |
| [CVE-2026-65338](https://nvd.nist.gov/vuln/detail/CVE-2026-65338) | WebKit | Crash / denial of service | 18.7.10, 26.6.1 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-86922](https://nvd.nist.gov/vuln/detail/CVE-2026-86922) | WebKit | Code execution | 27 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2026-86986](https://nvd.nist.gov/vuln/detail/CVE-2026-86986) | WebKit | Crash / denial of service | 26.7.2, 27.2 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2026-112653](https://nvd.nist.gov/vuln/detail/CVE-2026-112653) | WebKit | Crash / denial of service | 26.7.2, 27.2 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-112659](https://nvd.nist.gov/vuln/detail/CVE-2026-112659) | WebKit | Code execution | 26.7.2, 27.2 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2026-112673](https://nvd.nist.gov/vuln/detail/CVE-2026-112673) | WebKit | Crash / denial of service | 26.7.2, 27.2 | Mitigated | Mitigated | Mitigated | Mitigated | Source |
| [CVE-2026-132519](https://nvd.nist.gov/vuln/detail/CVE-2026-132519) | WebKit | Memory corruption | 26.7.4, 27.3 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-132528](https://nvd.nist.gov/vuln/detail/CVE-2026-132528) | WebKit | Memory corruption | 27.3 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-145404](https://nvd.nist.gov/vuln/detail/CVE-2026-145404) | WebKit | Memory corruption | 26.7.4, 27.3 | Blocked | Blocked | Blocked | Blocked | Feature off |

### WebAssembly off

From level 3. Tested on the iPhone: `WebAssembly` does not exist in pages, workers, shared workers and service workers.

| CVE | Component | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|
| ⚠️ [CVE-2022-48503](https://nvd.nist.gov/vuln/detail/CVE-2022-48503) | JavaScriptCore | Code execution | 15.6 | Detection Only | Detection Only | Blocked | Blocked | Source |
| ⚠️ [CVE-2023-32435](https://nvd.nist.gov/vuln/detail/CVE-2023-32435) | WebKit | Code execution | 15.7.7, 16.4 | – | – | Blocked | Blocked | Source |
| ⚠️ [CVE-2023-43010](https://nvd.nist.gov/vuln/detail/CVE-2023-43010) | WebKit | Memory corruption | 15.8.7, 16.7.15, 17.2 | Detection Only | Detection Only | Blocked | Blocked | Feature off |
| [CVE-2022-32886](https://nvd.nist.gov/vuln/detail/CVE-2022-32886) | WebKit | Code execution | 15.7, 16 | – | – | Blocked | Blocked | Source |
| [CVE-2022-32888](https://nvd.nist.gov/vuln/detail/CVE-2022-32888) | WebKit | Code execution | 15.7, 16 | – | – | Blocked | Blocked | Source |
| [CVE-2024-44185](https://nvd.nist.gov/vuln/detail/CVE-2024-44185) | WebKit | Crash / denial of service | 17.6 | – | – | Blocked | Blocked | Feature off |
| [CVE-2024-54479](https://nvd.nist.gov/vuln/detail/CVE-2024-54479) | WebKit | Crash / denial of service | 17.7.3, 18.2 | – | – | Blocked | Blocked | Feature off |
| [CVE-2024-54508](https://nvd.nist.gov/vuln/detail/CVE-2024-54508) | WebKit | Crash / denial of service | 17.7.6, 18.2 | – | – | Blocked | Blocked | Source |
| [CVE-2025-24158](https://nvd.nist.gov/vuln/detail/CVE-2025-24158) | WebKit | Crash / denial of service | 18.3 | – | – | Blocked | Blocked | Source |
| [CVE-2025-24162](https://nvd.nist.gov/vuln/detail/CVE-2025-24162) | WebKit | Crash / denial of service | 18.3 | – | – | Blocked | Blocked | Source |
| [CVE-2025-24189](https://nvd.nist.gov/vuln/detail/CVE-2025-24189) | WebKit | Memory corruption | 18.3 | – | – | Blocked | Blocked | Source |
| [CVE-2025-31204](https://nvd.nist.gov/vuln/detail/CVE-2025-31204) | WebKit | Memory corruption | 18.5 | – | – | Blocked | Blocked | Source |
| [CVE-2025-43213](https://nvd.nist.gov/vuln/detail/CVE-2025-43213) | WebKit | Crash / denial of service | 18.6 | – | – | Blocked | Blocked | Source |
| [CVE-2025-43214](https://nvd.nist.gov/vuln/detail/CVE-2025-43214) | WebKit | Crash / denial of service | 18.6 | – | – | Blocked | Blocked | Source |
| [CVE-2025-43430](https://nvd.nist.gov/vuln/detail/CVE-2025-43430) | WebKit | Crash / denial of service | 26.1 | – | – | Blocked | Blocked | Source |
| [CVE-2025-43431](https://nvd.nist.gov/vuln/detail/CVE-2025-43431) | WebKit | Memory corruption | 18.7.2, 26.1 | – | – | Blocked | Blocked | Source |
| [CVE-2025-43432](https://nvd.nist.gov/vuln/detail/CVE-2025-43432) | WebKit | Crash / denial of service | 26.1 | – | – | Blocked | Blocked | Feature off |
| [CVE-2025-43434](https://nvd.nist.gov/vuln/detail/CVE-2025-43434) | WebKit | Crash / denial of service | 18.7.2, 26.1 | – | – | Blocked | Blocked | Source |
| [CVE-2025-43535](https://nvd.nist.gov/vuln/detail/CVE-2025-43535) | WebKit | Crash / denial of service | 18.7.3, 26.2 | – | – | Blocked | Blocked | Source |
| [CVE-2026-20644](https://nvd.nist.gov/vuln/detail/CVE-2026-20644) | WebKit | Crash / denial of service | 18.7.5, 26.3 | – | – | Blocked | Blocked | Source |
| [CVE-2026-28901](https://nvd.nist.gov/vuln/detail/CVE-2026-28901) | WebKit | Crash / denial of service | 26.5 | – | – | Blocked | Blocked | Source |
| [CVE-2026-28947](https://nvd.nist.gov/vuln/detail/CVE-2026-28947) | WebKit | Crash / denial of service | 18.7.10, 26.5 | – | – | Blocked | Blocked | Source |
| [CVE-2026-28953](https://nvd.nist.gov/vuln/detail/CVE-2026-28953) | WebKit | Crash / denial of service | 18.7.9, 26.5 | – | – | Blocked | Blocked | Source |
| [CVE-2026-43658](https://nvd.nist.gov/vuln/detail/CVE-2026-43658) | WebKit | Crash / denial of service | 18.7.10, 26.5 | – | – | Blocked | Blocked | Source |
| [CVE-2026-43712](https://nvd.nist.gov/vuln/detail/CVE-2026-43712) | WebKit | Crash / denial of service | 26.5.2 | – | – | Blocked | Blocked | Source |
| [CVE-2026-43745](https://nvd.nist.gov/vuln/detail/CVE-2026-43745) | WebKit | Crash / denial of service | 18.7.10, 26.5.2 | – | – | Blocked | Blocked | Source |
| [CVE-2026-65332](https://nvd.nist.gov/vuln/detail/CVE-2026-65332) | WebKit | Crash / denial of service | 18.7.10, 26.6.1 | – | – | Blocked | Blocked | Source |
| [CVE-2026-65336](https://nvd.nist.gov/vuln/detail/CVE-2026-65336) | WebKit | Crash / denial of service | 18.7.10, 26.6.1 | – | – | Blocked | Blocked | Source |
| [CVE-2026-86974](https://nvd.nist.gov/vuln/detail/CVE-2026-86974) | WebKit | Memory corruption | 26.7.2, 27.2 | – | – | Blocked | Blocked | Feature off |
| [CVE-2026-86985](https://nvd.nist.gov/vuln/detail/CVE-2026-86985) | WebKit | Crash / denial of service | 26.7.2, 27.2 | – | – | Blocked | Blocked | Source |
| [CVE-2026-112623](https://nvd.nist.gov/vuln/detail/CVE-2026-112623) | WebKit | Code execution | 26.7.2, 27.2 | – | – | Blocked | Blocked | Source |
| [CVE-2026-113903](https://nvd.nist.gov/vuln/detail/CVE-2026-113903) | WebKit | Other | 27.2 | – | – | Blocked | Blocked | Source |
| [CVE-2026-132518](https://nvd.nist.gov/vuln/detail/CVE-2026-132518) | WebKit | Crash / denial of service | 27.3 | – | – | Blocked | Blocked | Feature off |
| [CVE-2026-145397](https://nvd.nist.gov/vuln/detail/CVE-2026-145397) | WebKit | Memory corruption | 27.3 | – | – | Blocked | Blocked | Feature off |

### XSLT off

From level 1. Tested on the iPhone: Stylesheets from scripts, from external files and inside the page are all rejected.

| CVE | Component | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|
| ⚠️ [CVE-2026-125350](https://nvd.nist.gov/vuln/detail/CVE-2026-125350) | libxslt | Memory corruption | 27.3 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2023-40403](https://nvd.nist.gov/vuln/detail/CVE-2023-40403) | libxslt | Data exposure | 16.7, 17 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2024-55549](https://nvd.nist.gov/vuln/detail/CVE-2024-55549) | libxslt | Crash / denial of service | 17.7.4, 18.3 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2025-7424](https://nvd.nist.gov/vuln/detail/CVE-2025-7424) | libxslt | Memory corruption | 17.7.9, 18.6 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2025-7425](https://nvd.nist.gov/vuln/detail/CVE-2025-7425) | libxml2 | Memory corruption | 18.6 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2025-24855](https://nvd.nist.gov/vuln/detail/CVE-2025-24855) | libxslt | Crash / denial of service | 17.7.4, 18.3 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-43703](https://nvd.nist.gov/vuln/detail/CVE-2026-43703) | libxslt | Crash / denial of service | 26.5.2 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-43706](https://nvd.nist.gov/vuln/detail/CVE-2026-43706) | libxslt | Crash / denial of service | 26.5.2 | Blocked | Blocked | Blocked | Blocked | Feature off |

### WebGL and WebGPU off

From level 2. Tested on the iPhone: No WebGL context in pages; on iOS 16.5, workers have none even without Hisn. WebGPU came with a later iOS version and was not tested.

| CVE | Component | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|
| ⚠️ [CVE-2025-6558](https://nvd.nist.gov/vuln/detail/CVE-2025-6558) | WebKit | Crash / denial of service | 17.7.9, 18.6 | – | Mitigated | Mitigated | Mitigated | Advisory |
| ⚠️ [CVE-2025-14174](https://nvd.nist.gov/vuln/detail/CVE-2025-14174) | WebKit | Memory corruption | 18.7.3, 26.2 | Detection Only | Mitigated | Mitigated | Mitigated | Advisory |
| ⚠️ [CVE-2025-24201](https://nvd.nist.gov/vuln/detail/CVE-2025-24201) | WebKit | Web sandbox escape | 15.8.4, 16.7.11, 17.7.6, 18.3.2 | – | General hardening | General hardening | General hardening |  |
| [CVE-2022-22629](https://nvd.nist.gov/vuln/detail/CVE-2022-22629) | WebKit | Code execution | 15.4 | – | Blocked | Blocked | Blocked | Source |
| [CVE-2022-26717](https://nvd.nist.gov/vuln/detail/CVE-2022-26717) | WebKit | Code execution | 15.5 | – | Blocked | Blocked | Blocked | Source |
| [CVE-2022-32912](https://nvd.nist.gov/vuln/detail/CVE-2022-32912) | WebKit | Code execution | 15.7, 16 | – | Blocked | Blocked | Blocked | Source |
| [CVE-2024-4558](https://nvd.nist.gov/vuln/detail/CVE-2024-4558) | WebKit | Crash / denial of service | 17.6 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2024-23214](https://nvd.nist.gov/vuln/detail/CVE-2024-23214) | WebKit | Code execution | 16.7.5, 17.3 | Patched | Blocked | Blocked | Blocked | Patch active |
| [CVE-2024-23226](https://nvd.nist.gov/vuln/detail/CVE-2024-23226) | WebKit | Code execution | 17.4 | – | Blocked | Blocked | Blocked | Source |
| [CVE-2024-27859](https://nvd.nist.gov/vuln/detail/CVE-2024-27859) | WebKit | Code execution | 17.4 | – | Blocked | Blocked | Blocked | Source |
| [CVE-2025-31217](https://nvd.nist.gov/vuln/detail/CVE-2025-31217) | WebKit | Crash / denial of service | 17.7.7, 18.5 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2025-43419](https://nvd.nist.gov/vuln/detail/CVE-2025-43419) | WebKit | Memory corruption | 26 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-28913](https://nvd.nist.gov/vuln/detail/CVE-2026-28913) | WebKit | Crash / denial of service | 26.5 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-28917](https://nvd.nist.gov/vuln/detail/CVE-2026-28917) | WebKit | Crash / denial of service | 18.7.9, 26.5 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-43700](https://nvd.nist.gov/vuln/detail/CVE-2026-43700) | WebKit | Data exposure | 18.7.10, 26.5.2 | – | Blocked | Blocked | Blocked | Source |
| [CVE-2026-43709](https://nvd.nist.gov/vuln/detail/CVE-2026-43709) | WebKit | Crash / denial of service | 26.5.2 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-43735](https://nvd.nist.gov/vuln/detail/CVE-2026-43735) | WebKit | Cross-origin / script injection | 18.7.10, 26.5.2 | – | Blocked | Blocked | Blocked | Source |
| [CVE-2026-43742](https://nvd.nist.gov/vuln/detail/CVE-2026-43742) | WebKit | Crash / denial of service | 18.7.10, 26.5.2 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-43794](https://nvd.nist.gov/vuln/detail/CVE-2026-43794) | WebKit | Memory corruption | 18.7.10, 26.6.1 | – | Blocked | Blocked | Blocked | Source |
| [CVE-2026-112680](https://nvd.nist.gov/vuln/detail/CVE-2026-112680) | WebKit | Memory disclosure | 26.7.2, 27.2 | – | Blocked | Blocked | Blocked | Source |
| [CVE-2026-112699](https://nvd.nist.gov/vuln/detail/CVE-2026-112699) | WebKit | Memory disclosure | 26.7.2, 27.2 | – | Blocked | Blocked | Blocked | Source |
| [CVE-2026-145405](https://nvd.nist.gov/vuln/detail/CVE-2026-145405) | WebKit | Crash / denial of service | 27.3 | – | Blocked | Blocked | Blocked | Source |

### Web Audio off

From level 2. Tested on the iPhone: `AudioContext` and `OfflineAudioContext` do not exist.

| CVE | Component | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|
| [CVE-2024-27850](https://nvd.nist.gov/vuln/detail/CVE-2024-27850) | WebKit | Data exposure | 17.5 | – | Blocked | Blocked | Blocked | Source |
| [CVE-2024-40776](https://nvd.nist.gov/vuln/detail/CVE-2024-40776) | WebKit | Crash / denial of service | 16.7.9, 17.6 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2024-40779](https://nvd.nist.gov/vuln/detail/CVE-2024-40779) | WebKit | Crash / denial of service | 16.7.9, 17.6 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2024-40780](https://nvd.nist.gov/vuln/detail/CVE-2024-40780) | WebKit | Crash / denial of service | 16.7.9, 17.6 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2025-24213](https://nvd.nist.gov/vuln/detail/CVE-2025-24213) | WebKit | Memory corruption | 17.7.7, 18.5 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2025-43216](https://nvd.nist.gov/vuln/detail/CVE-2025-43216) | WebKit | Crash / denial of service | 17.7.9, 18.6 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-20652](https://nvd.nist.gov/vuln/detail/CVE-2026-20652) | WebKit | Crash / denial of service | 18.7.5, 26.3 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-39872](https://nvd.nist.gov/vuln/detail/CVE-2026-39872) | WebKit | Crash / denial of service | 18.7.10, 26.5.2 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-43670](https://nvd.nist.gov/vuln/detail/CVE-2026-43670) | WebKit | Cross-origin / script injection | 18.7.9, 26.5 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-43726](https://nvd.nist.gov/vuln/detail/CVE-2026-43726) | WebKit | Crash / denial of service | 18.7.10, 26.5.2 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-112695](https://nvd.nist.gov/vuln/detail/CVE-2026-112695) | WebKit | Crash / denial of service | 26.7.2, 27.2 | – | Blocked | Blocked | Blocked | Feature off |

### Rarely used web features off

From level 2. Tested on the iPhone: BroadcastChannel, OffscreenCanvas, suggestion lists, speech input, folder upload and link pings are off, also in workers. Link pings stay on iOS 26, where WebKit no longer has a switch for them.

| CVE | Component | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|
| [CVE-2023-38611](https://nvd.nist.gov/vuln/detail/CVE-2023-38611) | WebKit | Code execution | 16.6 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2024-27830](https://nvd.nist.gov/vuln/detail/CVE-2024-27830) | WebKit Canvas | Data exposure | 17.5 | – | Blocked | Blocked | Blocked | Source |
| [CVE-2024-44296](https://nvd.nist.gov/vuln/detail/CVE-2024-44296) | WebKit | Cross-origin / script injection | 17.7.1, 18.1 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2025-43392](https://nvd.nist.gov/vuln/detail/CVE-2025-43392) | WebKit Canvas | Cross-origin / script injection | 18.7.2, 26.1 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-28944](https://nvd.nist.gov/vuln/detail/CVE-2026-28944) | WebRTC | Crash / denial of service | 26.5 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-64718](https://nvd.nist.gov/vuln/detail/CVE-2026-64718) | WebKit Canvas | Crash / denial of service | 26.7, 27 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-64783](https://nvd.nist.gov/vuln/detail/CVE-2026-64783) | WebKit | Crash / denial of service | 26.6 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-112639](https://nvd.nist.gov/vuln/detail/CVE-2026-112639) | WebKit Process Model | Code execution | 26.7.2, 27.2 | – | Blocked | Blocked | Blocked | Feature off |

### WebRTC off

From level 4. Tested on the iPhone: `RTCPeerConnection` does not exist.

| CVE | Component | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|
| ⚠️ [CVE-2022-2294](https://nvd.nist.gov/vuln/detail/CVE-2022-2294) | WebRTC | Code execution | 15.6 | – | – | – | Blocked | Source |
| ⚠️ [CVE-2023-5217](https://nvd.nist.gov/vuln/detail/CVE-2023-5217) | WebRTC | Code execution | 16.7.1, 17.0.3 | – | – | – | Blocked | Feature off |
| [CVE-2022-22677](https://nvd.nist.gov/vuln/detail/CVE-2022-22677) | WebRTC | Data exposure | 15.5 | – | – | – | Mitigated | Source |
| [CVE-2026-28979](https://nvd.nist.gov/vuln/detail/CVE-2026-28979) | WebRTC | Crash / denial of service | 18.7.10, 26.5.2 | – | – | – | General hardening |  |
| [CVE-2026-43717](https://nvd.nist.gov/vuln/detail/CVE-2026-43717) | WebRTC | Crash / denial of service | 18.7.10, 26.5.2 | – | – | – | General hardening |  |
| [CVE-2026-43718](https://nvd.nist.gov/vuln/detail/CVE-2026-43718) | WebRTC | Crash / denial of service | 26.5.2 | – | – | – | General hardening |  |
| [CVE-2026-43746](https://nvd.nist.gov/vuln/detail/CVE-2026-43746) | WebRTC | Crash / denial of service | 18.7.10, 26.5.2 | – | – | – | General hardening |  |
| [CVE-2026-64719](https://nvd.nist.gov/vuln/detail/CVE-2026-64719) | WebRTC | Crash / denial of service | 18.7.10, 26.6 | – | – | – | General hardening |  |
| [CVE-2026-65390](https://nvd.nist.gov/vuln/detail/CVE-2026-65390) | WebRTC | Memory corruption | 26.6.1 | – | – | – | General hardening |  |
| [CVE-2026-65391](https://nvd.nist.gov/vuln/detail/CVE-2026-65391) | WebRTC | Memory corruption | 26.6.1 | – | – | General hardening | Blocked | Feature off |
| [CVE-2026-132513](https://nvd.nist.gov/vuln/detail/CVE-2026-132513) | WebRTC | Memory disclosure | 27.3 | – | – | – | Blocked | Feature off |

### Apple's Lockdown Mode for web pages (iOS 16 and later)

From level 4. Tested on the iPhone: IndexedDB, WebCodecs, media capture, shared and service workers are off, and web fonts other than the files on Apple's Lockdown Mode list are refused, on iOS 16 also inside SVG pictures.

| CVE | Component | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|
| [CVE-2023-32366](https://nvd.nist.gov/vuln/detail/CVE-2023-32366) | FontParser | Code execution | 15.7.4, 16.4 | – | – | – | General hardening |  |
| [CVE-2024-44240](https://nvd.nist.gov/vuln/detail/CVE-2024-44240) | CoreText | Memory disclosure | 17.7.1, 18.1 | – | – | – | General hardening |  |
| [CVE-2024-44302](https://nvd.nist.gov/vuln/detail/CVE-2024-44302) | CoreText | Memory disclosure | 17.7.1, 18.1 | – | – | – | General hardening |  |
| [CVE-2024-54486](https://nvd.nist.gov/vuln/detail/CVE-2024-54486) | FontParser | Memory disclosure | 17.7.3, 18.2 | – | – | – | General hardening |  |
| [CVE-2025-24182](https://nvd.nist.gov/vuln/detail/CVE-2025-24182) | CoreText | Memory disclosure | 18.4 | – | – | – | General hardening |  |
| [CVE-2025-24244](https://nvd.nist.gov/vuln/detail/CVE-2025-24244) | Audio | Memory disclosure | 17.7.6, 18.4 | – | – | – | General hardening |  |
| [CVE-2025-43356](https://nvd.nist.gov/vuln/detail/CVE-2025-43356) | WebKit | Data exposure | 18.7, 26 | – | – | – | Blocked | Source |
| [CVE-2025-43400](https://nvd.nist.gov/vuln/detail/CVE-2025-43400) | FontParser | Memory corruption | 18.7.1, 26.0.1 | – | – | – | General hardening |  |
| [CVE-2026-84524](https://nvd.nist.gov/vuln/detail/CVE-2026-84524) | FontParser | Crash / denial of service | 26.7, 27 | – | – | – | General hardening |  |
| [CVE-2026-84596](https://nvd.nist.gov/vuln/detail/CVE-2026-84596) | CoreText | Memory disclosure | 27 | – | – | – | General hardening |  |
| [CVE-2026-84597](https://nvd.nist.gov/vuln/detail/CVE-2026-84597) | FontParser | Memory disclosure | 27 | – | – | – | General hardening |  |
| [CVE-2026-86970](https://nvd.nist.gov/vuln/detail/CVE-2026-86970) | FontParser | Memory disclosure | 26.7.2, 27.2 | – | – | – | General hardening |  |
| [CVE-2026-112642](https://nvd.nist.gov/vuln/detail/CVE-2026-112642) | FontParser | Memory disclosure | 26.7.2, 27.2 | – | – | – | General hardening |  |
| [CVE-2026-112656](https://nvd.nist.gov/vuln/detail/CVE-2026-112656) | CoreText | Memory disclosure | 26.7.2, 27.2 | – | – | – | General hardening |  |
| [CVE-2026-112683](https://nvd.nist.gov/vuln/detail/CVE-2026-112683) | FontParser | Memory corruption | 26.7.2, 27.2 | – | – | – | General hardening |  |
| [CVE-2026-113901](https://nvd.nist.gov/vuln/detail/CVE-2026-113901) | WebRTC | Crash / denial of service | 27.2 | – | – | – | Blocked | Feature off |
| [CVE-2026-113950](https://nvd.nist.gov/vuln/detail/CVE-2026-113950) | CoreGraphics | Memory corruption | 27.2 | – | – | – | General hardening |  |
| [CVE-2026-114026](https://nvd.nist.gov/vuln/detail/CVE-2026-114026) | FontParser | Memory disclosure | 27.2 | – | – | – | General hardening |  |
| [CVE-2026-132520](https://nvd.nist.gov/vuln/detail/CVE-2026-132520) | WebKit Storage | Memory corruption | 27.3 | – | – | General hardening | Blocked | Source |

### WebP structure check

From level 1. Tested on the iPhone: Files with malformed tables are rejected; 1696 valid files pass (on a Mac).

| CVE | Component | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|
| ⚠️ [CVE-2023-41064](https://nvd.nist.gov/vuln/detail/CVE-2023-41064) | ImageIO (BLASTPASS) | Code execution | 15.7.9, 16.6.1 | Mitigated | Mitigated | Mitigated | Mitigated | Tested |

### DNG structure check

From level 1. Tested on the iPhone: A file with the mismatch gets no preview in iMessage, a good one does.

| CVE | Component | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|
| ⚠️ [CVE-2025-43300](https://nvd.nist.gov/vuln/detail/CVE-2025-43300) | ImageIO | Memory corruption | 15.8.5, 16.7.12, 17.7.10, 18.6.2 | Mitigated | Mitigated | Mitigated | Mitigated | Tested |

### No automatic previews of passes in iMessage

From level 1. Tested on the iPhone: A received pass is not sent to BlastDoor automatically; without Hisn it is. Photos, movies and contacts still get previews.

| CVE | Component | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|
| ⚠️ [CVE-2023-41061](https://nvd.nist.gov/vuln/detail/CVE-2023-41061) | Wallet (BLASTPASS) | Code execution | 16.6.1 | Mitigated | Mitigated | Mitigated | Mitigated | Advisory |

### No PDF images in web pages

From level 1. Tested on the iPhone: `<img src=file.pdf>` fails; opening a PDF still works.

| CVE | Component | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|
| [CVE-2026-112610](https://nvd.nist.gov/vuln/detail/CVE-2026-112610) | CoreGraphics | Memory corruption | 26.7.2, 27.2 | Mitigated | Mitigated | Mitigated | Mitigated | Advisory |
| [CVE-2026-112611](https://nvd.nist.gov/vuln/detail/CVE-2026-112611) | CoreGraphics | Memory corruption | 26.7.2, 27.2 | Mitigated | Mitigated | Mitigated | Mitigated | Advisory |

### Common image formats only (up to iOS 17.1)

From level 1. Tested on the iPhone: 13 formats instead of 56 (web pages at levels 1 and 2 also keep JPEG 2000). The list is set in web pages, Messages, Mail, WhatsApp, Telegram and Signal; Signal and Mail were not installed on the test device.

| CVE | Component | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|
| [CVE-2026-84627](https://nvd.nist.gov/vuln/detail/CVE-2026-84627) | RawCamera | Memory corruption | 26.7.2, 27 | Mitigated | Mitigated | Mitigated | Mitigated | Advisory |

### Restoring from a computer blocked

From level 2. Tested on the iPhone: Apple's backup service rejects the request before it reads anything. No restore was started.

| CVE | Component | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|
| [CVE-2024-44252](https://nvd.nist.gov/vuln/detail/CVE-2024-44252) | MobileBackup | File system access | 17.7.1, 18.1 | – | Mitigated | Mitigated | Mitigated | Advisory |
| [CVE-2024-44258](https://nvd.nist.gov/vuln/detail/CVE-2024-44258) | Managed Configuration | File system access | 17.7.1, 18.1 | – | Mitigated | Mitigated | Mitigated | Advisory |
| [CVE-2024-54525](https://nvd.nist.gov/vuln/detail/CVE-2024-54525) | MobileBackup | File system access | 18.2 | – | Mitigated | Mitigated | Mitigated | Advisory |
| [CVE-2025-24104](https://nvd.nist.gov/vuln/detail/CVE-2025-24104) | Managed Configuration | File system access | 17.7.4, 18.3 | – | Mitigated | Mitigated | Mitigated | Advisory |
| [CVE-2025-43537](https://nvd.nist.gov/vuln/detail/CVE-2025-43537) | Books | File system access | 18.7.5, 26.2 | – | Mitigated | Mitigated | Mitigated | Advisory |

### 3D model previews blocked

From level 2. Tested on the iPhone: Quick Look's two extensions for 3D files return "not supported" before the file is opened.

| CVE | Component | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|
| [CVE-2021-30910](https://nvd.nist.gov/vuln/detail/CVE-2021-30910) | Model I/O | Data exposure | 15.1 | – | General hardening | General hardening | General hardening |  |
| [CVE-2021-30911](https://nvd.nist.gov/vuln/detail/CVE-2021-30911) | Model I/O | Memory disclosure | 15.1 | – | General hardening | General hardening | General hardening |  |
| [CVE-2021-30929](https://nvd.nist.gov/vuln/detail/CVE-2021-30929) | Model I/O | Memory disclosure | 15.2 | – | General hardening | General hardening | General hardening |  |
| [CVE-2021-30940](https://nvd.nist.gov/vuln/detail/CVE-2021-30940) | Model I/O | Memory disclosure | 15.2 | – | General hardening | General hardening | General hardening |  |
| [CVE-2021-30941](https://nvd.nist.gov/vuln/detail/CVE-2021-30941) | Model I/O | Memory disclosure | 15.2 | – | General hardening | General hardening | General hardening |  |
| [CVE-2021-30971](https://nvd.nist.gov/vuln/detail/CVE-2021-30971) | Model I/O | Code execution | 15.2 | – | General hardening | General hardening | General hardening |  |
| [CVE-2021-30973](https://nvd.nist.gov/vuln/detail/CVE-2021-30973) | Model I/O | Data exposure | 15.2 | – | General hardening | General hardening | General hardening |  |
| [CVE-2021-30979](https://nvd.nist.gov/vuln/detail/CVE-2021-30979) | Model I/O | Code execution | 15.2 | – | General hardening | General hardening | General hardening |  |
| [CVE-2021-31009](https://nvd.nist.gov/vuln/detail/CVE-2021-31009) | Model I/O | Other | 15.2 | – | General hardening | General hardening | General hardening |  |
| [CVE-2022-22579](https://nvd.nist.gov/vuln/detail/CVE-2022-22579) | Model I/O | Code execution | 15.3 | – | General hardening | General hardening | General hardening |  |
| [CVE-2022-42810](https://nvd.nist.gov/vuln/detail/CVE-2022-42810) | Model I/O | Memory disclosure | 15.7.1, 16.1 | – | General hardening | General hardening | General hardening |  |
| [CVE-2023-5841](https://nvd.nist.gov/vuln/detail/CVE-2023-5841) | Model I/O | Crash / denial of service | 18 | – | General hardening | General hardening | General hardening |  |
| [CVE-2023-27949](https://nvd.nist.gov/vuln/detail/CVE-2023-27949) | Model I/O | Code execution | 15.7.4 | – | General hardening | General hardening | General hardening |  |
| [CVE-2023-27950](https://nvd.nist.gov/vuln/detail/CVE-2023-27950) | Model I/O | Memory disclosure | 15.7.4 | – | General hardening | General hardening | General hardening |  |
| [CVE-2023-32368](https://nvd.nist.gov/vuln/detail/CVE-2023-32368) | Model I/O | Memory disclosure | 16.5 | – | General hardening | General hardening | General hardening |  |
| [CVE-2024-44126](https://nvd.nist.gov/vuln/detail/CVE-2024-44126) | ARKit | Memory corruption | 17.7, 18 | – | General hardening | General hardening | General hardening |  |
| [CVE-2025-24127](https://nvd.nist.gov/vuln/detail/CVE-2025-24127) | ARKit | Crash / denial of service | 17.7.4, 18.3 | – | General hardening | General hardening | General hardening |  |
| [CVE-2025-31281](https://nvd.nist.gov/vuln/detail/CVE-2025-31281) | Model I/O | Crash / denial of service | 18.6 | – | General hardening | General hardening | General hardening |  |
| [CVE-2025-43221](https://nvd.nist.gov/vuln/detail/CVE-2025-43221) | Model I/O | Memory corruption | 18.6 | – | General hardening | General hardening | General hardening |  |
| [CVE-2025-43224](https://nvd.nist.gov/vuln/detail/CVE-2025-43224) | Model I/O | Memory corruption | 18.6 | – | General hardening | General hardening | General hardening |  |
| [CVE-2025-43383](https://nvd.nist.gov/vuln/detail/CVE-2025-43383) | Model I/O | Memory corruption | 18.7.2, 26.1 | – | General hardening | General hardening | General hardening |  |
| [CVE-2025-43384](https://nvd.nist.gov/vuln/detail/CVE-2025-43384) | Model I/O | Memory corruption | 18.7.2, 26.1 | – | General hardening | General hardening | General hardening |  |
| [CVE-2025-43385](https://nvd.nist.gov/vuln/detail/CVE-2025-43385) | Model I/O | Memory corruption | 18.7.2, 26.1 | – | General hardening | General hardening | General hardening |  |
| [CVE-2025-43386](https://nvd.nist.gov/vuln/detail/CVE-2025-43386) | Model I/O | Memory corruption | 18.7.2, 26.1 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-20616](https://nvd.nist.gov/vuln/detail/CVE-2026-20616) | Model I/O | Crash / denial of service | 18.7.5 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-28940](https://nvd.nist.gov/vuln/detail/CVE-2026-28940) | Model I/O | Memory corruption | 18.7.9, 26.5 | – | Mitigated | Mitigated | Mitigated | Advisory |
| [CVE-2026-28941](https://nvd.nist.gov/vuln/detail/CVE-2026-28941) | Model I/O | Crash / denial of service | 18.7.9 | – | Mitigated | Mitigated | Mitigated | Advisory |
| [CVE-2026-28966](https://nvd.nist.gov/vuln/detail/CVE-2026-28966) | RealityKit | Crash / denial of service | 26.7, 27 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-43729](https://nvd.nist.gov/vuln/detail/CVE-2026-43729) | Model I/O | Memory corruption | 18.7.10, 26.6 | – | Mitigated | Mitigated | Mitigated | Advisory |
| [CVE-2026-43733](https://nvd.nist.gov/vuln/detail/CVE-2026-43733) | Model I/O | Memory corruption | 18.7.10, 26.6 | – | Mitigated | Mitigated | Mitigated | Advisory |
| [CVE-2026-64722](https://nvd.nist.gov/vuln/detail/CVE-2026-64722) | Model I/O | Memory disclosure | 18.7.10, 26.6 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-64768](https://nvd.nist.gov/vuln/detail/CVE-2026-64768) | Model I/O | Crash / denial of service | 18.7.10, 26.6 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-64769](https://nvd.nist.gov/vuln/detail/CVE-2026-64769) | Model I/O | Memory corruption | 18.7.10, 26.6 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-64770](https://nvd.nist.gov/vuln/detail/CVE-2026-64770) | Model I/O | Memory corruption | 18.7.10, 26.6 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-64771](https://nvd.nist.gov/vuln/detail/CVE-2026-64771) | Model I/O | Memory corruption | 18.7.10, 26.6 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-64772](https://nvd.nist.gov/vuln/detail/CVE-2026-64772) | Model I/O | Memory corruption | 18.7.10, 26.6 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-64774](https://nvd.nist.gov/vuln/detail/CVE-2026-64774) | Model I/O | Memory corruption | 18.7.10, 26.6 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-84497](https://nvd.nist.gov/vuln/detail/CVE-2026-84497) | Model I/O | Crash / denial of service | 26.7, 27 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-84532](https://nvd.nist.gov/vuln/detail/CVE-2026-84532) | RealityKit | Crash / denial of service | 26.7, 27 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-112413](https://nvd.nist.gov/vuln/detail/CVE-2026-112413) | Model I/O | Crash / denial of service | 26.7.2, 27.2 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-112449](https://nvd.nist.gov/vuln/detail/CVE-2026-112449) | Model I/O | Memory corruption | 26.7.2, 27.2 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-112461](https://nvd.nist.gov/vuln/detail/CVE-2026-112461) | Model I/O | Memory corruption | 26.7.2, 27.2 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-112485](https://nvd.nist.gov/vuln/detail/CVE-2026-112485) | Model I/O | Memory corruption | 27.2 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-112486](https://nvd.nist.gov/vuln/detail/CVE-2026-112486) | Model I/O | Crash / denial of service | 26.7.2, 27.2 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-112491](https://nvd.nist.gov/vuln/detail/CVE-2026-112491) | RealityKit | Crash / denial of service | 26.7.2, 27.2 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-112565](https://nvd.nist.gov/vuln/detail/CVE-2026-112565) | Model I/O | Memory corruption | 26.7, 27.2 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-113893](https://nvd.nist.gov/vuln/detail/CVE-2026-113893) | Model I/O | Crash / denial of service | 26.7.4, 27.3 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-113953](https://nvd.nist.gov/vuln/detail/CVE-2026-113953) | Model I/O | Crash / denial of service | 27.2 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-113959](https://nvd.nist.gov/vuln/detail/CVE-2026-113959) | Model I/O | Memory corruption | 27.3 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-113962](https://nvd.nist.gov/vuln/detail/CVE-2026-113962) | RealityKit | Memory corruption | 27.3 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-113999](https://nvd.nist.gov/vuln/detail/CVE-2026-113999) | Model I/O | Crash / denial of service | 27.3 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-132305](https://nvd.nist.gov/vuln/detail/CVE-2026-132305) | RealityKit | Other | 27.3 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-132313](https://nvd.nist.gov/vuln/detail/CVE-2026-132313) | Model I/O | Memory corruption | 26.7.4, 27.3 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-132314](https://nvd.nist.gov/vuln/detail/CVE-2026-132314) | Model I/O | Crash / denial of service | 26.7.4, 27.3 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-132323](https://nvd.nist.gov/vuln/detail/CVE-2026-132323) | Model I/O | Memory corruption | 26.7.4, 27.3 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-132330](https://nvd.nist.gov/vuln/detail/CVE-2026-132330) | Model I/O | Crash / denial of service | 26.7.4, 27.3 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-132436](https://nvd.nist.gov/vuln/detail/CVE-2026-132436) | Model I/O | Code execution | 26.7.4, 27.3 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-132551](https://nvd.nist.gov/vuln/detail/CVE-2026-132551) | Model I/O | Crash / denial of service | 26.7.4, 27.3 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-132552](https://nvd.nist.gov/vuln/detail/CVE-2026-132552) | Model I/O | Crash / denial of service | 26.7.4, 27.3 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-145430](https://nvd.nist.gov/vuln/detail/CVE-2026-145430) | Model I/O | Crash / denial of service | 27.3 | – | General hardening | General hardening | General hardening |  |

### No Siri, Today View or Search on the Lock Screen

From level 4. Tested on the iPhone: Apple's own two settings are off, the same as turning them off in Settings.

| CVE | Component | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|
| [CVE-2021-30875](https://nvd.nist.gov/vuln/detail/CVE-2021-30875) | Siri | Lock screen / physical access | 15.1 | – | – | – | General hardening |  |
| [CVE-2022-22599](https://nvd.nist.gov/vuln/detail/CVE-2022-22599) | Siri | Lock screen / physical access | 15.4 | – | – | – | Mitigated | Advisory |
| [CVE-2022-32870](https://nvd.nist.gov/vuln/detail/CVE-2022-32870) | Siri | Lock screen / physical access | 16 | – | – | – | Mitigated | Advisory |
| [CVE-2022-32871](https://nvd.nist.gov/vuln/detail/CVE-2022-32871) | Siri | Lock screen / physical access | 16 | – | – | – | Mitigated | Advisory |
| [CVE-2023-32394](https://nvd.nist.gov/vuln/detail/CVE-2023-32394) | Siri | Lock screen / physical access | 16.5 | – | – | – | General hardening |  |
| [CVE-2023-41982](https://nvd.nist.gov/vuln/detail/CVE-2023-41982) | Siri | Lock screen / physical access | 16.7.2, 17.1 | – | – | – | Mitigated | Advisory |
| [CVE-2023-41988](https://nvd.nist.gov/vuln/detail/CVE-2023-41988) | Siri | Lock screen / physical access | 17.1 | – | – | – | Mitigated | Advisory |
| [CVE-2023-41997](https://nvd.nist.gov/vuln/detail/CVE-2023-41997) | Siri | Lock screen / physical access | 16.7.2, 17.1 | – | – | – | Mitigated | Advisory |
| [CVE-2023-42897](https://nvd.nist.gov/vuln/detail/CVE-2023-42897) | Siri | Lock screen / physical access | 17.2 | – | – | – | Mitigated | Advisory |
| [CVE-2024-23289](https://nvd.nist.gov/vuln/detail/CVE-2024-23289) | Siri | Lock screen / physical access | 16.7.6, 17.4 | – | – | – | Mitigated | Advisory |
| [CVE-2024-23293](https://nvd.nist.gov/vuln/detail/CVE-2024-23293) | Siri | Lock screen / physical access | 17.4 | – | – | – | Mitigated | Advisory |
| [CVE-2024-27819](https://nvd.nist.gov/vuln/detail/CVE-2024-27819) | Siri | Lock screen / physical access | 17.5 | – | – | – | General hardening |  |
| [CVE-2024-40813](https://nvd.nist.gov/vuln/detail/CVE-2024-40813) | Phone | Lock screen / physical access | 17.6 | – | – | – | Mitigated | Advisory |
| [CVE-2024-40818](https://nvd.nist.gov/vuln/detail/CVE-2024-40818) | Siri | Lock screen / physical access | 16.7.9, 17.6 | – | – | – | Mitigated | Advisory |
| [CVE-2024-40822](https://nvd.nist.gov/vuln/detail/CVE-2024-40822) | Siri | Lock screen / physical access | 16.7.9, 17.6 | – | – | – | General hardening |  |
| [CVE-2024-40840](https://nvd.nist.gov/vuln/detail/CVE-2024-40840) | Accessibility | Lock screen / physical access | 18 | – | – | – | Mitigated | Advisory |
| [CVE-2024-40851](https://nvd.nist.gov/vuln/detail/CVE-2024-40851) | Siri | Lock screen / physical access | 18.1 | – | – | – | General hardening |  |
| [CVE-2024-40853](https://nvd.nist.gov/vuln/detail/CVE-2024-40853) | Siri | Other | 18 | – | – | – | Mitigated | Advisory |
| [CVE-2024-44139](https://nvd.nist.gov/vuln/detail/CVE-2024-44139) | Siri | Lock screen / physical access | 18 | – | – | – | General hardening |  |
| [CVE-2024-44179](https://nvd.nist.gov/vuln/detail/CVE-2024-44179) | Siri | Lock screen / physical access | 17.7, 18 | – | – | – | General hardening |  |
| [CVE-2024-44180](https://nvd.nist.gov/vuln/detail/CVE-2024-44180) | Siri | Lock screen / physical access | 18 | – | – | – | General hardening |  |
| [CVE-2024-44235](https://nvd.nist.gov/vuln/detail/CVE-2024-44235) | Spotlight | Lock screen / physical access | 18.1 | – | – | – | General hardening |  |
| [CVE-2024-44251](https://nvd.nist.gov/vuln/detail/CVE-2024-44251) | Spotlight | Lock screen / physical access | 18.1 | – | – | – | General hardening |  |
| [CVE-2024-54470](https://nvd.nist.gov/vuln/detail/CVE-2024-54470) | Siri | Lock screen / physical access | 17.7.1, 18.1 | – | – | – | General hardening |  |
| [CVE-2025-24198](https://nvd.nist.gov/vuln/detail/CVE-2025-24198) | Siri | Lock screen / physical access | 17.7.6, 18.4 | – | – | – | Mitigated | Advisory |
| [CVE-2025-30436](https://nvd.nist.gov/vuln/detail/CVE-2025-30436) | Siri | Other | 18.4 | – | – | – | Mitigated | Advisory |
| [CVE-2025-43418](https://nvd.nist.gov/vuln/detail/CVE-2025-43418) | Spotlight | Lock screen / physical access | 18.7.2, 26.1 | – | – | – | General hardening |  |
| [CVE-2026-28856](https://nvd.nist.gov/vuln/detail/CVE-2026-28856) | Siri | Lock screen / physical access | 26.4 | – | – | – | General hardening |  |
| [CVE-2026-84614](https://nvd.nist.gov/vuln/detail/CVE-2026-84614) | Siri | Lock screen / physical access | 26.7.2, 27 | – | – | – | General hardening |  |

### JIT off: bugs in JIT code only

From level 3. Tested on the iPhone: The web process has no RWX memory, so no JIT runs. Each of these bugs is in code that only a JIT runs or creates; the interpreter used instead does not have it.

| CVE | Component | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|
| [CVE-2024-27808](https://nvd.nist.gov/vuln/detail/CVE-2024-27808) | WebKit | Code execution | 17.5 | – | – | Blocked | Blocked | Feature off |
| [CVE-2025-24264](https://nvd.nist.gov/vuln/detail/CVE-2025-24264) | WebKit | Crash / denial of service | 17.7.6, 18.4 | – | – | Blocked | Blocked | Feature off |
| [CVE-2025-30427](https://nvd.nist.gov/vuln/detail/CVE-2025-30427) | WebKit | Crash / denial of service | 17.7.6, 18.4 | – | – | Blocked | Blocked | Feature off |
| [CVE-2025-43265](https://nvd.nist.gov/vuln/detail/CVE-2025-43265) | WebKit | Data exposure | 18.6 | – | – | Blocked | Blocked | Source |
| [CVE-2025-43536](https://nvd.nist.gov/vuln/detail/CVE-2025-43536) | WebKit | Crash / denial of service | 18.7.3, 26.2 | – | – | Blocked | Blocked | Feature off |
| [CVE-2026-43740](https://nvd.nist.gov/vuln/detail/CVE-2026-43740) | WebKit | Memory disclosure | 26.5.2 | – | – | Blocked | Blocked | Source |
| [CVE-2026-65340](https://nvd.nist.gov/vuln/detail/CVE-2026-65340) | WebKit | Crash / denial of service | 18.7.10, 26.6.1 | – | – | Blocked | Blocked | Source |
| [CVE-2026-132406](https://nvd.nist.gov/vuln/detail/CVE-2026-132406) | WebKit | Memory corruption | 27.3 | – | – | Blocked | Blocked | Feature off |

### No JIT and no RWX memory

From level 3. Tested on the iPhone: The web process has no RWX memory. Exploits commonly use it, but that shows nothing about a particular bug: unless there is evidence about the CVE, this counts only as general hardening.

| CVE | Component | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|
| ⚠️ [CVE-2021-30952](https://nvd.nist.gov/vuln/detail/CVE-2021-30952) | WebKit | Code execution | 15.2 | Detection Only | Detection Only | General hardening | General hardening |  |
| ⚠️ [CVE-2022-32893](https://nvd.nist.gov/vuln/detail/CVE-2022-32893) | WebKit | Code execution | 15.6.1 | – | – | General hardening | General hardening |  |
| ⚠️ [CVE-2023-28205](https://nvd.nist.gov/vuln/detail/CVE-2023-28205) | WebKit | Code execution | 15.7.5, 16.4.1 | – | – | General hardening | General hardening |  |
| ⚠️ [CVE-2023-43000](https://nvd.nist.gov/vuln/detail/CVE-2023-43000) | WebKit | Memory corruption | 15.8.7, 16.6 | Detection Only | Detection Only | General hardening | General hardening |  |
| ⚠️ [CVE-2024-27834](https://nvd.nist.gov/vuln/detail/CVE-2024-27834) | WebKit | Security check bypass | 16.7.8, 17.5 | – | – | Mitigated | Mitigated | Source |
| ⚠️ [CVE-2025-31277](https://nvd.nist.gov/vuln/detail/CVE-2025-31277) | WebKit | Memory corruption | 18.6 | Detection Only | Detection Only | General hardening | General hardening |  |
| [CVE-2021-30889](https://nvd.nist.gov/vuln/detail/CVE-2021-30889) | WebKit | Code execution | 15.1 | – | – | General hardening | General hardening |  |
| [CVE-2021-30934](https://nvd.nist.gov/vuln/detail/CVE-2021-30934) | WebKit | Code execution | 15.2 | – | – | General hardening | General hardening |  |
| [CVE-2021-30936](https://nvd.nist.gov/vuln/detail/CVE-2021-30936) | WebKit | Code execution | 15.2 | – | – | General hardening | General hardening |  |
| [CVE-2021-30951](https://nvd.nist.gov/vuln/detail/CVE-2021-30951) | WebKit | Code execution | 15.2 | – | – | General hardening | General hardening |  |
| [CVE-2021-30953](https://nvd.nist.gov/vuln/detail/CVE-2021-30953) | WebKit | Code execution | 15.2 | – | – | General hardening | General hardening |  |
| [CVE-2021-30984](https://nvd.nist.gov/vuln/detail/CVE-2021-30984) | WebKit | Code execution | 15.2 | – | – | General hardening | General hardening |  |
| [CVE-2022-22590](https://nvd.nist.gov/vuln/detail/CVE-2022-22590) | WebKit | Code execution | 15.3 | – | – | General hardening | General hardening |  |
| [CVE-2022-22624](https://nvd.nist.gov/vuln/detail/CVE-2022-22624) | WebKit | Code execution | 15.4 | – | – | General hardening | General hardening |  |
| [CVE-2022-22628](https://nvd.nist.gov/vuln/detail/CVE-2022-22628) | WebKit | Code execution | 15.4 | – | – | General hardening | General hardening |  |
| [CVE-2022-26710](https://nvd.nist.gov/vuln/detail/CVE-2022-26710) | WebKit | Code execution | 15.5 | – | – | General hardening | General hardening |  |
| [CVE-2022-32863](https://nvd.nist.gov/vuln/detail/CVE-2022-32863) | WebKit | Code execution | 15.6 | – | – | General hardening | General hardening |  |
| [CVE-2022-32885](https://nvd.nist.gov/vuln/detail/CVE-2022-32885) | WebKit | Code execution | 15.6 | – | – | General hardening | General hardening |  |
| [CVE-2022-42826](https://nvd.nist.gov/vuln/detail/CVE-2022-42826) | WebKit | Code execution | 16.1 | – | – | General hardening | General hardening |  |
| [CVE-2022-42867](https://nvd.nist.gov/vuln/detail/CVE-2022-42867) | WebKit | Code execution | 16.2 | – | – | General hardening | General hardening |  |
| [CVE-2022-46691](https://nvd.nist.gov/vuln/detail/CVE-2022-46691) | WebKit | Code execution | 15.7.2, 16.2 | – | – | General hardening | General hardening |  |
| [CVE-2022-46696](https://nvd.nist.gov/vuln/detail/CVE-2022-46696) | WebKit | Code execution | 16.2 | – | – | General hardening | General hardening |  |
| [CVE-2022-46699](https://nvd.nist.gov/vuln/detail/CVE-2022-46699) | WebKit | Code execution | 16.2 | – | – | General hardening | General hardening |  |
| [CVE-2022-46700](https://nvd.nist.gov/vuln/detail/CVE-2022-46700) | WebKit | Code execution | 15.7.2, 16.2 | – | – | General hardening | General hardening |  |
| [CVE-2023-23517](https://nvd.nist.gov/vuln/detail/CVE-2023-23517) | WebKit | Code execution | 16.3 | – | – | General hardening | General hardening |  |
| [CVE-2023-23518](https://nvd.nist.gov/vuln/detail/CVE-2023-23518) | WebKit | Code execution | 16.3 | – | – | General hardening | General hardening |  |
| [CVE-2023-28201](https://nvd.nist.gov/vuln/detail/CVE-2023-28201) | WebKit Web Inspector | Code execution | 15.7.4, 16.4 | – | – | General hardening | General hardening |  |
| [CVE-2023-32393](https://nvd.nist.gov/vuln/detail/CVE-2023-32393) | WebKit | Code execution | 16.3 | – | – | General hardening | General hardening |  |
| [CVE-2023-38600](https://nvd.nist.gov/vuln/detail/CVE-2023-38600) | WebKit | Code execution | 16.6 | – | – | General hardening | General hardening |  |
| [CVE-2023-39434](https://nvd.nist.gov/vuln/detail/CVE-2023-39434) | WebKit | Code execution | 17 | – | – | General hardening | General hardening |  |
| [CVE-2023-40414](https://nvd.nist.gov/vuln/detail/CVE-2023-40414) | WebKit | Code execution | 17 | – | – | General hardening | General hardening |  |
| [CVE-2023-41976](https://nvd.nist.gov/vuln/detail/CVE-2023-41976) | WebKit | Code execution | 16.7.2, 17.1 | – | – | General hardening | General hardening |  |
| [CVE-2023-42852](https://nvd.nist.gov/vuln/detail/CVE-2023-42852) | WebKit | Code execution | 16.7.2, 17.1 | – | – | General hardening | General hardening |  |
| [CVE-2023-42866](https://nvd.nist.gov/vuln/detail/CVE-2023-42866) | WebKit | Code execution | 16.6 | – | – | General hardening | General hardening |  |
| [CVE-2023-42875](https://nvd.nist.gov/vuln/detail/CVE-2023-42875) | WebKit | Code execution | 17 | – | – | General hardening | General hardening |  |
| [CVE-2023-42950](https://nvd.nist.gov/vuln/detail/CVE-2023-42950) | WebKit | Code execution | 17.2 | – | – | General hardening | General hardening |  |
| [CVE-2023-42970](https://nvd.nist.gov/vuln/detail/CVE-2023-42970) | WebKit | Code execution | 17 | – | – | General hardening | General hardening |  |
| [CVE-2024-23213](https://nvd.nist.gov/vuln/detail/CVE-2024-23213) | WebKit | Code execution | 16.7.5, 17.3 | – | – | General hardening | General hardening |  |
| [CVE-2024-27820](https://nvd.nist.gov/vuln/detail/CVE-2024-27820) | WebKit Web Inspector | Code execution | 16.7.8, 17.5 | – | – | General hardening | General hardening |  |
| [CVE-2024-27856](https://nvd.nist.gov/vuln/detail/CVE-2024-27856) | WebKit | Code execution | 16.7.8, 17.5 | – | – | General hardening | General hardening |  |
| [CVE-2024-54534](https://nvd.nist.gov/vuln/detail/CVE-2024-54534) | WebKit | Memory corruption | 17.7.6, 18.2 | – | – | General hardening | General hardening |  |
| [CVE-2025-24223](https://nvd.nist.gov/vuln/detail/CVE-2025-24223) | WebKit | Memory corruption | 18.5 | – | – | General hardening | General hardening |  |
| [CVE-2025-31223](https://nvd.nist.gov/vuln/detail/CVE-2025-31223) | WebKit | Memory corruption | 18.5 | – | – | General hardening | General hardening |  |
| [CVE-2025-31238](https://nvd.nist.gov/vuln/detail/CVE-2025-31238) | WebKit | Memory corruption | 18.5 | – | – | General hardening | General hardening |  |
| [CVE-2025-31273](https://nvd.nist.gov/vuln/detail/CVE-2025-31273) | WebKit | Memory corruption | 18.6 | – | – | General hardening | General hardening |  |
| [CVE-2025-43433](https://nvd.nist.gov/vuln/detail/CVE-2025-43433) | WebKit | Memory corruption | 18.7.2, 26.1 | – | – | General hardening | General hardening |  |
| [CVE-2026-43705](https://nvd.nist.gov/vuln/detail/CVE-2026-43705) | WebKit | Memory corruption | 18.7.10, 26.5.2 | – | – | General hardening | General hardening |  |
| [CVE-2026-43715](https://nvd.nist.gov/vuln/detail/CVE-2026-43715) | WebKit | Memory corruption | 26.7 | – | – | General hardening | General hardening |  |
| [CVE-2026-65341](https://nvd.nist.gov/vuln/detail/CVE-2026-65341) | WebKit | Memory corruption | 18.7.10, 26.6.1 | – | – | General hardening | General hardening |  |
| [CVE-2026-112626](https://nvd.nist.gov/vuln/detail/CVE-2026-112626) | WebKit JavaScript Bindings | Code execution | 26.7.2, 27.2 | – | – | General hardening | General hardening |  |
| [CVE-2026-112637](https://nvd.nist.gov/vuln/detail/CVE-2026-112637) | WebKit Canvas | Code execution | 27.2 | – | – | General hardening | General hardening |  |
| [CVE-2026-112640](https://nvd.nist.gov/vuln/detail/CVE-2026-112640) | WebKit | Memory corruption | 26.7.2, 27.2 | – | – | General hardening | General hardening |  |
| [CVE-2026-112651](https://nvd.nist.gov/vuln/detail/CVE-2026-112651) | WebKit | Code execution | 26.7.2, 27.2 | – | – | General hardening | General hardening |  |
| [CVE-2026-112655](https://nvd.nist.gov/vuln/detail/CVE-2026-112655) | WebKit | Code execution | 26.7.2, 27.2 | – | – | General hardening | General hardening |  |
| [CVE-2026-112697](https://nvd.nist.gov/vuln/detail/CVE-2026-112697) | WebKit | Code execution | 26.7.2, 27.2 | – | – | General hardening | General hardening |  |
| [CVE-2026-113949](https://nvd.nist.gov/vuln/detail/CVE-2026-113949) | WebKit | Memory corruption | 26.7.2, 27.2 | – | – | General hardening | General hardening |  |
| [CVE-2026-132415](https://nvd.nist.gov/vuln/detail/CVE-2026-132415) | WebKit | Memory corruption | 27.3 | – | – | General hardening | General hardening |  |
| [CVE-2026-132509](https://nvd.nist.gov/vuln/detail/CVE-2026-132509) | WebKit | Memory corruption | 27.3 | – | – | General hardening | General hardening |  |
| [CVE-2026-132512](https://nvd.nist.gov/vuln/detail/CVE-2026-132512) | WebKit | Memory corruption | 27.3 | – | – | General hardening | General hardening |  |
| [CVE-2026-132515](https://nvd.nist.gov/vuln/detail/CVE-2026-132515) | WebKit | Memory corruption | 27.3 | – | – | General hardening | General hardening |  |
| [CVE-2026-132517](https://nvd.nist.gov/vuln/detail/CVE-2026-132517) | WebKit | Memory corruption | 27.3 | – | – | General hardening | General hardening |  |
| [CVE-2026-132521](https://nvd.nist.gov/vuln/detail/CVE-2026-132521) | WebKit Storage | Memory corruption | 27.3 | – | – | General hardening | General hardening |  |
| [CVE-2026-145377](https://nvd.nist.gov/vuln/detail/CVE-2026-145377) | WebKit | Memory corruption | 27.3 | – | – | General hardening | General hardening |  |
| [CVE-2026-145409](https://nvd.nist.gov/vuln/detail/CVE-2026-145409) | WebKit | Memory corruption | 26.7.4, 27.3 | – | – | General hardening | General hardening |  |
| [CVE-2026-145410](https://nvd.nist.gov/vuln/detail/CVE-2026-145410) | WebKit | Memory corruption | 26.7.4, 27.3 | – | – | General hardening | General hardening |  |

### Traces only (`hisnctl scan`)

From level 1. Not tested on a device with planted traces; the search for file paths and file hashes is tested on a Mac. Published domains and text markers are not searched.

| CVE | Component | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|
| ⚠️ [CVE-2023-32409](https://nvd.nist.gov/vuln/detail/CVE-2023-32409) | WebKit | Web sandbox escape | 15.7.8, 16.5 | Detection Only | Detection Only | Detection Only | Detection Only |  |
| ⚠️ [CVE-2023-32434](https://nvd.nist.gov/vuln/detail/CVE-2023-32434) | Kernel | Kernel code execution | 15.8, 16.5.1 | Detection Only | Detection Only | Detection Only | Detection Only |  |
| ⚠️ [CVE-2023-38606](https://nvd.nist.gov/vuln/detail/CVE-2023-38606) | Kernel | Kernel memory access | 15.7.8, 16.6 | Detection Only | Detection Only | Detection Only | Detection Only |  |
| ⚠️ [CVE-2023-41974](https://nvd.nist.gov/vuln/detail/CVE-2023-41974) | Kernel | Kernel code execution | 15.8.7, 17 | Detection Only | Detection Only | Detection Only | Detection Only |  |
| ⚠️ [CVE-2024-23225](https://nvd.nist.gov/vuln/detail/CVE-2024-23225) | Kernel | Kernel memory access | 16.7.6, 17.4 | Detection Only | Detection Only | Detection Only | Detection Only |  |
| ⚠️ [CVE-2024-23296](https://nvd.nist.gov/vuln/detail/CVE-2024-23296) | RTKit | Kernel memory access | 16.7.8, 17.4 | Detection Only | Detection Only | Detection Only | Detection Only |  |
| ⚠️ [CVE-2025-43510](https://nvd.nist.gov/vuln/detail/CVE-2025-43510) | Kernel | Other | 18.7.2, 26.1 | Detection Only | Detection Only | Detection Only | Detection Only |  |
| ⚠️ [CVE-2025-43520](https://nvd.nist.gov/vuln/detail/CVE-2025-43520) | Kernel | Kernel memory access | 18.7.2, 26.1 | Detection Only | Detection Only | Detection Only | Detection Only |  |
| ⚠️ [CVE-2026-20700](https://nvd.nist.gov/vuln/detail/CVE-2026-20700) | dyld | Code execution | 26.3 | Detection Only | Detection Only | Detection Only | Detection Only |  |

## Exploited in the wild and not covered on iOS 16.5

Only an iOS update fixes these. General hardening, where there is some, is not counted.

| CVE | Component | Impact | Fixed in iOS |
|---|---|---|---|
| ⚠️ [CVE-2023-32434](https://nvd.nist.gov/vuln/detail/CVE-2023-32434) | Kernel | Kernel code execution | 15.8, 16.5.1 |
| ⚠️ [CVE-2023-38606](https://nvd.nist.gov/vuln/detail/CVE-2023-38606) | Kernel | Kernel memory access | 15.7.8, 16.6 |
| ⚠️ [CVE-2023-41974](https://nvd.nist.gov/vuln/detail/CVE-2023-41974) | Kernel | Kernel code execution | 15.8.7, 17 |
| ⚠️ [CVE-2023-41991](https://nvd.nist.gov/vuln/detail/CVE-2023-41991) | Security | Security check bypass | 16.7, 17.0.1 |
| ⚠️ [CVE-2023-41992](https://nvd.nist.gov/vuln/detail/CVE-2023-41992) | Kernel | Privilege escalation | 16.7, 17.0.1 |
| ⚠️ [CVE-2023-42824](https://nvd.nist.gov/vuln/detail/CVE-2023-42824) | Kernel | Privilege escalation | 16.7.1, 17.0.3 |
| ⚠️ [CVE-2023-42916](https://nvd.nist.gov/vuln/detail/CVE-2023-42916) | WebKit | Data exposure | 15.8.1, 16.7.3, 17.1.2 |
| ⚠️ [CVE-2023-43000](https://nvd.nist.gov/vuln/detail/CVE-2023-43000) | WebKit | Memory corruption | 15.8.7, 16.6 |
| ⚠️ [CVE-2024-23225](https://nvd.nist.gov/vuln/detail/CVE-2024-23225) | Kernel | Kernel memory access | 16.7.6, 17.4 |
| ⚠️ [CVE-2024-23296](https://nvd.nist.gov/vuln/detail/CVE-2024-23296) | RTKit | Kernel memory access | 16.7.8, 17.4 |
| ⚠️ [CVE-2024-44309](https://nvd.nist.gov/vuln/detail/CVE-2024-44309) | WebKit | Cross-origin / script injection | 17.7.2, 18.1.1 |
| ⚠️ [CVE-2025-24085](https://nvd.nist.gov/vuln/detail/CVE-2025-24085) | CoreMedia | Privilege escalation | 17.7.6, 18.3 |
| ⚠️ [CVE-2025-24201](https://nvd.nist.gov/vuln/detail/CVE-2025-24201) | WebKit | Web sandbox escape | 15.8.4, 16.7.11, 17.7.6, 18.3.2 |
| ⚠️ [CVE-2025-31201](https://nvd.nist.gov/vuln/detail/CVE-2025-31201) | RPAC | Security check bypass | 18.4.1 |
| ⚠️ [CVE-2025-43510](https://nvd.nist.gov/vuln/detail/CVE-2025-43510) | Kernel | Other | 18.7.2, 26.1 |
| ⚠️ [CVE-2025-43520](https://nvd.nist.gov/vuln/detail/CVE-2025-43520) | Kernel | Kernel memory access | 18.7.2, 26.1 |
| ⚠️ [CVE-2026-20700](https://nvd.nist.gov/vuln/detail/CVE-2026-20700) | dyld | Code execution | 26.3 |

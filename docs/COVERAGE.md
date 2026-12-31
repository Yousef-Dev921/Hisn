[Hisn](../README.md) · **CVE list** · [Supported versions](VERSIONS.md) · [Design](DESIGN.md) · [Testing](TESTING.md) · [Adding a patch](ADDING_A_FIX.md) · [CVE database](../db/README.md)

# CVE coverage

Generated from [`db/hisn-db.json`](../db/hisn-db.json) (2026-12-25) with `db/tools/make_coverage.py`. Do not edit manually.

The database has 2205 CVEs from 125 Apple security advisories. Hisn covers 188 of them on at least one supported iOS version and level: 149 are blocked or patched, 39 are mitigated. For 132 more there is only general hardening, which is not counted: nothing shows that it affects them. For 9 more, only published traces can be detected. All others need an iOS update. [NOT_COVERED.md](NOT_COVERED.md) lists the 2009 CVEs that are not covered and that a supported version has no fix for.

| Status | Meaning |
|---|---|
| Blocked | The vulnerable code cannot be reached through the attack path that Hisn covers, or malformed data is rejected before it gets there |
| Patched | Hisn corrects the bug itself, in the memory of the programs that load the patch. Programs that do not load it stay vulnerable |
| Mitigated | Harder to attack, not fixed. Hisn closes one way to the bug, or removes something that an attack on it needs, and something known about this CVE shows that this matters. An attack may still work |
| General hardening | Hisn has turned off a feature or a compiler, but nothing shows that this makes any difference for this bug. It does not count: treat the CVE as open |
| Detection Only | No protection. `hisnctl scan` looks for published traces of the exploit chains that used the CVE |
| – | Not covered at this level |
| ⚠️ | Exploited in the wild according to Apple, CISA or the published reports on Coruna, DarkSword and Triangulation |

| Evidence | Meaning |
|---|---|
| Tested | The bug was reproduced on an iPhone 14 with iOS 16.5 without Hisn, and Hisn stopped it there. No real attack was used |
| Feature off | iOS 16.5 is affected, and the feature with the vulnerable code was not available when tested on that iPhone. That the bug is in this feature comes from Apple's advisory and, where one is recorded, the fix commit |
| Patch active | iOS 16.5 is affected, and the patch was active on that iPhone. What else was tried is written above the table. The bug itself was not triggered |
| Source | This CVE was not tested on a device. Based on Apple's advisory and WebKit's public fix commit |
| Advisory | This CVE was not tested on a device. Based on Apple's advisory; no fix commit is recorded |

An empty cell means detection only, or only general hardening: there is no evidence that Hisn affects the bug.

No real exploit was used. For WebKit CVEs whose fix commit was found, the published source of iOS 16.5 was searched for the vulnerable code; a CVE whose code is missing or disabled in this version is not counted for it.

## Totals by iOS version

| iOS | Not fixed by Apple | Exploited in the wild | Level 1: blocked / patched / mitigated | Level 2 | Level 3 | Level 4 |
|---|---|---|---|---|---|---|
| 15.4.1 | 1997 | 55 | 49 / 2 / 12 (⚠️ 9 / 1 / 8) | 71 / 2 / 18 (⚠️ 9 / 1 / 9), 40 general | 86 / 2 / 19 (⚠️ 11 / 1 / 10), 88 general | 88 / 2 / 34 (⚠️ 12 / 1 / 10), 107 general |
| 15.8.6 | 1766 | 27 | 36 / 1 / 8 (⚠️ 4 / 0 / 4) | 56 / 1 / 14 (⚠️ 4 / 0 / 5), 38 general | 68 / 1 / 15 (⚠️ 4 / 0 / 6), 79 general | 69 / 1 / 29 (⚠️ 4 / 0 / 6), 98 general |
| 16.5 | 1642 | 38 | 42 / 1 / 14 (⚠️ 8 / 0 / 8) | 64 / 1 / 20 (⚠️ 8 / 0 / 9), 37 general | 76 / 1 / 21 (⚠️ 8 / 0 / 10), 73 general | 80 / 1 / 34 (⚠️ 9 / 0 / 11), 90 general |
| 16.6.1 | 1595 | 31 | 38 / 1 / 12 (⚠️ 6 / 0 / 6) | 59 / 1 / 18 (⚠️ 6 / 0 / 7), 37 general | 71 / 1 / 19 (⚠️ 6 / 0 / 8), 71 general | 75 / 1 / 32 (⚠️ 7 / 0 / 9), 88 general |
| 17.0 | 1518 | 30 | 34 / 1 / 12 (⚠️ 6 / 0 / 6) | 61 / 1 / 18 (⚠️ 6 / 0 / 7), 37 general | 74 / 1 / 19 (⚠️ 6 / 0 / 8), 67 general | 78 / 1 / 32 (⚠️ 7 / 0 / 9), 84 general |
| 17.3.1 | 1432 | 21 | 30 / 1 / 11 (⚠️ 3 / 0 / 6) | 57 / 1 / 17 (⚠️ 3 / 0 / 7), 37 general | 73 / 1 / 18 (⚠️ 3 / 0 / 8), 63 general | 76 / 1 / 27 (⚠️ 3 / 0 / 9), 80 general |
| 18.7.1 | 990 | 9 | 30 / 1 / 7 (⚠️ 2 / 0 / 3) | 49 / 1 / 9 (⚠️ 2 / 0 / 4), 31 general | 73 / 1 / 9 (⚠️ 2 / 0 / 4), 53 general | 77 / 1 / 9 (⚠️ 2 / 0 / 4), 60 general |
| 26.0.1 | 944 | 9 | 29 / 1 / 7 (⚠️ 2 / 0 / 3) | 47 / 1 / 9 (⚠️ 2 / 0 / 4), 30 general | 71 / 1 / 9 (⚠️ 2 / 0 / 4), 52 general | 75 / 1 / 9 (⚠️ 2 / 0 / 4), 59 general |

"General" counts the CVEs with general hardening only. They are not part of the mitigated count.

A CVE counts as not fixed if the version lacks Apple's fix. Apple does not publish when a bug was introduced, so an older version may not have it. Only iOS 16.5 was tested on a device.

## What is affected and how Hisn handles it

The CVEs that Hisn covers, the largest group first. [NOT_COVERED.md](NOT_COVERED.md) lists those that it does not cover.

Apple mostly names only "WebKit". Where a feature of it is named here, Hisn found it in the fix in WebKit's source; it is not Apple's statement. The type of bug of CVE-2025-6558 is from its public CVE record.

| Affected | What it does | CVEs | Protection (from level) |
|---|---|---|---|
| Optimizing JIT Compilers | Turn frequently used website code into very fast machine code. | 59 (⚠️ 9) | Optimizing JIT compilers off (1) |
| WebAssembly | Runs compiled code on websites at high speed, for example in games. | 32 (⚠️ 2) | WebAssembly off (3) |
| WebGL | Draws 3D graphics on websites, for example in games and maps. | 14 (⚠️ 3) | WebGL and WebGPU off (2); Patch: WebGL color space (1); Apple's Lockdown Mode for web pages (4) |
| Siri | Listens to voice requests, answers questions and controls apps. | 13 | No Siri, Today View or Search on the Lock Screen (4) |
| Web Audio | Creates and changes sound on websites, for example in games and music tools. | 9 | Web Audio off (2) |
| XSLT | Styles XML pages, for example on old websites and in some RSS feeds. | 8 (⚠️ 1) | XSLT off (1) |
| WebGPU | Lets websites use the graphics chip for 3D graphics and calculations. | 7 | WebGL and WebGPU off (2) |
| WebRTC | Makes voice and video calls possible in the browser. | 6 (⚠️ 2) | WebRTC off (4); Rarely used web features off (2) |
| Canvas | Lets websites draw graphics with scripts, on the page or in the background. | 4 | Rarely used web features off (2) |
| Regular Expressions | Let website scripts find and replace text patterns. | 4 | JIT off: bugs in JIT code only (3) |
| MobileBackup | Handles setup, backup, reset and data transfer, also with a computer. | 3 (⚠️ 1) | Restoring from a computer blocked (2); Patch: backup databases (1) |
| CoreGraphics | Draws and processes pictures, shapes, colors and PDF files. | 3 (⚠️ 1) | No PDF images in web pages (1); Patch: font rendering (1) |
| ImageIO (BLASTPASS), ImageIO, RawCamera | Opens pictures in almost every app. | 3 (⚠️ 2) | WebP structure check (1); DNG structure check (1); Common image formats only (1) |
| JavaScript Engine | Runs the scripts that make websites interactive. | 3 (⚠️ 1) | JIT off: bugs in JIT code only (3); No JIT and no RWX memory (3) |
| Accessibility | Helps people with limited vision, hearing or movement use the device. | 2 (⚠️ 1) | No Siri, Today View or Search on the Lock Screen (4); Patch: USB Restricted Mode (1) |
| Managed Configuration | Stores and applies settings of iOS and apps, such as time zone and configuration profiles. | 2 | Restoring from a computer blocked (2) |
| Camera, Microphone and Sensors | Websites can use them after you allow it. | 2 | Apple's Lockdown Mode for web pages (4) |
| Baseline JIT | Turns website scripts into machine code so that they run faster. | 2 | JIT off: bugs in JIT code only (3) |
| Rarely Used Web Features | Include messages between tabs and reports about tapped links. | 2 | Rarely used web features off (2) |
| brotli | Compresses and unpacks data, for example ZIP files and web pages. | 1 (⚠️ 1) | Patch: Brotli decompression (1) |
| Phone | Handles phone calls, FaceTime calls and the list of recent calls. | 1 | No Siri, Today View or Search on the Lock Screen (4) |
| Books | Plays music, podcasts, films and series and opens books. | 1 | Restoring from a computer blocked (2) |
| Messages | Sends and receives iMessage and text messages. | 1 (⚠️ 1) | Patch: iMessage resend (1) |
| boringssl (AirDrop) | Manages encryption, certificates and keys that protect data and connections. | 1 | Patch: TLS certificates (1) |
| Wallet (BLASTPASS) | Stores payment cards, tickets, keys and IDs. | 1 (⚠️ 1) | No automatic previews of passes in iMessage (1) |
| Animations | Move and fade elements on websites. | 1 (⚠️ 1) | Patch: WebKit animations (1) |
| Form Fields | Show text boxes, lists, suggestions and file pickers on websites. | 1 | Rarely used web features off (2) |
| History and Navigation | Open links, remember visited pages and go back and forward. | 1 (⚠️ 1) | Patch: WebKit history (1) |
| Website Storage | Keeps data of websites on the device, for example with IndexedDB. | 1 | Apple's Lockdown Mode for web pages (4) |

## Types of bugs and impacts

<details><summary>Types of bugs</summary>

| Type | Meaning |
|---|---|
| Not Published | Apple did not publish the type of bug. |
| Memory Error | Code handles memory incorrectly, and Apple does not say in which way. |
| Permission Error | iOS does not check or limit correctly what an app, website or user can access. |
| Unprotected Data | Private or internal data is not protected well enough. |
| Out-of-Bounds Write | Code writes data outside the memory area that belongs to it. |
| Use After Free | Code keeps using memory that was already released. |
| Logic Error | The code makes a wrong decision or works with a wrong state. |
| Out-of-Bounds Read | Code reads data outside the memory area that belongs to it. |
| Out-of-Bounds Access | Code reads or writes outside the memory area that belongs to it. |
| Buffer Overflow | More data is put into a memory area than it can hold. |
| Input Validation Error | Data is not checked correctly before it is used. |
| Race Condition | Two operations use the same data at the same time, so the result can be wrong. |
| File or Path Error | A file, folder or link is not handled or checked correctly. |
| Integer Overflow | A calculated number is too large or too small to store, so a wrong value is used. |
| Type Confusion | Code treats data as a different type than it really is. |
| User Interface Error | The user interface shows or handles something incorrectly. |
| Denial of Service | Certain input makes the code stop or use too much memory or time. |
| Authentication Error | The identity of a user, device or service is not checked correctly. |
| Lock Screen Error | Something can be used or seen without unlocking the device. |
| Uninitialized Memory | Code uses memory that was not cleared or filled first, so it can contain old data. |
| Cache Error | Temporarily stored data (cache) is handled incorrectly. |
| Website Isolation Error | Rules that limit what a website can load or reach are not applied correctly. |
| Null Pointer Dereference | Code uses an empty memory address, which normally causes a crash. |
| Signature Check Error | A signature, a certificate or the source of a file is not checked correctly. |
| Encryption Error | Encryption or integrity protection is missing or used incorrectly. |
| Double Free | The same memory is released twice, which can damage other data in memory. |

</details>

<details><summary>Types of impacts</summary>

| Type | Meaning |
|---|---|
| Crash or Denial of Service | An app, a service or the whole device stops working or restarts. |
| Data Exposure | Private data can be read, or the user can be identified or tracked. |
| Code Execution | Attackers can run their own code, mostly limited to the affected app or process. |
| Memory Corruption | Memory contents are damaged, which can cause a crash or help an attacker run code. |
| Kernel Code Execution | Attackers can run their own code with the highest rights, in the kernel or in a coprocessor. |
| Kernel Memory Access | Kernel memory can be read or changed, or its protection can be weakened. |
| Lock Screen or Physical Access | Someone who holds the device can see or change things that should be protected. |
| Memory Disclosure | Memory of an app or service can be read, and it may contain private data. |
| Security Check Bypass | A security check or protection of iOS can be bypassed. |
| Privilege Escalation | An app or user gets more rights on the system than allowed, for example root. |
| File Access | Files can be read, changed or deleted without permission. |
| Privacy Permission Bypass | An app gets access to something without the permission that iOS normally asks for. |
| Cross-Site Access or Script Injection | Web content can reach data or run scripts that should be blocked. |
| Sandbox Escape | An app or process gets out of its sandbox, the area that limits what it can access. |
| Installed Apps Exposure | An app or website can find out which apps are installed. |
| Spoofing | Something fake looks real, for example a web address, a caller or a device. |
| Other | The effect does not fit another group, or Apple did not describe it. |
| Camera, Microphone or Input Capture | Camera, microphone, screen or typing can be captured without the user noticing or agreeing. |
| Protection Not Applied | A security or privacy protection is missing, incomplete or stops working. |
| Unauthorized Action | Something is done or changed without the approval of the user. |
| Network Interception | Network traffic can be read, changed or used to track the user. |
| Web Sandbox Escape | Web content gets out of the sandbox that separates web pages from the rest of iOS. |

</details>

## CVEs by level

<details><summary>CVE numbers for each level</summary>

### Level 1

**Blocked (65):** CVE-2022-26700, CVE-2022-26716, CVE-2022-26719, CVE-2022-32792, CVE-2022-32923, ⚠️ CVE-2022-42856, CVE-2023-23496, ⚠️ CVE-2023-23529, CVE-2023-28198, ⚠️ CVE-2023-32439, CVE-2023-35074, ⚠️ CVE-2023-37450, CVE-2023-38594, CVE-2023-38595, CVE-2023-40403, CVE-2023-41074, ⚠️ CVE-2023-41993, CVE-2023-42833, ⚠️ CVE-2023-42917, CVE-2024-23214, ⚠️ CVE-2024-23222, CVE-2024-27833, CVE-2024-27851, ⚠️ CVE-2024-44308, CVE-2024-54505, CVE-2024-54543, CVE-2024-55549, CVE-2025-7424, CVE-2025-24855, CVE-2025-31206, CVE-2025-31215, CVE-2025-31278, CVE-2025-43211, CVE-2025-43212, CVE-2025-43342, CVE-2025-43343, CVE-2025-43421, CVE-2025-43425, CVE-2025-43438, CVE-2025-43440, CVE-2025-43441, CVE-2025-43457, ⚠️ CVE-2025-43529, CVE-2025-43541, CVE-2025-46298, CVE-2026-28903, CVE-2026-28905, CVE-2026-28984, CVE-2026-43663, CVE-2026-43703, CVE-2026-43706, CVE-2026-64715, CVE-2026-64780, CVE-2026-65331, CVE-2026-65333, CVE-2026-65334, CVE-2026-65338, CVE-2026-86922, CVE-2026-86986, CVE-2026-112653, CVE-2026-112659, ⚠️ CVE-2026-125350, CVE-2026-132519, CVE-2026-132528, CVE-2026-145404

**Patched (3):** ⚠️ CVE-2022-22620, ⚠️ CVE-2023-32373, CVE-2026-114015

**Mitigated (14):** ⚠️ CVE-2023-41061, ⚠️ CVE-2023-41064, CVE-2025-7425, ⚠️ CVE-2025-24200, ⚠️ CVE-2025-43200, ⚠️ CVE-2025-43300, CVE-2026-65335, CVE-2026-84627, ⚠️ CVE-2026-86950, ⚠️ CVE-2026-111497, CVE-2026-112610, CVE-2026-112611, CVE-2026-112673, ⚠️ CVE-2026-145459

**General hardening, not counted (1):** CVE-2021-30954

### Level 2 adds

**Blocked (34):** CVE-2022-22629, CVE-2022-26717, CVE-2022-32912, CVE-2023-38611, CVE-2024-4558, CVE-2024-23226, CVE-2024-27830, CVE-2024-27850, CVE-2024-27859, CVE-2024-40776, CVE-2024-40779, CVE-2024-40780, CVE-2024-44296, CVE-2025-31217, CVE-2025-43216, CVE-2025-43392, CVE-2025-43419, CVE-2026-28913, CVE-2026-28917, CVE-2026-28944, CVE-2026-39872, CVE-2026-43670, CVE-2026-43700, CVE-2026-43709, CVE-2026-43726, CVE-2026-43742, CVE-2026-43794, CVE-2026-64718, CVE-2026-64783, CVE-2026-112639, CVE-2026-112680, CVE-2026-112695, CVE-2026-112699, CVE-2026-145405

**Mitigated (7):** CVE-2024-44252, CVE-2024-44258, CVE-2024-54525, ⚠️ CVE-2025-6558, ⚠️ CVE-2025-14174, CVE-2025-24104, CVE-2025-43537

**General hardening, not counted (47):** CVE-2021-30911, CVE-2021-30929, CVE-2021-30940, CVE-2021-30941, CVE-2021-30971, CVE-2021-30973, CVE-2021-30979, CVE-2022-42810, CVE-2023-27949, CVE-2023-32368, CVE-2024-44126, CVE-2025-24127, CVE-2025-24213, CVE-2025-31281, CVE-2025-43221, CVE-2025-43224, CVE-2025-43383, CVE-2025-43384, CVE-2025-43385, CVE-2025-43386, CVE-2026-28940, CVE-2026-28941, CVE-2026-28966, CVE-2026-43729, CVE-2026-43733, CVE-2026-64722, CVE-2026-84497, CVE-2026-84532, CVE-2026-112413, CVE-2026-112449, CVE-2026-112461, CVE-2026-112485, CVE-2026-112486, CVE-2026-112491, CVE-2026-112565, CVE-2026-113893, CVE-2026-113953, CVE-2026-113959, CVE-2026-113999, CVE-2026-132305, CVE-2026-132313, CVE-2026-132314, CVE-2026-132323, CVE-2026-132330, CVE-2026-132436, CVE-2026-132552, CVE-2026-145430

### Level 3 adds

**Blocked (40):** CVE-2022-32886, ⚠️ CVE-2022-48503, ⚠️ CVE-2023-32435, CVE-2024-27808, CVE-2024-44185, CVE-2024-54479, CVE-2024-54508, CVE-2025-24158, CVE-2025-24162, CVE-2025-24189, CVE-2025-24264, CVE-2025-30427, CVE-2025-31204, CVE-2025-43213, CVE-2025-43214, CVE-2025-43265, CVE-2025-43430, CVE-2025-43431, CVE-2025-43432, CVE-2025-43434, CVE-2025-43535, CVE-2025-43536, CVE-2026-20644, CVE-2026-28901, CVE-2026-28947, CVE-2026-28953, CVE-2026-43658, CVE-2026-43712, CVE-2026-43740, CVE-2026-43745, CVE-2026-65332, CVE-2026-65336, CVE-2026-65340, CVE-2026-86974, CVE-2026-86985, CVE-2026-112623, CVE-2026-113903, CVE-2026-132406, CVE-2026-132518, CVE-2026-145397

**Mitigated (1):** ⚠️ CVE-2024-27834

**General hardening, not counted (65):** CVE-2021-30889, CVE-2021-30934, CVE-2021-30936, CVE-2021-30951, ⚠️ CVE-2021-30952, CVE-2021-30953, CVE-2021-30984, CVE-2022-22590, CVE-2022-22624, CVE-2022-22628, CVE-2022-26710, CVE-2022-32863, CVE-2022-32885, CVE-2022-32888, ⚠️ CVE-2022-32893, CVE-2022-42826, CVE-2022-42867, CVE-2022-46691, CVE-2022-46696, CVE-2022-46699, CVE-2022-46700, CVE-2023-23517, CVE-2023-23518, ⚠️ CVE-2023-28205, CVE-2023-32393, CVE-2023-38600, CVE-2023-39434, CVE-2023-40414, CVE-2023-42852, CVE-2023-42866, CVE-2023-42875, CVE-2023-42950, CVE-2023-42970, ⚠️ CVE-2023-43000, ⚠️ CVE-2023-43010, CVE-2024-23213, CVE-2024-27820, CVE-2024-27856, CVE-2024-54534, CVE-2025-24223, CVE-2025-31223, CVE-2025-31273, ⚠️ CVE-2025-31277, CVE-2025-43433, CVE-2026-43705, CVE-2026-43715, CVE-2026-65341, CVE-2026-65391, CVE-2026-112626, CVE-2026-112637, CVE-2026-112640, CVE-2026-112651, CVE-2026-112655, CVE-2026-112697, CVE-2026-113949, CVE-2026-132415, CVE-2026-132509, CVE-2026-132512, CVE-2026-132515, CVE-2026-132517, CVE-2026-132520, CVE-2026-132521, CVE-2026-145377, CVE-2026-145409, CVE-2026-145410

### Level 4 adds

**Blocked (7):** ⚠️ CVE-2022-2294, ⚠️ CVE-2023-5217, CVE-2025-43356, CVE-2026-65391, CVE-2026-113901, CVE-2026-132513, CVE-2026-132520

**Mitigated (17):** CVE-2022-22599, CVE-2022-22677, CVE-2022-32870, CVE-2022-32871, CVE-2023-41982, CVE-2023-41988, CVE-2023-41997, CVE-2023-42897, CVE-2024-23289, CVE-2024-23293, CVE-2024-40813, CVE-2024-40818, CVE-2024-40840, CVE-2024-40853, CVE-2025-24198, ⚠️ CVE-2025-24201, CVE-2025-30436

**General hardening, not counted (21):** CVE-2021-30875, CVE-2023-32366, CVE-2023-32394, CVE-2024-27819, CVE-2024-40822, CVE-2024-40851, CVE-2024-44139, CVE-2024-44179, CVE-2024-44180, CVE-2024-44235, CVE-2024-44251, CVE-2024-54470, CVE-2025-43418, CVE-2026-28856, CVE-2026-28979, CVE-2026-43717, CVE-2026-43718, CVE-2026-43746, CVE-2026-64719, CVE-2026-65390, CVE-2026-84614

</details>

## Details by protection

### Patch: TLS certificates

From level 1. Tested on the iPhone: An unreadable first certificate is rejected; ten HTTPS sites work as before.

| CVE | Affected | Bug | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|---|
| [CVE-2026-114015](https://nvd.nist.gov/vuln/detail/CVE-2026-114015) | boringssl (AirDrop) | Signature Check Error | Network Interception | 17.7.12, 18.7.13, 26.7.5, 27.3.1 | Patched | Patched | Patched | Patched | Tested |

### Patch: Brotli decompression

From level 1. Tested on the iPhone: Google's fixed decoder takes over streamed and one-call decompression in apps and under the name of a web process; three downloads are identical with and without it.

| CVE | Affected | Bug | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|---|
| ⚠️ [CVE-2026-111497](https://nvd.nist.gov/vuln/detail/CVE-2026-111497) | brotli | Out-of-Bounds Write | Memory Corruption | 26.7.3, 27.2.1 | Mitigated | Mitigated | Mitigated | Mitigated | Patch active |

### Patch: font rendering

From level 1. Tested on the iPhone: In apps, outlines with a point beyond 65536 pixels are rejected, also after a text matrix or transform; 16 texts in four fonts and four sizes are identical with and without the patch. Very large glyphs are drawn another way, which was not tested. Hisn does not run in WebKit's GPU process, which likely draws the text of web pages.

| CVE | Affected | Bug | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|---|
| ⚠️ [CVE-2026-86950](https://nvd.nist.gov/vuln/detail/CVE-2026-86950) | CoreGraphics | Out-of-Bounds Write | Code Execution | 18.7.11, 26.7.1 | Mitigated | Mitigated | Mitigated | Mitigated | Patch active |

### Patch: WebKit animations (up to iOS 16.4)

From level 1. Tested on the iPhone: iOS 16.5 has Apple's fix, so a test build of the patch treated the iPhone as iOS 16.4: it was active, and 21 ordinary uses of animations gave the same results with and without it.

| CVE | Affected | Bug | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|---|
| ⚠️ [CVE-2023-32373](https://nvd.nist.gov/vuln/detail/CVE-2023-32373) | Animations | Use After Free | Code Execution | 15.7.6, 16.5 | Patched | Patched | Patched | Patched | Source |

### Patch: WebKit history (iOS 15.0 to 15.3)

From level 1. Not tested on a device, because iOS 16.5 no longer has the vulnerable function. Its logic was tested on a Mac.

| CVE | Affected | Bug | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|---|
| ⚠️ [CVE-2022-22620](https://nvd.nist.gov/vuln/detail/CVE-2022-22620) | History and Navigation | Use After Free | Code Execution | 15.3.1 | Patched | Patched | Patched | Patched | Advisory |

### Patch: WebGL color space (iOS 16.4 to 17.2)

From level 1. Tested on the iPhone: The patch is active, and 15 drawings are identical with and without it. Two of them change the color space, which the patch caught every time.

| CVE | Affected | Bug | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|---|
| [CVE-2024-23214](https://nvd.nist.gov/vuln/detail/CVE-2024-23214) | WebGL | Memory Error | Code Execution | 16.7.5, 17.3 | Blocked | Blocked | Blocked | Blocked | Patch active |

### Patch: backup databases

From level 1. Tested on the iPhone: Active in the iOS backup service. In a test program, Apple's backup code copies 24 ordinary databases with the same content, no longer opens received files in the folders that Hisn lists as databases, and still leaves out deleted rows. Received files in other folders are still opened. A complete backup was not compared.

| CVE | Affected | Bug | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|---|
| ⚠️ [CVE-2026-145459](https://nvd.nist.gov/vuln/detail/CVE-2026-145459) | MobileBackup | File or Path Error | Code Execution | 27.3.1 | Mitigated | Mitigated | Mitigated | Mitigated | Patch active |

### Patch: iMessage resend

From level 1. Tested on the iPhone: The check is active in `imagent`; its logic was tested on a Mac.

| CVE | Affected | Bug | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|---|
| ⚠️ [CVE-2025-43200](https://nvd.nist.gov/vuln/detail/CVE-2025-43200) | Messages | Logic Error | Other | 15.8.4, 16.7.11, 17.7.5, 18.3.1 | Mitigated | Mitigated | Mitigated | Mitigated | Patch active |

### Patch: USB Restricted Mode

From level 1. Tested on the iPhone: The check is active in `profiled`, and other settings can still be changed; its logic for a locked device was tested on a Mac.

| CVE | Affected | Bug | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|---|
| ⚠️ [CVE-2025-24200](https://nvd.nist.gov/vuln/detail/CVE-2025-24200) | Accessibility | Permission Error | Lock Screen or Physical Access | 15.8.4, 16.7.11, 17.7.5, 18.3.1 | Mitigated | Mitigated | Mitigated | Mitigated | Patch active |

### Optimizing JIT compilers off (DFG and FTL for JavaScript, OMG for WebAssembly)

From level 1. Tested on the iPhone: Loops take 2 to 10 times as long in JavaScript and twice as long in WebAssembly, which shows that the compilers are off.

| CVE | Affected | Bug | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|---|
| ⚠️ [CVE-2022-42856](https://nvd.nist.gov/vuln/detail/CVE-2022-42856) | Optimizing JIT Compilers | Type Confusion | Code Execution | 15.7.2, 16.1.2 | Blocked | Blocked | Blocked | Blocked | Source |
| ⚠️ [CVE-2023-23529](https://nvd.nist.gov/vuln/detail/CVE-2023-23529) | Optimizing JIT Compilers | Type Confusion | Code Execution | 15.7.4, 16.3.1 | Blocked | Blocked | Blocked | Blocked | Source |
| ⚠️ [CVE-2023-32439](https://nvd.nist.gov/vuln/detail/CVE-2023-32439) | Optimizing JIT Compilers | Type Confusion | Code Execution | 15.7.7, 16.5.1 | Blocked | Blocked | Blocked | Blocked | Feature off |
| ⚠️ [CVE-2023-37450](https://nvd.nist.gov/vuln/detail/CVE-2023-37450) | Optimizing JIT Compilers | Not Published | Code Execution | 15.7.8, 16.6 | Blocked | Blocked | Blocked | Blocked | Feature off |
| ⚠️ [CVE-2023-41993](https://nvd.nist.gov/vuln/detail/CVE-2023-41993) | Optimizing JIT Compilers | Not Published | Code Execution | 16.7, 17.0.1 | Blocked | Blocked | Blocked | Blocked | Feature off |
| ⚠️ [CVE-2023-42917](https://nvd.nist.gov/vuln/detail/CVE-2023-42917) | Optimizing JIT Compilers | Memory Error | Code Execution | 15.8.1, 16.7.3, 17.1.2 | Blocked | Blocked | Blocked | Blocked | Feature off |
| ⚠️ [CVE-2024-23222](https://nvd.nist.gov/vuln/detail/CVE-2024-23222) | Optimizing JIT Compilers | Type Confusion | Code Execution | 15.8.7, 16.7.5, 17.3 | Blocked | Blocked | Blocked | Blocked | Feature off |
| ⚠️ [CVE-2024-44308](https://nvd.nist.gov/vuln/detail/CVE-2024-44308) | Optimizing JIT Compilers | Not Published | Code Execution | 17.7.2, 18.1.1 | Blocked | Blocked | Blocked | Blocked | Feature off |
| ⚠️ [CVE-2025-43529](https://nvd.nist.gov/vuln/detail/CVE-2025-43529) | Optimizing JIT Compilers | Use After Free | Code Execution | 18.7.3, 26.2 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2021-30954](https://nvd.nist.gov/vuln/detail/CVE-2021-30954) | WebKit | Type Confusion | Code Execution | 15.2 | General hardening | General hardening | General hardening | General hardening |  |
| [CVE-2022-26700](https://nvd.nist.gov/vuln/detail/CVE-2022-26700) | Optimizing JIT Compilers | Memory Error | Code Execution | 15.5 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2022-26716](https://nvd.nist.gov/vuln/detail/CVE-2022-26716) | Optimizing JIT Compilers | Memory Error | Code Execution | 15.5 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2022-26719](https://nvd.nist.gov/vuln/detail/CVE-2022-26719) | Optimizing JIT Compilers | Memory Error | Code Execution | 15.5 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2022-32792](https://nvd.nist.gov/vuln/detail/CVE-2022-32792) | Optimizing JIT Compilers | Out-of-Bounds Write | Code Execution | 15.6 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2022-32923](https://nvd.nist.gov/vuln/detail/CVE-2022-32923) | Optimizing JIT Compilers | Logic Error | Memory Disclosure | 15.7.1, 16.1 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2023-23496](https://nvd.nist.gov/vuln/detail/CVE-2023-23496) | Optimizing JIT Compilers | Not Published | Code Execution | 15.7.2, 16.3 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2023-28198](https://nvd.nist.gov/vuln/detail/CVE-2023-28198) | Optimizing JIT Compilers | Use After Free | Code Execution | 15.7.4, 16.4 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2023-35074](https://nvd.nist.gov/vuln/detail/CVE-2023-35074) | Optimizing JIT Compilers | Memory Error | Code Execution | 17 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2023-38594](https://nvd.nist.gov/vuln/detail/CVE-2023-38594) | Optimizing JIT Compilers | Not Published | Code Execution | 15.7.8, 16.6 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2023-38595](https://nvd.nist.gov/vuln/detail/CVE-2023-38595) | Optimizing JIT Compilers | Not Published | Code Execution | 16.6 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2023-41074](https://nvd.nist.gov/vuln/detail/CVE-2023-41074) | Optimizing JIT Compilers | Not Published | Code Execution | 17 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2023-42833](https://nvd.nist.gov/vuln/detail/CVE-2023-42833) | Optimizing JIT Compilers | Logic Error | Code Execution | 17 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2024-27833](https://nvd.nist.gov/vuln/detail/CVE-2024-27833) | Optimizing JIT Compilers | Integer Overflow | Code Execution | 16.7.8, 17.5 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2024-27851](https://nvd.nist.gov/vuln/detail/CVE-2024-27851) | Optimizing JIT Compilers | Out-of-Bounds Access | Code Execution | 17.5 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2024-54505](https://nvd.nist.gov/vuln/detail/CVE-2024-54505) | Optimizing JIT Compilers | Type Confusion | Memory Corruption | 17.7.3, 18.2 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2024-54543](https://nvd.nist.gov/vuln/detail/CVE-2024-54543) | Optimizing JIT Compilers | Memory Error | Memory Corruption | 17.7.6, 18.2 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2025-31206](https://nvd.nist.gov/vuln/detail/CVE-2025-31206) | Optimizing JIT Compilers | Type Confusion | Crash or Denial of Service | 17.7.7, 18.5 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2025-31215](https://nvd.nist.gov/vuln/detail/CVE-2025-31215) | Optimizing JIT Compilers | Not Published | Crash or Denial of Service | 17.7.7, 18.5 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2025-31278](https://nvd.nist.gov/vuln/detail/CVE-2025-31278) | Optimizing JIT Compilers | Memory Error | Memory Corruption | 17.7.9, 18.6 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2025-43211](https://nvd.nist.gov/vuln/detail/CVE-2025-43211) | Optimizing JIT Compilers | Memory Error | Crash or Denial of Service | 17.7.9, 18.6 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2025-43212](https://nvd.nist.gov/vuln/detail/CVE-2025-43212) | Optimizing JIT Compilers | Memory Error | Crash or Denial of Service | 18.6 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2025-43342](https://nvd.nist.gov/vuln/detail/CVE-2025-43342) | Optimizing JIT Compilers | Logic Error | Crash or Denial of Service | 18.7, 26 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2025-43343](https://nvd.nist.gov/vuln/detail/CVE-2025-43343) | Optimizing JIT Compilers | Memory Error | Crash or Denial of Service | 26 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2025-43421](https://nvd.nist.gov/vuln/detail/CVE-2025-43421) | Optimizing JIT Compilers | Not Published | Crash or Denial of Service | 26.1 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2025-43425](https://nvd.nist.gov/vuln/detail/CVE-2025-43425) | Optimizing JIT Compilers | Memory Error | Crash or Denial of Service | 26.1 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2025-43438](https://nvd.nist.gov/vuln/detail/CVE-2025-43438) | Optimizing JIT Compilers | Use After Free | Crash or Denial of Service | 18.7.2, 26.1 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2025-43440](https://nvd.nist.gov/vuln/detail/CVE-2025-43440) | Optimizing JIT Compilers | Not Published | Crash or Denial of Service | 26.1 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2025-43441](https://nvd.nist.gov/vuln/detail/CVE-2025-43441) | Optimizing JIT Compilers | Memory Error | Crash or Denial of Service | 18.7.2, 26.1 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2025-43457](https://nvd.nist.gov/vuln/detail/CVE-2025-43457) | Optimizing JIT Compilers | Use After Free | Crash or Denial of Service | 26.1 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2025-43541](https://nvd.nist.gov/vuln/detail/CVE-2025-43541) | Optimizing JIT Compilers | Type Confusion | Crash or Denial of Service | 18.7.3, 26.2 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2025-46298](https://nvd.nist.gov/vuln/detail/CVE-2025-46298) | Optimizing JIT Compilers | Memory Error | Crash or Denial of Service | 26.2 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2026-28903](https://nvd.nist.gov/vuln/detail/CVE-2026-28903) | Optimizing JIT Compilers | Memory Error | Crash or Denial of Service | 18.7.9, 26.5 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-28905](https://nvd.nist.gov/vuln/detail/CVE-2026-28905) | Optimizing JIT Compilers | Memory Error | Crash or Denial of Service | 26.5 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2026-28984](https://nvd.nist.gov/vuln/detail/CVE-2026-28984) | Optimizing JIT Compilers | Memory Error | Crash or Denial of Service | 18.7.10, 26.5 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2026-43663](https://nvd.nist.gov/vuln/detail/CVE-2026-43663) | Optimizing JIT Compilers | Memory Error | Crash or Denial of Service | 18.7.10, 26.5.2 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-64715](https://nvd.nist.gov/vuln/detail/CVE-2026-64715) | Optimizing JIT Compilers | Use After Free | Crash or Denial of Service | 18.7.10, 26.6.1 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-64780](https://nvd.nist.gov/vuln/detail/CVE-2026-64780) | Optimizing JIT Compilers | Not Published | Crash or Denial of Service | 18.7.10, 26.6.1 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-65331](https://nvd.nist.gov/vuln/detail/CVE-2026-65331) | Optimizing JIT Compilers | Not Published | Crash or Denial of Service | 18.7.10, 26.6.1 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-65333](https://nvd.nist.gov/vuln/detail/CVE-2026-65333) | Optimizing JIT Compilers | Not Published | Crash or Denial of Service | 18.7.10, 26.6.1 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-65334](https://nvd.nist.gov/vuln/detail/CVE-2026-65334) | Optimizing JIT Compilers | Memory Error | Crash or Denial of Service | 18.7.10, 26.6.1 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-65335](https://nvd.nist.gov/vuln/detail/CVE-2026-65335) | Optimizing JIT Compilers | Not Published | Crash or Denial of Service | 18.7.10, 26.6.1 | Mitigated | Mitigated | Mitigated | Mitigated | Source |
| [CVE-2026-65338](https://nvd.nist.gov/vuln/detail/CVE-2026-65338) | Optimizing JIT Compilers | Memory Error | Crash or Denial of Service | 18.7.10, 26.6.1 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-86922](https://nvd.nist.gov/vuln/detail/CVE-2026-86922) | Optimizing JIT Compilers | Type Confusion | Code Execution | 27 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2026-86986](https://nvd.nist.gov/vuln/detail/CVE-2026-86986) | Optimizing JIT Compilers | Use After Free | Crash or Denial of Service | 26.7.2, 27.2 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2026-112653](https://nvd.nist.gov/vuln/detail/CVE-2026-112653) | Optimizing JIT Compilers | Use After Free | Crash or Denial of Service | 26.7.2, 27.2 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-112659](https://nvd.nist.gov/vuln/detail/CVE-2026-112659) | Optimizing JIT Compilers | Type Confusion | Code Execution | 26.7.2, 27.2 | Blocked | Blocked | Blocked | Blocked | Source |
| [CVE-2026-112673](https://nvd.nist.gov/vuln/detail/CVE-2026-112673) | Optimizing JIT Compilers | Type Confusion | Crash or Denial of Service | 26.7.2, 27.2 | Mitigated | Mitigated | Mitigated | Mitigated | Source |
| [CVE-2026-132519](https://nvd.nist.gov/vuln/detail/CVE-2026-132519) | Optimizing JIT Compilers | Out-of-Bounds Write | Memory Corruption | 26.7.4, 27.3 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-132528](https://nvd.nist.gov/vuln/detail/CVE-2026-132528) | Optimizing JIT Compilers | Race Condition | Memory Corruption | 27.3 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-145404](https://nvd.nist.gov/vuln/detail/CVE-2026-145404) | Optimizing JIT Compilers | Type Confusion | Memory Corruption | 26.7.4, 27.3 | Blocked | Blocked | Blocked | Blocked | Feature off |

### WebAssembly off

From level 3. Tested on the iPhone: `WebAssembly` does not exist in pages, workers, shared workers and service workers.

| CVE | Affected | Bug | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|---|
| ⚠️ [CVE-2022-48503](https://nvd.nist.gov/vuln/detail/CVE-2022-48503) | WebAssembly | Out-of-Bounds Access | Code Execution | 15.6 | Detection Only | Detection Only | Blocked | Blocked | Source |
| ⚠️ [CVE-2023-32435](https://nvd.nist.gov/vuln/detail/CVE-2023-32435) | WebAssembly | Memory Error | Code Execution | 15.7.7, 16.4 | – | – | Blocked | Blocked | Source |
| ⚠️ [CVE-2023-43010](https://nvd.nist.gov/vuln/detail/CVE-2023-43010) | WebKit | Memory Error | Memory Corruption | 15.8.7, 16.7.15, 17.2 | Detection Only | Detection Only | General hardening | General hardening |  |
| [CVE-2022-32886](https://nvd.nist.gov/vuln/detail/CVE-2022-32886) | WebAssembly | Buffer Overflow | Code Execution | 15.7, 16 | – | – | Blocked | Blocked | Source |
| [CVE-2022-32888](https://nvd.nist.gov/vuln/detail/CVE-2022-32888) | WebKit | Out-of-Bounds Write | Code Execution | 15.7, 16 | – | – | General hardening | General hardening |  |
| [CVE-2024-44185](https://nvd.nist.gov/vuln/detail/CVE-2024-44185) | WebAssembly | Not Published | Crash or Denial of Service | 17.6 | – | – | Blocked | Blocked | Feature off |
| [CVE-2024-54479](https://nvd.nist.gov/vuln/detail/CVE-2024-54479) | WebAssembly | Not Published | Crash or Denial of Service | 17.7.3, 18.2 | – | – | Blocked | Blocked | Feature off |
| [CVE-2024-54508](https://nvd.nist.gov/vuln/detail/CVE-2024-54508) | WebAssembly | Memory Error | Crash or Denial of Service | 17.7.6, 18.2 | – | – | Blocked | Blocked | Source |
| [CVE-2025-24158](https://nvd.nist.gov/vuln/detail/CVE-2025-24158) | WebAssembly | Memory Error | Crash or Denial of Service | 18.3 | – | – | Blocked | Blocked | Feature off |
| [CVE-2025-24162](https://nvd.nist.gov/vuln/detail/CVE-2025-24162) | WebAssembly | Not Published | Crash or Denial of Service | 18.3 | – | – | Blocked | Blocked | Source |
| [CVE-2025-24189](https://nvd.nist.gov/vuln/detail/CVE-2025-24189) | WebAssembly | Not Published | Memory Corruption | 18.3 | – | – | Blocked | Blocked | Source |
| [CVE-2025-31204](https://nvd.nist.gov/vuln/detail/CVE-2025-31204) | WebAssembly | Memory Error | Memory Corruption | 18.5 | – | – | Blocked | Blocked | Source |
| [CVE-2025-43213](https://nvd.nist.gov/vuln/detail/CVE-2025-43213) | WebAssembly | Memory Error | Crash or Denial of Service | 18.6 | – | – | Blocked | Blocked | Source |
| [CVE-2025-43214](https://nvd.nist.gov/vuln/detail/CVE-2025-43214) | WebAssembly | Memory Error | Crash or Denial of Service | 18.6 | – | – | Blocked | Blocked | Source |
| [CVE-2025-43430](https://nvd.nist.gov/vuln/detail/CVE-2025-43430) | WebAssembly | Not Published | Crash or Denial of Service | 26.1 | – | – | Blocked | Blocked | Source |
| [CVE-2025-43431](https://nvd.nist.gov/vuln/detail/CVE-2025-43431) | WebAssembly | Memory Error | Memory Corruption | 18.7.2, 26.1 | – | – | Blocked | Blocked | Source |
| [CVE-2025-43432](https://nvd.nist.gov/vuln/detail/CVE-2025-43432) | WebAssembly | Use After Free | Crash or Denial of Service | 26.1 | – | – | Blocked | Blocked | Feature off |
| [CVE-2025-43434](https://nvd.nist.gov/vuln/detail/CVE-2025-43434) | WebAssembly | Use After Free | Crash or Denial of Service | 18.7.2, 26.1 | – | – | Blocked | Blocked | Source |
| [CVE-2025-43535](https://nvd.nist.gov/vuln/detail/CVE-2025-43535) | WebAssembly | Memory Error | Crash or Denial of Service | 18.7.3, 26.2 | – | – | Blocked | Blocked | Source |
| [CVE-2026-20644](https://nvd.nist.gov/vuln/detail/CVE-2026-20644) | WebAssembly | Memory Error | Crash or Denial of Service | 18.7.5, 26.3 | – | – | Blocked | Blocked | Source |
| [CVE-2026-28901](https://nvd.nist.gov/vuln/detail/CVE-2026-28901) | WebAssembly | Memory Error | Crash or Denial of Service | 26.5 | – | – | Blocked | Blocked | Source |
| [CVE-2026-28947](https://nvd.nist.gov/vuln/detail/CVE-2026-28947) | WebAssembly | Use After Free | Crash or Denial of Service | 18.7.10, 26.5 | – | – | Blocked | Blocked | Source |
| [CVE-2026-28953](https://nvd.nist.gov/vuln/detail/CVE-2026-28953) | WebAssembly | Memory Error | Crash or Denial of Service | 18.7.9, 26.5 | – | – | Blocked | Blocked | Source |
| [CVE-2026-43658](https://nvd.nist.gov/vuln/detail/CVE-2026-43658) | WebAssembly | Memory Error | Crash or Denial of Service | 18.7.10, 26.5 | – | – | Blocked | Blocked | Source |
| [CVE-2026-43712](https://nvd.nist.gov/vuln/detail/CVE-2026-43712) | WebAssembly | Memory Error | Crash or Denial of Service | 26.5.2 | – | – | Blocked | Blocked | Source |
| [CVE-2026-43745](https://nvd.nist.gov/vuln/detail/CVE-2026-43745) | WebAssembly | Out-of-Bounds Write | Crash or Denial of Service | 18.7.10, 26.5.2 | – | – | Blocked | Blocked | Source |
| [CVE-2026-65332](https://nvd.nist.gov/vuln/detail/CVE-2026-65332) | WebAssembly | Not Published | Crash or Denial of Service | 18.7.10, 26.6.1 | – | – | Blocked | Blocked | Source |
| [CVE-2026-65336](https://nvd.nist.gov/vuln/detail/CVE-2026-65336) | WebAssembly | Not Published | Crash or Denial of Service | 18.7.10, 26.6.1 | – | – | Blocked | Blocked | Source |
| [CVE-2026-86974](https://nvd.nist.gov/vuln/detail/CVE-2026-86974) | WebAssembly | Type Confusion | Memory Corruption | 26.7.2, 27.2 | – | – | Blocked | Blocked | Feature off |
| [CVE-2026-86985](https://nvd.nist.gov/vuln/detail/CVE-2026-86985) | WebAssembly | Input Validation Error | Crash or Denial of Service | 26.7.2, 27.2 | – | – | Blocked | Blocked | Source |
| [CVE-2026-112623](https://nvd.nist.gov/vuln/detail/CVE-2026-112623) | WebAssembly | Use After Free | Code Execution | 26.7.2, 27.2 | – | – | Blocked | Blocked | Source |
| [CVE-2026-113903](https://nvd.nist.gov/vuln/detail/CVE-2026-113903) | WebAssembly | Use After Free | Memory Corruption | 27.2 | – | – | Blocked | Blocked | Source |
| [CVE-2026-132518](https://nvd.nist.gov/vuln/detail/CVE-2026-132518) | WebAssembly | Out-of-Bounds Write | Crash or Denial of Service | 27.3 | – | – | Blocked | Blocked | Feature off |
| [CVE-2026-145397](https://nvd.nist.gov/vuln/detail/CVE-2026-145397) | WebAssembly | Out-of-Bounds Write | Memory Corruption | 27.3 | – | – | Blocked | Blocked | Feature off |

### XSLT off

From level 1. Tested on the iPhone: Stylesheets from scripts, from external files and inside the page are all rejected.

| CVE | Affected | Bug | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|---|
| ⚠️ [CVE-2026-125350](https://nvd.nist.gov/vuln/detail/CVE-2026-125350) | libxslt | Double Free | Memory Corruption | 27.3 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2023-40403](https://nvd.nist.gov/vuln/detail/CVE-2023-40403) | libxslt | Memory Error | Data Exposure | 16.7, 17 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2024-55549](https://nvd.nist.gov/vuln/detail/CVE-2024-55549) | libxslt | Not Published | Crash or Denial of Service | 17.7.4, 18.3 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2025-7424](https://nvd.nist.gov/vuln/detail/CVE-2025-7424) | libxslt | Not Published | Memory Corruption | 17.7.9, 18.6 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2025-7425](https://nvd.nist.gov/vuln/detail/CVE-2025-7425) | XSLT | Not Published | Memory Corruption | 18.6 | Mitigated | Mitigated | Mitigated | Mitigated | Advisory |
| [CVE-2025-24855](https://nvd.nist.gov/vuln/detail/CVE-2025-24855) | libxslt | Not Published | Crash or Denial of Service | 17.7.4, 18.3 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-43703](https://nvd.nist.gov/vuln/detail/CVE-2026-43703) | libxslt | Memory Error | Crash or Denial of Service | 26.5.2 | Blocked | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-43706](https://nvd.nist.gov/vuln/detail/CVE-2026-43706) | libxslt | Double Free | Crash or Denial of Service | 26.5.2 | Blocked | Blocked | Blocked | Blocked | Feature off |

### WebGL and WebGPU off

From level 2. Tested on the iPhone: No WebGL context in pages; on iOS 16.5, workers have none even without Hisn. WebGPU came with a later iOS version and was not tested.

| CVE | Affected | Bug | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|---|
| ⚠️ [CVE-2025-6558](https://nvd.nist.gov/vuln/detail/CVE-2025-6558) | WebGL | Input Validation Error | Crash or Denial of Service | 17.7.9, 18.6 | – | Mitigated | Mitigated | Mitigated | Advisory |
| ⚠️ [CVE-2025-14174](https://nvd.nist.gov/vuln/detail/CVE-2025-14174) | WebGL | Memory Error | Memory Corruption | 18.7.3, 26.2 | Detection Only | Mitigated | Mitigated | Mitigated | Advisory |
| [CVE-2022-22629](https://nvd.nist.gov/vuln/detail/CVE-2022-22629) | WebGL | Buffer Overflow | Code Execution | 15.4 | – | Blocked | Blocked | Blocked | Source |
| [CVE-2022-26717](https://nvd.nist.gov/vuln/detail/CVE-2022-26717) | WebGL | Use After Free | Code Execution | 15.5 | – | Blocked | Blocked | Blocked | Source |
| [CVE-2022-32912](https://nvd.nist.gov/vuln/detail/CVE-2022-32912) | WebGL | Out-of-Bounds Read | Code Execution | 15.7, 16 | – | Blocked | Blocked | Blocked | Source |
| [CVE-2024-4558](https://nvd.nist.gov/vuln/detail/CVE-2024-4558) | WebGL | Not Published | Crash or Denial of Service | 17.6 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2024-23226](https://nvd.nist.gov/vuln/detail/CVE-2024-23226) | WebGPU | Memory Error | Code Execution | 17.4 | – | Blocked | Blocked | Blocked | Source |
| [CVE-2024-27859](https://nvd.nist.gov/vuln/detail/CVE-2024-27859) | WebGPU | Memory Error | Code Execution | 17.4 | – | Blocked | Blocked | Blocked | Source |
| [CVE-2025-31217](https://nvd.nist.gov/vuln/detail/CVE-2025-31217) | WebGL | Input Validation Error | Crash or Denial of Service | 17.7.7, 18.5 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2025-43419](https://nvd.nist.gov/vuln/detail/CVE-2025-43419) | WebGL | Memory Error | Memory Corruption | 26 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-28913](https://nvd.nist.gov/vuln/detail/CVE-2026-28913) | WebGL | Memory Error | Crash or Denial of Service | 26.5 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-28917](https://nvd.nist.gov/vuln/detail/CVE-2026-28917) | WebGL | Input Validation Error | Crash or Denial of Service | 18.7.9, 26.5 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-43700](https://nvd.nist.gov/vuln/detail/CVE-2026-43700) | WebGPU | Website Isolation Error | Data Exposure | 18.7.10, 26.5.2 | – | Blocked | Blocked | Blocked | Source |
| [CVE-2026-43709](https://nvd.nist.gov/vuln/detail/CVE-2026-43709) | WebGL | Use After Free | Crash or Denial of Service | 26.5.2 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-43742](https://nvd.nist.gov/vuln/detail/CVE-2026-43742) | WebGL | Use After Free | Crash or Denial of Service | 18.7.10, 26.5.2 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-43794](https://nvd.nist.gov/vuln/detail/CVE-2026-43794) | WebGPU | Memory Error | Memory Corruption | 18.7.10, 26.6.1 | – | Blocked | Blocked | Blocked | Source |
| [CVE-2026-112680](https://nvd.nist.gov/vuln/detail/CVE-2026-112680) | WebGPU | Out-of-Bounds Read | Memory Disclosure | 26.7.2, 27.2 | – | Blocked | Blocked | Blocked | Source |
| [CVE-2026-112699](https://nvd.nist.gov/vuln/detail/CVE-2026-112699) | WebGPU | Out-of-Bounds Read | Memory Disclosure | 26.7.2, 27.2 | – | Blocked | Blocked | Blocked | Source |
| [CVE-2026-145405](https://nvd.nist.gov/vuln/detail/CVE-2026-145405) | WebGPU | Out-of-Bounds Read | Crash or Denial of Service | 27.3 | – | Blocked | Blocked | Blocked | Source |

### Web Audio off

From level 2. Tested on the iPhone: `AudioContext` and `OfflineAudioContext` do not exist.

| CVE | Affected | Bug | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|---|
| [CVE-2024-27850](https://nvd.nist.gov/vuln/detail/CVE-2024-27850) | Web Audio | Unprotected Data | Data Exposure | 17.5 | – | Blocked | Blocked | Blocked | Source |
| [CVE-2024-40776](https://nvd.nist.gov/vuln/detail/CVE-2024-40776) | Web Audio | Use After Free | Crash or Denial of Service | 16.7.9, 17.6 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2024-40779](https://nvd.nist.gov/vuln/detail/CVE-2024-40779) | Web Audio | Out-of-Bounds Read | Crash or Denial of Service | 16.7.9, 17.6 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2024-40780](https://nvd.nist.gov/vuln/detail/CVE-2024-40780) | Web Audio | Out-of-Bounds Read | Crash or Denial of Service | 16.7.9, 17.6 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2025-24213](https://nvd.nist.gov/vuln/detail/CVE-2025-24213) | WebKit | Type Confusion | Memory Corruption | 17.7.7, 18.5 | – | General hardening | General hardening | General hardening |  |
| [CVE-2025-43216](https://nvd.nist.gov/vuln/detail/CVE-2025-43216) | Web Audio | Use After Free | Crash or Denial of Service | 17.7.9, 18.6 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-39872](https://nvd.nist.gov/vuln/detail/CVE-2026-39872) | Web Audio | Memory Error | Crash or Denial of Service | 18.7.10, 26.5.2 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-43670](https://nvd.nist.gov/vuln/detail/CVE-2026-43670) | Web Audio | Website Isolation Error | Cross-Site Access or Script Injection | 18.7.9, 26.5 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-43726](https://nvd.nist.gov/vuln/detail/CVE-2026-43726) | Web Audio | Use After Free | Crash or Denial of Service | 18.7.10, 26.5.2 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-112695](https://nvd.nist.gov/vuln/detail/CVE-2026-112695) | Web Audio | Use After Free | Crash or Denial of Service | 26.7.2, 27.2 | – | Blocked | Blocked | Blocked | Feature off |

### Rarely used web features off

From level 2. Tested on the iPhone: BroadcastChannel, OffscreenCanvas, suggestion lists, speech input, folder upload in forms and link pings are off, and BroadcastChannel and OffscreenCanvas also in workers. Folders can still be dragged and dropped into a page. Link pings stay on iOS 26, where WebKit no longer has a switch for them.

| CVE | Affected | Bug | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|---|
| [CVE-2023-38611](https://nvd.nist.gov/vuln/detail/CVE-2023-38611) | Canvas | Memory Error | Code Execution | 16.6 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2024-27830](https://nvd.nist.gov/vuln/detail/CVE-2024-27830) | WebKit Canvas | Not Published | Data Exposure | 17.5 | – | Blocked | Blocked | Blocked | Source |
| [CVE-2024-44296](https://nvd.nist.gov/vuln/detail/CVE-2024-44296) | Rarely Used Web Features | Not Published | Cross-Site Access or Script Injection | 17.7.1, 18.1 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2025-43392](https://nvd.nist.gov/vuln/detail/CVE-2025-43392) | WebKit Canvas | Cache Error | Cross-Site Access or Script Injection | 18.7.2, 26.1 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-28944](https://nvd.nist.gov/vuln/detail/CVE-2026-28944) | WebRTC | Memory Error | Crash or Denial of Service | 26.5 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-64718](https://nvd.nist.gov/vuln/detail/CVE-2026-64718) | WebKit Canvas | Use After Free | Crash or Denial of Service | 26.6, 27 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-64783](https://nvd.nist.gov/vuln/detail/CVE-2026-64783) | Form Fields | Use After Free | Crash or Denial of Service | 26.6 | – | Blocked | Blocked | Blocked | Feature off |
| [CVE-2026-112639](https://nvd.nist.gov/vuln/detail/CVE-2026-112639) | Rarely Used Web Features | Use After Free | Code Execution | 26.7.2, 27.2 | – | Blocked | Blocked | Blocked | Feature off |

### WebRTC off

From level 4. Tested on the iPhone: `RTCPeerConnection` does not exist.

| CVE | Affected | Bug | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|---|
| ⚠️ [CVE-2022-2294](https://nvd.nist.gov/vuln/detail/CVE-2022-2294) | WebRTC | Memory Error | Code Execution | 15.6 | – | – | – | Blocked | Source |
| ⚠️ [CVE-2023-5217](https://nvd.nist.gov/vuln/detail/CVE-2023-5217) | WebRTC | Buffer Overflow | Code Execution | 16.7.1, 17.0.3 | – | – | – | Blocked | Feature off |
| [CVE-2022-22677](https://nvd.nist.gov/vuln/detail/CVE-2022-22677) | WebRTC | Logic Error | Other | 15.5 | – | – | – | Mitigated | Source |
| [CVE-2026-28979](https://nvd.nist.gov/vuln/detail/CVE-2026-28979) | WebRTC | Out-of-Bounds Access | Crash or Denial of Service | 18.7.10, 26.5.2 | – | – | – | General hardening |  |
| [CVE-2026-43717](https://nvd.nist.gov/vuln/detail/CVE-2026-43717) | WebRTC | Use After Free | Crash or Denial of Service | 18.7.10, 26.5.2 | – | – | – | General hardening |  |
| [CVE-2026-43718](https://nvd.nist.gov/vuln/detail/CVE-2026-43718) | WebRTC | Buffer Overflow | Crash or Denial of Service | 26.5.2 | – | – | – | General hardening |  |
| [CVE-2026-43746](https://nvd.nist.gov/vuln/detail/CVE-2026-43746) | WebRTC | Use After Free | Crash or Denial of Service | 18.7.10, 26.5.2 | – | – | – | General hardening |  |
| [CVE-2026-64719](https://nvd.nist.gov/vuln/detail/CVE-2026-64719) | WebRTC | Out-of-Bounds Access | Crash or Denial of Service | 18.7.10, 26.6 | – | – | – | General hardening |  |
| [CVE-2026-65390](https://nvd.nist.gov/vuln/detail/CVE-2026-65390) | WebRTC | Integer Overflow | Memory Corruption | 26.6.1 | – | – | – | General hardening |  |
| [CVE-2026-65391](https://nvd.nist.gov/vuln/detail/CVE-2026-65391) | WebRTC | Out-of-Bounds Write | Memory Corruption | 26.6.1 | – | – | General hardening | Blocked | Feature off |
| [CVE-2026-132513](https://nvd.nist.gov/vuln/detail/CVE-2026-132513) | WebRTC | Not Published | Memory Disclosure | 27.3 | – | – | – | Blocked | Feature off |

### Apple's Lockdown Mode for web pages (iOS 16 and later)

From level 4. Tested on the iPhone: IndexedDB, WebCodecs, media capture, shared and service workers are off, and web fonts other than the files on Apple's Lockdown Mode list are refused, on iOS 16 also inside SVG pictures.

| CVE | Affected | Bug | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|---|
| ⚠️ [CVE-2025-24201](https://nvd.nist.gov/vuln/detail/CVE-2025-24201) | WebGL | Out-of-Bounds Write | Web Sandbox Escape | 15.8.4, 16.7.11, 17.7.6, 18.3.2 | – | – | – | Mitigated | Source |
| [CVE-2023-32366](https://nvd.nist.gov/vuln/detail/CVE-2023-32366) | FontParser | Out-of-Bounds Write | Code Execution | 15.7.4, 16.4 | – | – | – | General hardening |  |
| [CVE-2025-43356](https://nvd.nist.gov/vuln/detail/CVE-2025-43356) | Camera, Microphone and Sensors | Cache Error | Data Exposure | 18.7, 26 | – | – | – | Blocked | Source |
| [CVE-2026-113901](https://nvd.nist.gov/vuln/detail/CVE-2026-113901) | Camera, Microphone and Sensors | Use After Free | Crash or Denial of Service | 27.2 | – | – | – | Blocked | Feature off |
| [CVE-2026-132520](https://nvd.nist.gov/vuln/detail/CVE-2026-132520) | WebKit Storage | Use After Free | Memory Corruption | 27.3 | – | – | General hardening | Blocked | Source |

### WebP structure check

From level 1. Tested on the iPhone: A malformed test file is rejected; 1696 valid files pass (on a Mac).

| CVE | Affected | Bug | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|---|
| ⚠️ [CVE-2023-41064](https://nvd.nist.gov/vuln/detail/CVE-2023-41064) | ImageIO (BLASTPASS) | Buffer Overflow | Code Execution | 15.7.9, 16.6.1 | Mitigated | Mitigated | Mitigated | Mitigated | Advisory |

### DNG structure check

From level 1. Tested on the iPhone: A file with the mismatch gets no preview in iMessage, a good one does.

| CVE | Affected | Bug | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|---|
| ⚠️ [CVE-2025-43300](https://nvd.nist.gov/vuln/detail/CVE-2025-43300) | ImageIO | Out-of-Bounds Write | Memory Corruption | 15.8.5, 16.7.12, 17.7.10, 18.6.2 | Mitigated | Mitigated | Mitigated | Mitigated | Advisory |

### No automatic previews of passes in iMessage

From level 1. Tested on the iPhone: A received pass is not sent to BlastDoor automatically; without Hisn it is. Photos, movies and contacts still get previews.

| CVE | Affected | Bug | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|---|
| ⚠️ [CVE-2023-41061](https://nvd.nist.gov/vuln/detail/CVE-2023-41061) | Wallet (BLASTPASS) | Input Validation Error | Code Execution | 16.6.1 | Mitigated | Mitigated | Mitigated | Mitigated | Advisory |

### No PDF images in web pages

From level 1. Tested on the iPhone: PDF files as images fail, also from `data:` and `blob:` addresses. Opening a PDF as a document was not tested.

| CVE | Affected | Bug | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|---|
| [CVE-2026-112610](https://nvd.nist.gov/vuln/detail/CVE-2026-112610) | CoreGraphics | Out-of-Bounds Write | Memory Corruption | 26.7.2, 27.2 | Mitigated | Mitigated | Mitigated | Mitigated | Advisory |
| [CVE-2026-112611](https://nvd.nist.gov/vuln/detail/CVE-2026-112611) | CoreGraphics | Out-of-Bounds Write | Memory Corruption | 26.7.2, 27.2 | Mitigated | Mitigated | Mitigated | Mitigated | Advisory |

### Common image formats only (up to iOS 17.1)

From level 1. Tested on the iPhone: In a test program with Hisn's media library, 13 formats decode instead of 56 (web pages at levels 1 and 2 also keep JPEG 2000). The list is meant for web pages, Messages, Mail, WhatsApp, Telegram and Signal; inside these apps it was not tried with such files, and Signal and Mail were not installed on the test device.

| CVE | Affected | Bug | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|---|
| [CVE-2026-84627](https://nvd.nist.gov/vuln/detail/CVE-2026-84627) | RawCamera | Buffer Overflow | Memory Corruption | 26.7.2, 27 | Mitigated | Mitigated | Mitigated | Mitigated | Advisory |

### Restoring from a computer blocked

From level 2. Tested on the iPhone: Apple's backup service rejects the request before it reads anything. No restore was started.

| CVE | Affected | Bug | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|---|
| [CVE-2024-44252](https://nvd.nist.gov/vuln/detail/CVE-2024-44252) | MobileBackup | Logic Error | File Access | 17.7.1, 18.1 | – | Mitigated | Mitigated | Mitigated | Advisory |
| [CVE-2024-44258](https://nvd.nist.gov/vuln/detail/CVE-2024-44258) | Managed Configuration | File or Path Error | File Access | 17.7.1, 18.1 | – | Mitigated | Mitigated | Mitigated | Advisory |
| [CVE-2024-54525](https://nvd.nist.gov/vuln/detail/CVE-2024-54525) | MobileBackup | Logic Error | File Access | 18.2 | – | Mitigated | Mitigated | Mitigated | Advisory |
| [CVE-2025-24104](https://nvd.nist.gov/vuln/detail/CVE-2025-24104) | Managed Configuration | File or Path Error | File Access | 17.7.4, 18.3 | – | Mitigated | Mitigated | Mitigated | Advisory |
| [CVE-2025-43537](https://nvd.nist.gov/vuln/detail/CVE-2025-43537) | Books | File or Path Error | File Access | 18.7.5, 26.2 | – | Mitigated | Mitigated | Mitigated | Advisory |

### USDZ and Reality previews blocked

From level 2. Tested on the iPhone: Quick Look's two extensions for 3D files, which take USDZ, Reality and object capture files, return "not supported" before the file is opened. A thumbnail of a USDZ file was refused; the full-screen viewer was not tried. Other 3D formats do not go through these extensions.

| CVE | Affected | Bug | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|---|
| [CVE-2021-30911](https://nvd.nist.gov/vuln/detail/CVE-2021-30911) | Model I/O | Out-of-Bounds Read | Memory Disclosure | 15.1 | – | General hardening | General hardening | General hardening |  |
| [CVE-2021-30929](https://nvd.nist.gov/vuln/detail/CVE-2021-30929) | Model I/O | Out-of-Bounds Write | Memory Disclosure | 15.2 | – | General hardening | General hardening | General hardening |  |
| [CVE-2021-30940](https://nvd.nist.gov/vuln/detail/CVE-2021-30940) | Model I/O | Buffer Overflow | Memory Disclosure | 15.2 | – | General hardening | General hardening | General hardening |  |
| [CVE-2021-30941](https://nvd.nist.gov/vuln/detail/CVE-2021-30941) | Model I/O | Buffer Overflow | Memory Disclosure | 15.2 | – | General hardening | General hardening | General hardening |  |
| [CVE-2021-30971](https://nvd.nist.gov/vuln/detail/CVE-2021-30971) | Model I/O | Out-of-Bounds Write | Code Execution | 15.2 | – | General hardening | General hardening | General hardening |  |
| [CVE-2021-30973](https://nvd.nist.gov/vuln/detail/CVE-2021-30973) | Model I/O | Out-of-Bounds Read | Data Exposure | 15.2 | – | General hardening | General hardening | General hardening |  |
| [CVE-2021-30979](https://nvd.nist.gov/vuln/detail/CVE-2021-30979) | Model I/O | Buffer Overflow | Code Execution | 15.2 | – | General hardening | General hardening | General hardening |  |
| [CVE-2022-42810](https://nvd.nist.gov/vuln/detail/CVE-2022-42810) | Model I/O | Memory Error | Memory Disclosure | 15.7.1, 16.1 | – | General hardening | General hardening | General hardening |  |
| [CVE-2023-27949](https://nvd.nist.gov/vuln/detail/CVE-2023-27949) | Model I/O | Out-of-Bounds Read | Code Execution | 15.7.4 | – | General hardening | General hardening | General hardening |  |
| [CVE-2023-32368](https://nvd.nist.gov/vuln/detail/CVE-2023-32368) | Model I/O | Out-of-Bounds Read | Memory Disclosure | 16.5 | – | General hardening | General hardening | General hardening |  |
| [CVE-2024-44126](https://nvd.nist.gov/vuln/detail/CVE-2024-44126) | ARKit | Not Published | Memory Corruption | 17.7, 18 | – | General hardening | General hardening | General hardening |  |
| [CVE-2025-24127](https://nvd.nist.gov/vuln/detail/CVE-2025-24127) | ARKit | Not Published | Crash or Denial of Service | 17.7.4, 18.3 | – | General hardening | General hardening | General hardening |  |
| [CVE-2025-31281](https://nvd.nist.gov/vuln/detail/CVE-2025-31281) | Model I/O | Input Validation Error | Crash or Denial of Service | 18.6 | – | General hardening | General hardening | General hardening |  |
| [CVE-2025-43221](https://nvd.nist.gov/vuln/detail/CVE-2025-43221) | Model I/O | Out-of-Bounds Access | Memory Corruption | 18.6 | – | General hardening | General hardening | General hardening |  |
| [CVE-2025-43224](https://nvd.nist.gov/vuln/detail/CVE-2025-43224) | Model I/O | Out-of-Bounds Access | Memory Corruption | 18.6 | – | General hardening | General hardening | General hardening |  |
| [CVE-2025-43383](https://nvd.nist.gov/vuln/detail/CVE-2025-43383) | Model I/O | Out-of-Bounds Access | Memory Corruption | 18.7.2, 26.1 | – | General hardening | General hardening | General hardening |  |
| [CVE-2025-43384](https://nvd.nist.gov/vuln/detail/CVE-2025-43384) | Model I/O | Out-of-Bounds Access | Memory Corruption | 18.7.2, 26.1 | – | General hardening | General hardening | General hardening |  |
| [CVE-2025-43385](https://nvd.nist.gov/vuln/detail/CVE-2025-43385) | Model I/O | Out-of-Bounds Access | Memory Corruption | 18.7.2, 26.1 | – | General hardening | General hardening | General hardening |  |
| [CVE-2025-43386](https://nvd.nist.gov/vuln/detail/CVE-2025-43386) | Model I/O | Out-of-Bounds Access | Memory Corruption | 18.7.2, 26.1 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-28940](https://nvd.nist.gov/vuln/detail/CVE-2026-28940) | Model I/O | Memory Error | Memory Corruption | 18.7.9, 26.5 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-28941](https://nvd.nist.gov/vuln/detail/CVE-2026-28941) | Model I/O | Not Published | Memory Disclosure | 18.7.9 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-28966](https://nvd.nist.gov/vuln/detail/CVE-2026-28966) | RealityKit | Out-of-Bounds Write | Crash or Denial of Service | 26.7, 27 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-43729](https://nvd.nist.gov/vuln/detail/CVE-2026-43729) | Model I/O | Memory Error | Memory Corruption | 18.7.10, 26.6 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-43733](https://nvd.nist.gov/vuln/detail/CVE-2026-43733) | Model I/O | Memory Error | Memory Corruption | 18.7.10, 26.6 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-64722](https://nvd.nist.gov/vuln/detail/CVE-2026-64722) | Model I/O | Buffer Overflow | Memory Disclosure | 18.7.10, 26.6 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-84497](https://nvd.nist.gov/vuln/detail/CVE-2026-84497) | Model I/O | Buffer Overflow | Crash or Denial of Service | 26.7, 27 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-84532](https://nvd.nist.gov/vuln/detail/CVE-2026-84532) | RealityKit | Out-of-Bounds Read | Memory Disclosure | 26.7, 27 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-112413](https://nvd.nist.gov/vuln/detail/CVE-2026-112413) | Model I/O | Out-of-Bounds Read | Crash or Denial of Service | 26.7.2, 27.2 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-112449](https://nvd.nist.gov/vuln/detail/CVE-2026-112449) | Model I/O | Integer Overflow | Memory Corruption | 26.7.2, 27.2 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-112461](https://nvd.nist.gov/vuln/detail/CVE-2026-112461) | Model I/O | Out-of-Bounds Write | Memory Corruption | 26.7.2, 27.2 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-112485](https://nvd.nist.gov/vuln/detail/CVE-2026-112485) | Model I/O | Memory Error | Memory Corruption | 27.2 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-112486](https://nvd.nist.gov/vuln/detail/CVE-2026-112486) | Model I/O | Out-of-Bounds Write | Crash or Denial of Service | 26.7.2, 27.2 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-112491](https://nvd.nist.gov/vuln/detail/CVE-2026-112491) | RealityKit | Out-of-Bounds Read | Crash or Denial of Service | 26.7.2, 27.2 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-112565](https://nvd.nist.gov/vuln/detail/CVE-2026-112565) | Model I/O | Integer Overflow | Memory Corruption | 26.7, 27.2 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-113893](https://nvd.nist.gov/vuln/detail/CVE-2026-113893) | Model I/O | Out-of-Bounds Write | Crash or Denial of Service | 26.7.4, 27.3 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-113953](https://nvd.nist.gov/vuln/detail/CVE-2026-113953) | Model I/O | Integer Overflow | Crash or Denial of Service | 27.2 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-113959](https://nvd.nist.gov/vuln/detail/CVE-2026-113959) | Model I/O | Out-of-Bounds Write | Memory Corruption | 27.3 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-113999](https://nvd.nist.gov/vuln/detail/CVE-2026-113999) | Model I/O | Out-of-Bounds Write | Crash or Denial of Service | 27.3 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-132305](https://nvd.nist.gov/vuln/detail/CVE-2026-132305) | RealityKit | Integer Overflow | Memory Corruption | 27.3 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-132313](https://nvd.nist.gov/vuln/detail/CVE-2026-132313) | Model I/O | Integer Overflow | Memory Corruption | 26.7.4, 27.3 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-132314](https://nvd.nist.gov/vuln/detail/CVE-2026-132314) | Model I/O | Out-of-Bounds Read | Memory Disclosure | 26.7.4, 27.3 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-132323](https://nvd.nist.gov/vuln/detail/CVE-2026-132323) | Model I/O | Out-of-Bounds Write | Memory Corruption | 26.7.4, 27.3 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-132330](https://nvd.nist.gov/vuln/detail/CVE-2026-132330) | Model I/O | Out-of-Bounds Read | Crash or Denial of Service | 26.7.4, 27.3 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-132436](https://nvd.nist.gov/vuln/detail/CVE-2026-132436) | Model I/O | Out-of-Bounds Write | Code Execution | 26.7.4, 27.3 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-132552](https://nvd.nist.gov/vuln/detail/CVE-2026-132552) | Model I/O | Out-of-Bounds Write | Crash or Denial of Service | 26.7.4, 27.3 | – | General hardening | General hardening | General hardening |  |
| [CVE-2026-145430](https://nvd.nist.gov/vuln/detail/CVE-2026-145430) | Model I/O | Out-of-Bounds Read | Crash or Denial of Service | 27.3 | – | General hardening | General hardening | General hardening |  |

### No Siri, Today View or Search on the Lock Screen

From level 4. Tested on the iPhone: Apple's own two settings are off, the same as turning them off in Settings. What a locked iPhone then offers was not tried.

| CVE | Affected | Bug | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|---|
| [CVE-2021-30875](https://nvd.nist.gov/vuln/detail/CVE-2021-30875) | Siri | Lock Screen Error | Lock Screen or Physical Access | 15.1 | – | – | – | General hardening |  |
| [CVE-2022-22599](https://nvd.nist.gov/vuln/detail/CVE-2022-22599) | Siri | Permission Error | Lock Screen or Physical Access | 15.4 | – | – | – | Mitigated | Advisory |
| [CVE-2022-32870](https://nvd.nist.gov/vuln/detail/CVE-2022-32870) | Siri | Logic Error | Lock Screen or Physical Access | 16 | – | – | – | Mitigated | Advisory |
| [CVE-2022-32871](https://nvd.nist.gov/vuln/detail/CVE-2022-32871) | Siri | Logic Error | Lock Screen or Physical Access | 16 | – | – | – | Mitigated | Advisory |
| [CVE-2023-32394](https://nvd.nist.gov/vuln/detail/CVE-2023-32394) | Siri | Not Published | Lock Screen or Physical Access | 16.5 | – | – | – | General hardening |  |
| [CVE-2023-41982](https://nvd.nist.gov/vuln/detail/CVE-2023-41982) | Siri | Lock Screen Error | Lock Screen or Physical Access | 16.7.2, 17.1 | – | – | – | Mitigated | Advisory |
| [CVE-2023-41988](https://nvd.nist.gov/vuln/detail/CVE-2023-41988) | Siri | Lock Screen Error | Lock Screen or Physical Access | 17.1 | – | – | – | Mitigated | Advisory |
| [CVE-2023-41997](https://nvd.nist.gov/vuln/detail/CVE-2023-41997) | Siri | Lock Screen Error | Lock Screen or Physical Access | 16.7.2, 17.1 | – | – | – | Mitigated | Advisory |
| [CVE-2023-42897](https://nvd.nist.gov/vuln/detail/CVE-2023-42897) | Siri | Not Published | Lock Screen or Physical Access | 17.2 | – | – | – | Mitigated | Advisory |
| [CVE-2024-23289](https://nvd.nist.gov/vuln/detail/CVE-2024-23289) | Siri | Lock Screen Error | Lock Screen or Physical Access | 16.7.6, 17.4 | – | – | – | Mitigated | Advisory |
| [CVE-2024-23293](https://nvd.nist.gov/vuln/detail/CVE-2024-23293) | Siri | Not Published | Lock Screen or Physical Access | 17.4 | – | – | – | Mitigated | Advisory |
| [CVE-2024-27819](https://nvd.nist.gov/vuln/detail/CVE-2024-27819) | Siri | Lock Screen Error | Lock Screen or Physical Access | 17.5 | – | – | – | General hardening |  |
| [CVE-2024-40813](https://nvd.nist.gov/vuln/detail/CVE-2024-40813) | Phone | Lock Screen Error | Lock Screen or Physical Access | 17.6 | – | – | – | Mitigated | Advisory |
| [CVE-2024-40818](https://nvd.nist.gov/vuln/detail/CVE-2024-40818) | Siri | Lock Screen Error | Lock Screen or Physical Access | 16.7.9, 17.6 | – | – | – | Mitigated | Advisory |
| [CVE-2024-40822](https://nvd.nist.gov/vuln/detail/CVE-2024-40822) | Siri | Lock Screen Error | Lock Screen or Physical Access | 16.7.9, 17.6 | – | – | – | General hardening |  |
| [CVE-2024-40840](https://nvd.nist.gov/vuln/detail/CVE-2024-40840) | Accessibility | Not Published | Lock Screen or Physical Access | 18 | – | – | – | Mitigated | Advisory |
| [CVE-2024-40851](https://nvd.nist.gov/vuln/detail/CVE-2024-40851) | Siri | Lock Screen Error | Lock Screen or Physical Access | 18.1 | – | – | – | General hardening |  |
| [CVE-2024-40853](https://nvd.nist.gov/vuln/detail/CVE-2024-40853) | Siri | Lock Screen Error | Unauthorized Action | 18 | – | – | – | Mitigated | Advisory |
| [CVE-2024-44139](https://nvd.nist.gov/vuln/detail/CVE-2024-44139) | Siri | Not Published | Lock Screen or Physical Access | 18 | – | – | – | General hardening |  |
| [CVE-2024-44179](https://nvd.nist.gov/vuln/detail/CVE-2024-44179) | Siri | Lock Screen Error | Lock Screen or Physical Access | 17.7, 18 | – | – | – | General hardening |  |
| [CVE-2024-44180](https://nvd.nist.gov/vuln/detail/CVE-2024-44180) | Siri | Not Published | Lock Screen or Physical Access | 18 | – | – | – | General hardening |  |
| [CVE-2024-44235](https://nvd.nist.gov/vuln/detail/CVE-2024-44235) | Spotlight | Not Published | Lock Screen or Physical Access | 18.1 | – | – | – | General hardening |  |
| [CVE-2024-44251](https://nvd.nist.gov/vuln/detail/CVE-2024-44251) | Spotlight | Not Published | Lock Screen or Physical Access | 18.1 | – | – | – | General hardening |  |
| [CVE-2024-54470](https://nvd.nist.gov/vuln/detail/CVE-2024-54470) | Siri | Logic Error | Lock Screen or Physical Access | 17.7.1, 18.1 | – | – | – | General hardening |  |
| [CVE-2025-24198](https://nvd.nist.gov/vuln/detail/CVE-2025-24198) | Siri | Lock Screen Error | Lock Screen or Physical Access | 17.7.6, 18.4 | – | – | – | Mitigated | Advisory |
| [CVE-2025-30436](https://nvd.nist.gov/vuln/detail/CVE-2025-30436) | Siri | Lock Screen Error | Unauthorized Action | 18.4 | – | – | – | Mitigated | Advisory |
| [CVE-2025-43418](https://nvd.nist.gov/vuln/detail/CVE-2025-43418) | Spotlight | Lock Screen Error | Lock Screen or Physical Access | 18.7.2, 26.1 | – | – | – | General hardening |  |
| [CVE-2026-28856](https://nvd.nist.gov/vuln/detail/CVE-2026-28856) | Siri | Authentication Error | Lock Screen or Physical Access | 26.4 | – | – | – | General hardening |  |
| [CVE-2026-84614](https://nvd.nist.gov/vuln/detail/CVE-2026-84614) | Siri | Logic Error | Lock Screen or Physical Access | 26.7.2, 27 | – | – | – | General hardening |  |

### JIT off: bugs in JIT code only

From level 3. Tested on the iPhone: The web process has no RWX memory, so no JIT runs. That each of these bugs is only in code that a JIT runs or creates, which the interpreter does not have, comes from the fix commits, not from a test.

| CVE | Affected | Bug | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|---|
| [CVE-2024-27808](https://nvd.nist.gov/vuln/detail/CVE-2024-27808) | JavaScript Engine | Memory Error | Code Execution | 17.5 | – | – | Blocked | Blocked | Feature off |
| [CVE-2025-24264](https://nvd.nist.gov/vuln/detail/CVE-2025-24264) | Baseline JIT | Memory Error | Crash or Denial of Service | 17.7.6, 18.4 | – | – | Blocked | Blocked | Feature off |
| [CVE-2025-30427](https://nvd.nist.gov/vuln/detail/CVE-2025-30427) | Baseline JIT | Use After Free | Crash or Denial of Service | 17.7.6, 18.4 | – | – | Blocked | Blocked | Feature off |
| [CVE-2025-43265](https://nvd.nist.gov/vuln/detail/CVE-2025-43265) | Regular Expressions | Out-of-Bounds Read | Memory Disclosure | 18.6 | – | – | Blocked | Blocked | Source |
| [CVE-2025-43536](https://nvd.nist.gov/vuln/detail/CVE-2025-43536) | JavaScript Engine | Use After Free | Crash or Denial of Service | 18.7.3, 26.2 | – | – | Blocked | Blocked | Feature off |
| [CVE-2026-43740](https://nvd.nist.gov/vuln/detail/CVE-2026-43740) | Regular Expressions | Memory Error | Memory Disclosure | 26.5.2 | – | – | Blocked | Blocked | Source |
| [CVE-2026-65340](https://nvd.nist.gov/vuln/detail/CVE-2026-65340) | Regular Expressions | Not Published | Crash or Denial of Service | 18.7.10, 26.6.1 | – | – | Blocked | Blocked | Source |
| [CVE-2026-132406](https://nvd.nist.gov/vuln/detail/CVE-2026-132406) | Regular Expressions | Not Published | Memory Corruption | 27.3 | – | – | Blocked | Blocked | Feature off |

### No JIT and no RWX memory

From level 3. Tested on the iPhone: The web process has no RWX memory. Exploits commonly use it, but that shows nothing about a particular bug: unless there is evidence about the CVE, this counts only as general hardening.

| CVE | Affected | Bug | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|---|
| ⚠️ [CVE-2021-30952](https://nvd.nist.gov/vuln/detail/CVE-2021-30952) | WebKit | Integer Overflow | Code Execution | 15.2 | Detection Only | Detection Only | General hardening | General hardening |  |
| ⚠️ [CVE-2022-32893](https://nvd.nist.gov/vuln/detail/CVE-2022-32893) | JavaScript Engine | Out-of-Bounds Write | Code Execution | 15.6.1 | – | – | General hardening | General hardening |  |
| ⚠️ [CVE-2023-28205](https://nvd.nist.gov/vuln/detail/CVE-2023-28205) | JavaScript Engine | Use After Free | Code Execution | 15.7.5, 16.4.1 | – | – | General hardening | General hardening |  |
| ⚠️ [CVE-2023-43000](https://nvd.nist.gov/vuln/detail/CVE-2023-43000) | JavaScript Engine | Use After Free | Memory Corruption | 15.8.7, 16.6 | Detection Only | Detection Only | General hardening | General hardening |  |
| ⚠️ [CVE-2024-27834](https://nvd.nist.gov/vuln/detail/CVE-2024-27834) | JavaScript Engine | Not Published | Security Check Bypass | 16.7.8, 17.5 | – | – | Mitigated | Mitigated | Source |
| ⚠️ [CVE-2025-31277](https://nvd.nist.gov/vuln/detail/CVE-2025-31277) | JavaScript Engine | Memory Error | Memory Corruption | 18.6 | Detection Only | Detection Only | General hardening | General hardening |  |
| [CVE-2021-30889](https://nvd.nist.gov/vuln/detail/CVE-2021-30889) | WebKit | Buffer Overflow | Code Execution | 15.1 | – | – | General hardening | General hardening |  |
| [CVE-2021-30934](https://nvd.nist.gov/vuln/detail/CVE-2021-30934) | WebKit | Buffer Overflow | Code Execution | 15.2 | – | – | General hardening | General hardening |  |
| [CVE-2021-30936](https://nvd.nist.gov/vuln/detail/CVE-2021-30936) | WebKit | Use After Free | Code Execution | 15.2 | – | – | General hardening | General hardening |  |
| [CVE-2021-30951](https://nvd.nist.gov/vuln/detail/CVE-2021-30951) | WebKit | Use After Free | Code Execution | 15.2 | – | – | General hardening | General hardening |  |
| [CVE-2021-30953](https://nvd.nist.gov/vuln/detail/CVE-2021-30953) | WebKit | Out-of-Bounds Read | Code Execution | 15.2 | – | – | General hardening | General hardening |  |
| [CVE-2021-30984](https://nvd.nist.gov/vuln/detail/CVE-2021-30984) | WebKit | Race Condition | Code Execution | 15.2 | – | – | General hardening | General hardening |  |
| [CVE-2022-22590](https://nvd.nist.gov/vuln/detail/CVE-2022-22590) | WebKit | Use After Free | Code Execution | 15.3 | – | – | General hardening | General hardening |  |
| [CVE-2022-22624](https://nvd.nist.gov/vuln/detail/CVE-2022-22624) | WebKit | Use After Free | Code Execution | 15.4 | – | – | General hardening | General hardening |  |
| [CVE-2022-22628](https://nvd.nist.gov/vuln/detail/CVE-2022-22628) | Page Content (DOM) | Use After Free | Code Execution | 15.4 | – | – | General hardening | General hardening |  |
| [CVE-2022-26710](https://nvd.nist.gov/vuln/detail/CVE-2022-26710) | Accessibility of Websites | Use After Free | Code Execution | 15.5 | – | – | General hardening | General hardening |  |
| [CVE-2022-32863](https://nvd.nist.gov/vuln/detail/CVE-2022-32863) | WebKit | Memory Error | Code Execution | 15.6 | – | – | General hardening | General hardening |  |
| [CVE-2022-32885](https://nvd.nist.gov/vuln/detail/CVE-2022-32885) | WebKit | Memory Error | Code Execution | 15.6 | – | – | General hardening | General hardening |  |
| [CVE-2022-42826](https://nvd.nist.gov/vuln/detail/CVE-2022-42826) | WebKit | Use After Free | Code Execution | 16.1 | – | – | General hardening | General hardening |  |
| [CVE-2022-42867](https://nvd.nist.gov/vuln/detail/CVE-2022-42867) | WebKit | Use After Free | Code Execution | 16.2 | – | – | General hardening | General hardening |  |
| [CVE-2022-46691](https://nvd.nist.gov/vuln/detail/CVE-2022-46691) | WebKit | Denial of Service | Code Execution | 15.7.2, 16.2 | – | – | General hardening | General hardening |  |
| [CVE-2022-46696](https://nvd.nist.gov/vuln/detail/CVE-2022-46696) | WebKit | Memory Error | Code Execution | 16.2 | – | – | General hardening | General hardening |  |
| [CVE-2022-46699](https://nvd.nist.gov/vuln/detail/CVE-2022-46699) | WebKit | Memory Error | Code Execution | 16.2 | – | – | General hardening | General hardening |  |
| [CVE-2022-46700](https://nvd.nist.gov/vuln/detail/CVE-2022-46700) | JavaScript Engine | Memory Error | Code Execution | 15.7.2, 16.2 | – | – | General hardening | General hardening |  |
| [CVE-2023-23517](https://nvd.nist.gov/vuln/detail/CVE-2023-23517) | Streams | Memory Error | Code Execution | 16.3 | – | – | General hardening | General hardening |  |
| [CVE-2023-23518](https://nvd.nist.gov/vuln/detail/CVE-2023-23518) | Streams | Memory Error | Code Execution | 16.3 | – | – | General hardening | General hardening |  |
| [CVE-2023-32393](https://nvd.nist.gov/vuln/detail/CVE-2023-32393) | WebKit | Memory Error | Code Execution | 16.3 | – | – | General hardening | General hardening |  |
| [CVE-2023-38600](https://nvd.nist.gov/vuln/detail/CVE-2023-38600) | JavaScript Engine | Not Published | Code Execution | 16.6 | – | – | General hardening | General hardening |  |
| [CVE-2023-39434](https://nvd.nist.gov/vuln/detail/CVE-2023-39434) | WebKit Processes | Use After Free | Code Execution | 17 | – | – | General hardening | General hardening |  |
| [CVE-2023-40414](https://nvd.nist.gov/vuln/detail/CVE-2023-40414) | SVG | Use After Free | Code Execution | 17 | – | – | General hardening | General hardening |  |
| [CVE-2023-42852](https://nvd.nist.gov/vuln/detail/CVE-2023-42852) | Regular Expressions | Logic Error | Code Execution | 16.7.2, 17.1 | – | – | General hardening | General hardening |  |
| [CVE-2023-42866](https://nvd.nist.gov/vuln/detail/CVE-2023-42866) | WebKit | Memory Error | Code Execution | 16.6 | – | – | General hardening | General hardening |  |
| [CVE-2023-42875](https://nvd.nist.gov/vuln/detail/CVE-2023-42875) | Accessibility of Websites | Memory Error | Code Execution | 17 | – | – | General hardening | General hardening |  |
| [CVE-2023-42950](https://nvd.nist.gov/vuln/detail/CVE-2023-42950) | WebKit | Use After Free | Code Execution | 17.2 | – | – | General hardening | General hardening |  |
| [CVE-2023-42970](https://nvd.nist.gov/vuln/detail/CVE-2023-42970) | Accessibility of Websites | Use After Free | Code Execution | 17 | – | – | General hardening | General hardening |  |
| [CVE-2024-23213](https://nvd.nist.gov/vuln/detail/CVE-2024-23213) | Video and Audio Playback | Memory Error | Code Execution | 16.7.5, 17.3 | – | – | General hardening | General hardening |  |
| [CVE-2024-27820](https://nvd.nist.gov/vuln/detail/CVE-2024-27820) | WebKit Web Inspector | Memory Error | Code Execution | 16.7.8, 17.5 | – | – | General hardening | General hardening |  |
| [CVE-2024-27856](https://nvd.nist.gov/vuln/detail/CVE-2024-27856) | Page Content (DOM) | Not Published | Code Execution | 16.7.8, 17.5 | – | – | General hardening | General hardening |  |
| [CVE-2024-54534](https://nvd.nist.gov/vuln/detail/CVE-2024-54534) | Page Content (DOM) | Memory Error | Memory Corruption | 17.7.6, 18.2 | – | – | General hardening | General hardening |  |
| [CVE-2025-24223](https://nvd.nist.gov/vuln/detail/CVE-2025-24223) | WebKit | Memory Error | Memory Corruption | 18.5 | – | – | General hardening | General hardening |  |
| [CVE-2025-31223](https://nvd.nist.gov/vuln/detail/CVE-2025-31223) | JavaScript Engine | Not Published | Memory Corruption | 18.5 | – | – | General hardening | General hardening |  |
| [CVE-2025-31273](https://nvd.nist.gov/vuln/detail/CVE-2025-31273) | JavaScript Engine | Memory Error | Memory Corruption | 18.6 | – | – | General hardening | General hardening |  |
| [CVE-2025-43433](https://nvd.nist.gov/vuln/detail/CVE-2025-43433) | WebKit | Memory Error | Memory Corruption | 18.7.2, 26.1 | – | – | General hardening | General hardening |  |
| [CVE-2026-43705](https://nvd.nist.gov/vuln/detail/CVE-2026-43705) | Streams | Type Confusion | Memory Corruption | 18.7.10, 26.5.2 | – | – | General hardening | General hardening |  |
| [CVE-2026-43715](https://nvd.nist.gov/vuln/detail/CVE-2026-43715) | CSS and Page Layout | Use After Free | Memory Corruption | 26.5.2 | – | – | General hardening | General hardening |  |
| [CVE-2026-65341](https://nvd.nist.gov/vuln/detail/CVE-2026-65341) | SVG | Memory Error | Memory Corruption | 18.7.10, 26.6.1 | – | – | General hardening | General hardening |  |
| [CVE-2026-112626](https://nvd.nist.gov/vuln/detail/CVE-2026-112626) | WebKit JavaScript Bindings | Use After Free | Code Execution | 26.7.2, 27.2 | – | – | General hardening | General hardening |  |
| [CVE-2026-112637](https://nvd.nist.gov/vuln/detail/CVE-2026-112637) | WebKit Canvas | Use After Free | Code Execution | 27.2 | – | – | General hardening | General hardening |  |
| [CVE-2026-112640](https://nvd.nist.gov/vuln/detail/CVE-2026-112640) | CSS and Page Layout | Use After Free | Memory Corruption | 26.7.2, 27.2 | – | – | General hardening | General hardening |  |
| [CVE-2026-112651](https://nvd.nist.gov/vuln/detail/CVE-2026-112651) | CSS and Page Layout | Use After Free | Code Execution | 26.7.2, 27.2 | – | – | General hardening | General hardening |  |
| [CVE-2026-112655](https://nvd.nist.gov/vuln/detail/CVE-2026-112655) | Animations | Use After Free | Code Execution | 26.7.2, 27.2 | – | – | General hardening | General hardening |  |
| [CVE-2026-112697](https://nvd.nist.gov/vuln/detail/CVE-2026-112697) | CSS and Page Layout | Use After Free | Code Execution | 26.7.2, 27.2 | – | – | General hardening | General hardening |  |
| [CVE-2026-113949](https://nvd.nist.gov/vuln/detail/CVE-2026-113949) | Streams | Type Confusion | Memory Corruption | 26.7.2, 27.2 | – | – | General hardening | General hardening |  |
| [CVE-2026-132415](https://nvd.nist.gov/vuln/detail/CVE-2026-132415) | WebKit | Use After Free | Memory Corruption | 27.3 | – | – | General hardening | General hardening |  |
| [CVE-2026-132509](https://nvd.nist.gov/vuln/detail/CVE-2026-132509) | SVG | Out-of-Bounds Read | Memory Corruption | 27.3 | – | – | General hardening | General hardening |  |
| [CVE-2026-132512](https://nvd.nist.gov/vuln/detail/CVE-2026-132512) | Page Content (DOM) | Out-of-Bounds Write | Memory Corruption | 27.3 | – | – | General hardening | General hardening |  |
| [CVE-2026-132515](https://nvd.nist.gov/vuln/detail/CVE-2026-132515) | JavaScript Engine | Buffer Overflow | Memory Corruption | 27.3 | – | – | General hardening | General hardening |  |
| [CVE-2026-132517](https://nvd.nist.gov/vuln/detail/CVE-2026-132517) | JavaScript Engine | Type Confusion | Memory Corruption | 27.3 | – | – | General hardening | General hardening |  |
| [CVE-2026-132521](https://nvd.nist.gov/vuln/detail/CVE-2026-132521) | WebKit Storage | Use After Free | Memory Corruption | 27.3 | – | – | General hardening | General hardening |  |
| [CVE-2026-145377](https://nvd.nist.gov/vuln/detail/CVE-2026-145377) | CSS and Page Layout | Use After Free | Memory Corruption | 27.3 | – | – | General hardening | General hardening |  |
| [CVE-2026-145409](https://nvd.nist.gov/vuln/detail/CVE-2026-145409) | WebKit | Use After Free | Memory Corruption | 26.7.4, 27.3 | – | – | General hardening | General hardening |  |
| [CVE-2026-145410](https://nvd.nist.gov/vuln/detail/CVE-2026-145410) | Animations | Use After Free | Memory Corruption | 26.7.4, 27.3 | – | – | General hardening | General hardening |  |

### Traces only (`hisnctl scan`)

From level 1. Not tested on a device with planted traces; the search for file paths and file hashes is tested on a Mac. Published domains and text markers are not searched.

| CVE | Affected | Bug | Impact | Fixed in iOS | Level 1 | Level 2 | Level 3 | Level 4 | Evidence |
|---|---|---|---|---|---|---|---|---|---|
| ⚠️ [CVE-2023-32409](https://nvd.nist.gov/vuln/detail/CVE-2023-32409) | WebGPU | Out-of-Bounds Access | Web Sandbox Escape | 15.7.8, 16.5 | Detection Only | Detection Only | Detection Only | Detection Only |  |
| ⚠️ [CVE-2023-32434](https://nvd.nist.gov/vuln/detail/CVE-2023-32434) | Kernel | Integer Overflow | Kernel Code Execution | 15.7.7, 16.5.1 | Detection Only | Detection Only | Detection Only | Detection Only |  |
| ⚠️ [CVE-2023-38606](https://nvd.nist.gov/vuln/detail/CVE-2023-38606) | Kernel | Not Published | Kernel Memory Access | 15.7.8, 16.6 | Detection Only | Detection Only | Detection Only | Detection Only |  |
| ⚠️ [CVE-2023-41974](https://nvd.nist.gov/vuln/detail/CVE-2023-41974) | Kernel | Use After Free | Kernel Code Execution | 15.8.7, 17 | Detection Only | Detection Only | Detection Only | Detection Only |  |
| ⚠️ [CVE-2024-23225](https://nvd.nist.gov/vuln/detail/CVE-2024-23225) | Kernel | Memory Error | Security Check Bypass | 16.7.6, 17.4 | Detection Only | Detection Only | Detection Only | Detection Only |  |
| ⚠️ [CVE-2024-23296](https://nvd.nist.gov/vuln/detail/CVE-2024-23296) | RTKit | Memory Error | Security Check Bypass | 16.7.8, 17.4 | Detection Only | Detection Only | Detection Only | Detection Only |  |
| ⚠️ [CVE-2025-43510](https://nvd.nist.gov/vuln/detail/CVE-2025-43510) | Kernel | Memory Error | Memory Corruption | 18.7.2, 26.1 | Detection Only | Detection Only | Detection Only | Detection Only |  |
| ⚠️ [CVE-2025-43520](https://nvd.nist.gov/vuln/detail/CVE-2025-43520) | Kernel | Memory Error | Kernel Memory Access | 18.7.2, 26.1 | Detection Only | Detection Only | Detection Only | Detection Only |  |
| ⚠️ [CVE-2026-20700](https://nvd.nist.gov/vuln/detail/CVE-2026-20700) | dyld | Memory Error | Code Execution | 26.3 | Detection Only | Detection Only | Detection Only | Detection Only |  |

## Exploited in the wild and not covered on iOS 16.5

Only an iOS update fixes these. General hardening, where there is some, is not counted.

| CVE | Affected | Bug | Impact | Fixed in iOS |
|---|---|---|---|---|
| ⚠️ [CVE-2023-32434](https://nvd.nist.gov/vuln/detail/CVE-2023-32434) | Kernel | Integer Overflow | Kernel Code Execution | 15.7.7, 16.5.1 |
| ⚠️ [CVE-2023-38606](https://nvd.nist.gov/vuln/detail/CVE-2023-38606) | Kernel | Not Published | Kernel Memory Access | 15.7.8, 16.6 |
| ⚠️ [CVE-2023-41974](https://nvd.nist.gov/vuln/detail/CVE-2023-41974) | Kernel | Use After Free | Kernel Code Execution | 15.8.7, 17 |
| ⚠️ [CVE-2023-41991](https://nvd.nist.gov/vuln/detail/CVE-2023-41991) | Security | Signature Check Error | Security Check Bypass | 16.7, 17.0.1 |
| ⚠️ [CVE-2023-41992](https://nvd.nist.gov/vuln/detail/CVE-2023-41992) | Kernel | Not Published | Privilege Escalation | 16.7, 17.0.1 |
| ⚠️ [CVE-2023-42824](https://nvd.nist.gov/vuln/detail/CVE-2023-42824) | Kernel | Not Published | Privilege Escalation | 16.7.1, 17.0.3 |
| ⚠️ [CVE-2023-42916](https://nvd.nist.gov/vuln/detail/CVE-2023-42916) | WebKit | Out-of-Bounds Read | Data Exposure | 15.8.1, 16.7.3, 17.1.2 |
| ⚠️ [CVE-2023-43000](https://nvd.nist.gov/vuln/detail/CVE-2023-43000) | JavaScript Engine | Use After Free | Memory Corruption | 15.8.7, 16.6 |
| ⚠️ [CVE-2023-43010](https://nvd.nist.gov/vuln/detail/CVE-2023-43010) | WebKit | Memory Error | Memory Corruption | 15.8.7, 16.7.15, 17.2 |
| ⚠️ [CVE-2024-23225](https://nvd.nist.gov/vuln/detail/CVE-2024-23225) | Kernel | Memory Error | Security Check Bypass | 16.7.6, 17.4 |
| ⚠️ [CVE-2024-23296](https://nvd.nist.gov/vuln/detail/CVE-2024-23296) | RTKit | Memory Error | Security Check Bypass | 16.7.8, 17.4 |
| ⚠️ [CVE-2024-44309](https://nvd.nist.gov/vuln/detail/CVE-2024-44309) | Cookies | Website Isolation Error | Cross-Site Access or Script Injection | 17.7.2, 18.1.1 |
| ⚠️ [CVE-2025-24085](https://nvd.nist.gov/vuln/detail/CVE-2025-24085) | CoreMedia | Use After Free | Privilege Escalation | 17.7.6, 18.3 |
| ⚠️ [CVE-2025-31200](https://nvd.nist.gov/vuln/detail/CVE-2025-31200) | CoreAudio | Out-of-Bounds Access | Code Execution | 18.4.1 |
| ⚠️ [CVE-2025-31201](https://nvd.nist.gov/vuln/detail/CVE-2025-31201) | RPAC | Not Published | Security Check Bypass | 18.4.1 |
| ⚠️ [CVE-2025-43510](https://nvd.nist.gov/vuln/detail/CVE-2025-43510) | Kernel | Memory Error | Memory Corruption | 18.7.2, 26.1 |
| ⚠️ [CVE-2025-43520](https://nvd.nist.gov/vuln/detail/CVE-2025-43520) | Kernel | Memory Error | Kernel Memory Access | 18.7.2, 26.1 |
| ⚠️ [CVE-2026-20700](https://nvd.nist.gov/vuln/detail/CVE-2026-20700) | dyld | Memory Error | Code Execution | 26.3 |

[Hisn](../README.md) · [CVE list](COVERAGE.md) · [Supported versions](VERSIONS.md) · **Design** · [Testing](TESTING.md) · [Adding a patch](ADDING_A_FIX.md) · [CVE database](../db/README.md)

# Design

Hisn consists of small dylibs that are injected into a few processes, and `hisnctl`, a root tool that only runs when it is called. The dylibs mostly use switches that Apple already built into iOS. Hisn does not touch the kernel, has no always-running daemon and contains no exploit code. Measured values are from an iPhone 14 with iOS 16.5 and Dopamine 3.0.13.

## Components

| Folder | Contents | Runs in |
|---|---|---|
| `web/` | HisnWeb.dylib | WebContent processes of Safari and other apps |
| `media/` | HisnMedia.dylib | Messaging apps, Mail and iMessage's preview service (list in `HisnMedia.plist`) |
| `fixes/` | HisnFix.dylib: one file per patch, for bugs in Apple's libraries with a published cause | Processes that load the `Security` framework and tweaks. A patch is only installed where its library is used and Apple has not fixed the bug |
| `shared/` | Policy reader, image checks (plain C, no dependencies), symbol file | Compiled into the dylibs above |
| `tool/` | `hisnctl` and three launchd jobs that run at load or on a file change, then exit | root |
| `prefs/` | Preference bundle | Settings, as `mobile` |
| `db/` | CVE database, list of published traces, and the scripts that build them | Read by `hisnctl` and Settings |

## How settings are applied

Settings writes `/var/mobile/Library/Preferences/com.yousef.hisn.plist`. launchd notices the change and starts `hisnctl apply`, which validates every value and writes `/var/jb/etc/hisn/policy.conf`, owned by root. The dylibs only read that file, once at process start. If it is missing or damaged, they use level 1. If `/var/jb/etc/hisn/disabled` exists, they do nothing.

The settings file is intentionally outside `/var/jb/var/mobile`. With Dopamine, every process can write there: a WebContent process and an App Store app could both create files in it, and both were denied in the folders that Hisn uses.

Settings cannot inspect other processes, so it writes an ID and one of four words (`verify`, `safety`, `enable`, `restart`) to a request file. `hisnctl respond` answers in a file that only `mobile` can read. Nothing else in the request is used.

## Apps that are already open

An app that is already open keeps the settings it started with. `hisnctl restart` ends only apps that the kernel reports as suspended, together with their WebContent processes, and iMessage's preview service when it is idle, and only if they use old settings. This is the same state in which iOS ends apps when it needs memory. Apps that are in the foreground, play audio, download or have started another process are left alone, and so are busy system processes. Settings offers this as a button and never does it automatically.

## Quick Setup

`prefs/HisnSetup.m` contains the questions, ten at most. The first one only changes which answers are suggested. Each of the others belongs to a few settings of levels 2 to 4, and the strict answer selects the stricter value. The result starts from the closest level and stores the rest as single changes, so Advanced shows exactly what was selected. No answer weakens level 1, but a level 1 protection that was turned off in Advanced stays off. The number of CVEs shown with an answer is calculated for the iOS version of the device.

## policy.conf

| Key | Meaning | 1 | 2 | 3 | 4 |
|---|---|---|---|---|---|
| `web.jit` | `full`; `baseline`: no optimizing compilers (DFG and FTL for JavaScript, OMG for WebAssembly); `off`: no JIT, no RWX memory, no WebAssembly | baseline | baseline | off | off |
| `web.webgl` | 1 = WebGL and WebGPU available (WebGPU can be turned off from iOS 17.0 on) | 1 | 0 | 0 | 0 |
| `web.webaudio` | 1 = available | 1 | 0 | 0 | 0 |
| `web.xslt` | 1 = available | 0 | 0 | 0 | 0 |
| `web.extras` | 1 = available: link pings, speech input, BroadcastChannel, suggestion lists, folder upload, OffscreenCanvas, AR previews, encoded transforms of WebRTC | 1 | 0 | 0 | 0 |
| `web.webrtc`, `web.mathml` | 1 = available | 1 | 1 | 1 | 0 |
| `web.sandbox` | 1 = WebKit's own sandbox switch that denies IOKit to web pages (iOS 16; later versions always deny it, iOS 15 has no such switch) | 1 | 1 | 1 | 1 |
| `web.native_lockdown` | 1 = Apple's Lockdown Mode for web pages (iOS 16 and later), no shared workers, and on iOS 16 Lockdown Mode's rule for web fonts also inside SVG pictures, where Lockdown Mode misses it: from 16.4 only the files on Apple's list load (matched by the SHA-256 of the whole file); before 16.4, or if Apple's check is not found or does not answer as expected, no web font loads. Fonts that workers load are always refused | 0 | 0 | 0 | 1 |
| `media.types` | 1 = common image formats only (up to iOS 17.1; later versions only have WebKit's own list), no PDF images in web pages (iOS 16 and later) | 1 | 1 | 1 | 1 |
| `media.verify` | 1 = check the structure of WebP, TIFF and DNG files before iOS decodes them | 1 | 1 | 1 | 1 |
| `msg.rare_previews` | 1 = iMessage previews passes, watch faces and orders automatically | 0 | 0 | 0 | 0 |
| `media.models` | 1 = Quick Look does not preview USDZ, Reality and object capture files | 0 | 1 | 1 | 1 |
| `lock.screen` | 1 = no Siri, Today View or Search on the Lock Screen (Apple's own settings; only reverted if Hisn changed them) | 0 | 0 | 0 | 1 |
| `airdrop.ask` | 1 = AirDrop asks before every file, also from the user's own devices (Apple's own setting; only reverted if Hisn changed it) | 0 | 1 | 1 | 1 |
| `net.tls_leaf` | Reject a server or AirDrop sender with an unreadable certificate (CVE-2026-114015) | 1 | 1 | 1 | 1 |
| `net.brotli` | Decompress Brotli data with Google's fixed decoder (CVE-2026-111497) | 1 | 1 | 1 | 1 |
| `text.glyphs` | Do not draw glyphs with extremely distant points (CVE-2026-86950) | 1 | 1 | 1 | 1 |
| `msg.resend` | iMessage only resends messages sent from this account (CVE-2025-43200) | 1 | 1 | 1 | 1 |
| `lock.usb` | USB Restricted Mode cannot be changed while the device is locked (CVE-2025-24200) | 1 | 1 | 1 | 1 |
| `web.animation` | Keep an element alive while its animation styles are saved (CVE-2023-32373, up to iOS 16.4) | 1 | 1 | 1 | 1 |
| `web.history` | Keep the saved state of a page alive while the page navigates (CVE-2022-22620, up to iOS 15.3) | 1 | 1 | 1 | 1 |
| `web.color` | Web pages cannot change the color space of a WebGL drawing (CVE-2024-23214, iOS 16.4 to 17.2) | 1 | 1 | 1 | 1 |
| `backup.files` | Files in the usual folders for received files, such as Messages and Mail attachments and downloads, are copied into a backup without being opened as databases (CVE-2026-145459). Not every such folder is included | 1 | 1 | 1 | 1 |
| `backup.restore` | 1 = a computer cannot restore a backup to the device | 0 | 1 | 1 | 1 |
| `exclude` | Bundle IDs of messaging apps that `media.*` ignores | | | | |

## Status of a CVE

| In the database | Shown as | Meaning |
|---|---|---|
| `blocked` | Blocked | The vulnerable code cannot be reached through the attack path that Hisn covers, or malformed data is rejected before it gets there |
| `repaired` | Patched | Hisn corrects the bug in memory in every app and service that loads the patch. Services that do not load tweaks stay vulnerable |
| `reduced` | Mitigated | Only some attack paths are covered, or a technique that the bug uses is not available. Something about the CVE has to show that this affects it |
| `general` | General Hardening | A feature or a compiler is off, but nothing shows that this affects the bug, such as the missing RWX memory of level 3 for most WebKit bugs. Not counted as mitigated or covered |
| `detect` | Detection Only | Only traces can be found |
| `none` | Not Covered | Needs an iOS update |

The rules are in [db/README.md](../db/README.md).

## Alternatives considered

| Approach | Result |
|---|---|
| Kernel patches | Not possible: kernel code is protected by hardware after boot |
| Changed system files | The system volume is sealed. Changes could break booting and the jailbreak |
| A background daemon that monitors apps | Uses battery and sees what happens inside WebContent too late |
| A dylib in every process | More places where something can break. Only the patches need it, because Apple's libraries are used everywhere. Each patch waits until its library is loaded and stays out of processes that do not need it |
| Small dylibs in processes that handle untrusted data | Used by Hisn. Loading takes about 1 to 6 ms per process |

## Attack surface

Most vulnerabilities in Apple's closed-source code are not described in enough detail to patch them one by one. Exploit chains usually follow the same steps, though: a WebKit bug, code execution, sandbox escape, kernel. Hisn removes what many of them need:

| Step | What Hisn does | Measured |
|---|---|---|
| Optimizing JIT compilers | Off from level 1 | No difference in Speedometer 3.0; most heavy calculations take 2 to 10 times as long |
| RWX memory | None from level 3 | From 512 MB to 0 |
| Access from web pages to drivers | Off from level 1, enforced by the kernel, cannot be reverted from inside the process | Opening `IOSurfaceRoot` worked before and is denied now |
| Rarely used features with many past vulnerabilities | XSLT and previews of passes off from level 1, others from level 2 | See [COVERAGE.md](COVERAGE.md) |
| Passes that iMessage opens automatically | Not sent to BlastDoor, the sandboxed process that parses them. Hisn itself does not run there | Requested once per pass before, not at all now |
| PAC, KASLR, PPL, SPTM | Cannot be patched from a tweak | Only published traces are searched |

Apple's sandbox profile for WebContent has more switches than the one that denies IOKit. All of them were checked in the published WebKit source, and none is worth adding. On iOS 16.5, one is turned on by WebKit as soon as a page appears, and another belongs to a cache that WebKit has already turned off. iOS 17 and later have an experimental one. In 17.4 to 17.7 it also denies system calls that pages rarely need, and from 18 on it only affects a few services. It could not be tested on a device, and a mistake would crash every web page, so Hisn does not use it.

## Patches

`shared/hisn_fixes.h` lists the patches, and [ADDING_A_FIX.md](ADDING_A_FIX.md) explains how to add one.

| CVE | What the patch does | Where |
|---|---|---|
| CVE-2026-114015, TLS certificates | The first certificate must still be the one the server sent first, as in Apple's fix | Every process that loads tweaks and uses Apple's TLS |
| CVE-2026-111497, Brotli | Google's fixed decoder 1.2.1 replaces Apple's older copy | Apps, extensions, web pages |
| CVE-2026-86950, font rendering | An outline with a point more than 65536 pixels away is drawn as an empty glyph | Apps, extensions, web processes; not WebKit's GPU process, which likely draws the text of web pages |
| CVE-2025-43200, iMessage | A message is only resent if it was sent from this account. This follows jaybird1291's analysis of Apple's fix | `imagent` |
| CVE-2025-24200, USB Restricted Mode | The setting cannot be changed while the device is locked, as in Apple's fix. What Apple's fix changes in Accessibility is not done | `profiled` |
| CVE-2023-32373, animations | WebKit's own check of the animation runs first, and its element is retained until the work is done | Web pages, up to iOS 16.4 |
| CVE-2022-22620, history | The saved state is retained until the page has navigated | Web pages, up to iOS 15.3 |
| CVE-2024-23214, WebGL | A change of the color space is ignored, so the drawing keeps the default colors | Web pages, iOS 16.4 to 17.2 |
| CVE-2026-145459, backups | Files in the folders for received files that the patch lists are copied like photos, and triggers and views in other databases do not run while they are copied. Messages' `Parts` and `Recents` folders and `MessagesMetaData`, which another analysis of Apple's fix also names, are not listed | The backup service |
| 3D models, dozens of CVEs | Quick Look returns "not supported" before it opens the file (from level 2; counted only as general hardening, and not at all where the bug is in a format that these previews do not read) | Quick Look's two extensions for 3D files (USDZ, Reality and object capture) |

All patches together take about 0.5 ms and 540 KB in an app, and 0.1 ms and 190 KB in a system service.

### AirDrop

In December 2026, [Calif](https://calif.io/research/airdrop) showed that CVE-2026-114015 also lets a nearby sender impersonate the owner of the iPhone, so that a file is accepted and opened without a tap, even with "Contacts Only". The certificate patch is also active in AirDrop's service (`sharingd`), at every level. It does not cover the rest of that article: a second method for unknown senders, which has no CVE and no fix from Apple yet, keys that were already stolen from a device, and the later steps of the attack, which were not published.

From level 2 on, Apple's own switch `DisableAutoAccept` makes `sharingd` ask before every file, also if it takes the sender for one of the user's own devices. A sender that gets past the certificate check still needs a tap. The switch is not counted for any CVE. The safest setting while AirDrop is not in use is "Receiving Off" in Settings > General > AirDrop.

## Vulnerabilities used by Dopamine and TrollStore

Dopamine and TrollStore depend on unpatched vulnerabilities, so the same vulnerabilities are open to an attacker who already runs code on the device. Dopamine names its exploits, not CVE numbers. The numbers come from public descriptions of those exploits; for CVE-2025-43520, CVE-2025-43510 and CVE-2023-38606 the link to Dopamine was not confirmed from a source:

| Used for | Vulnerabilities | Can Hisn patch it? |
|---|---|---|
| Kernel | CVE-2025-43520 and CVE-2025-43510 (15.0 to 18.7.1, 26.0 to 26.0.1), CVE-2023-41974, CVE-2023-32434, CVE-2023-23536, CVE-2022-32845, CVE-2021-30937 (older versions) | No. Kernel code is protected by hardware after boot |
| Page protection (PPL) and pointer authentication (PAC) | CVE-2023-38606 and vulnerabilities without a CVE | No, same reason |
| App signatures (CoreTrust), needed by TrollStore | CVE-2023-41991 (up to 16.6.1, and 17.0), CVE-2022-26766 (up to 15.4.1) | No. The check is part of the protected kernel code, and TrollStore apps would stop opening |

All of them need code that already runs on the device. Hisn covers the steps before that:

- the usual entry points: web pages, messages, images and network connections;
- restoring a modified backup from a computer, blocked from level 2. TrollStore is installed this way on some versions, so allow it in Advanced while you need it;
- `hisnctl scan` looks for published traces of the kits that used these vulnerabilities.

Only install apps that you trust, especially with TrollStore, whose apps can have more entitlements than others. Leave TrollStore's "URL Scheme" switch off, so that a web page cannot offer an app to install. If you do not need the jailbreak, update iOS.

## Compatibility reports

`hisnctl` knows which functions it found, which patches are active and which parts failed. **Help Improve Hisn** in Settings turns this into a short text, tests the web features on a page that is part of the package, and shows the full text before it is sent.

- Nothing is sent automatically and there is no server. The text contains the device model, versions, settings and names of Hisn's components, but no app names, accounts, files or serial numbers.
- It also shows where Hisn does not work or breaks something, as counts and fixed words: whether a part failed in web pages, messaging or other apps; how many pictures and other data Hisn refused in the processes that are still running (the line `blocked`, `none` if nothing; without refused resends and USB changes, which would say that someone tried an attack on this phone); a patch whose only program does not have Hisn; the two iOS services of downloads and push messages (`nsurlsessiond`, `apsd`), if one started without the patches; and a process that started after the last change and still has other settings, which means that Hisn reads this iOS version wrongly.
- It cannot show a patch that installs and lets data through, a setting that iOS accepts and ignores, a crash inside a hook after startup, or pictures that iOS refuses because of Hisn's list of allowed formats. These need a test on the device or a crash log.
- A report may be wrong or made up. `tests/compat/reports.py` accepts only known lines with known words, rejects combinations that no device can have, and detects missing lines. Only a maintainer can count a report, in `db/devices.json`.
- A version is confirmed by the developer's own test or by two complete reports from different people, separately for each processor type, because arm64 and arm64e run different code. A confirmation belongs to the Hisn version that was tried; after a new version it stays and is named with that version. One report of a problem withdraws a confirmation by reports; the developer's own test stays, with the problem shown next to it. A report with a missing file of Hisn is not counted. Settings and [VERSIONS.md](VERSIONS.md) show the result.
- Reports do not change the status of a CVE. They show that a component is active, not that an exploit fails.

## Differences between iOS versions

Names and switches differ between versions. They were looked up in the published WebKit source and in the symbol lists of Apple's SDKs; [VERSIONS.md](VERSIONS.md) has the result.

| iOS | Difference |
|---|---|
| 15 | No Lockdown Mode, and no switch for PDF images or IOKit; Hisn does not count them. Before 15.4, settings reach pages through another function |
| 16.0 to 16.3 | Lockdown Mode for web pages has another name |
| 17.0 and later | WebGL has one switch instead of two; iOS always denies IOKit to web pages |
| 17.2 and later | WebKit sets its own list of image formats for web pages. Hisn no longer limits the formats in other apps |
| 18.2 and later | The TLS library no longer exports the functions that read the certificate list, so Hisn reads it directly |
| 18.4 and later | WebAssembly has to be turned off by its own option |

## Safety rules in the code

- Private WebKit functions are looked up by name, once, by root, and stored with the ID of the iOS build. If a name is missing, Hisn does nothing there; `hisnctl verify` and Settings report it.
- Every file check has a fixed work limit. A file that needs more is rejected.
- A rejected image is replaced by an empty one, so that apps which do not check for errors keep working.
- A file may change while it is being checked. Parts that disappear read as zeros, and the file is checked again, up to three times.
- A web page must not be able to turn Hisn off. Only crashes in code of Hisn that dyld calls directly count, such as its start-up, and in web processes only those in their first 3 seconds.

## Implementation notes

- iMessage's preview service sets its own image format list at start and exits if that call fails, so Hisn sets no list there and keeps the file checks.
- Web pages reach XSLT in three ways: from a script, from an external stylesheet and from one inside the page. All three are blocked.
- A web feature that is off in pages can still exist in workers, shared workers and service workers. With Lockdown Mode, shared workers would keep IndexedDB, so they are off at level 4.
- An image in a file is checked, and then iOS opens the file again. A program that can write that file could change it in between.
- A small file can cause a lot of work: a TIFF file of 57 KB can keep a checker busy for seconds. That is why every check has a limit.
- Many CVEs in Apple's advisories do not affect every iOS version. If a version does not have the vulnerable code, the CVE is not counted there.
- `harden --fix` runs as root in folders that other users can write to. It never changes the owner of files that do not belong to an installed package.

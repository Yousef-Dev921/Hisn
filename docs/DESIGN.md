# How Hisn works, and why

Hisn never patches the kernel, ships no exploit code and leaves nothing running. It consists of small libraries inside a few processes, which mostly turn Apple's own switches, and a root tool that works only when it is called. Measured values come from an iPhone 14 with iOS 16.5 and Dopamine 3.0.13.

## Parts

| Folder | What it is | Where it runs |
|---|---|---|
| `web/` | HisnWeb.dylib | Safari's and other apps' web page processes |
| `media/` | HisnMedia.dylib | messaging apps, Mail and iMessage's preview service (list in `HisnMedia.plist`) |
| `fixes/` | HisnFix.dylib: one small repair per file, for flaws in Apple's libraries whose cause is published | processes that load the `Security` framework and tweaks; each repair is only installed where its library is used and Apple has not fixed it |
| `shared/` | policy reader, picture checks (plain C, no dependencies), symbol file | compiled into the above |
| `tool/` | `hisnctl` and three launchd jobs that start on a file change and end | root |
| `prefs/` | the Settings page | Settings, as `mobile` |
| `db/` | CVE database, published traces, the scripts that build them | read by `hisnctl` and Settings |

## How a setting takes effect

Settings writes `/var/mobile/Library/Preferences/com.yousef.hisn.plist`. launchd sees the change and starts `hisnctl apply`, which checks every value and writes `/var/jb/etc/hisn/policy.conf`, owned by root. The libraries read only that file when a process starts. If it is missing or damaged, they use level 1. If `/var/jb/etc/hisn/disabled` exists, they do nothing.

The settings file is outside `/var/jb/var/mobile` on purpose. With Dopamine every process can write there: a web page process and an App Store app could both create files in it, and both were refused in the folders that Hisn uses.

Settings may not look into other processes, so it asks: it writes an id and one of four words (`verify`, `safety`, `enable`, `restart`) to a request file, and `hisnctl respond` answers in a file that only `mobile` can read. Nothing else is taken from the request.

## Apps that are already open

The libraries read the settings when a process starts, so an app that is open keeps the old ones. iOS itself ends apps that are paused in the background whenever it needs memory. `hisnctl restart` uses the same moment: it ends only apps that the kernel reports as paused and not busy, together with their web page processes, and only when they still use old settings. An app that is on the screen, plays sound, downloads or has started another program is never touched, and neither are parts of iOS that are busy. Settings offers this as a button and never does it by itself.

## Personal Setup

`prefs/HisnSetup.m` holds the questions, at most ten. The first only changes which answers are suggested. Each of the others belongs to a few settings of level 2 to 4, and the safe answer turns them to the stricter value. The result starts from the level that fits best and keeps the rest as changes of single settings, so Advanced shows exactly what was chosen. No answer weakens level 1, but a protection of level 1 that you turned off in Advanced stays off. An answer shows how many flaws it adds, counted for the iOS version of the phone.

## policy.conf

| Key | Meaning | 1 | 2 | 3 | 4 |
|---|---|---|---|---|---|
| `web.jit` | `full`; `baseline`: no optimizing compilers (DFG and FTL for JavaScript, OMG for WebAssembly); `off`: no compiler, no memory that is writable and executable, no WebAssembly | baseline | baseline | off | off |
| `web.webgl` | 1 = WebGL and WebGPU stay available (WebGPU has a switch from iOS 17.0 on) | 1 | 0 | 0 | 0 |
| `web.webaudio` | 1 = the feature stays available | 1 | 0 | 0 | 0 |
| `web.xslt` | 1 = web pages may use XSLT style sheets | 0 | 0 | 0 | 0 |
| `web.extras` | link pings, speech input, BroadcastChannel, suggestion lists, folder upload, OffscreenCanvas, AR previews, encoded transforms of WebRTC | 1 | 0 | 0 | 0 |
| `web.webrtc`, `web.mathml` | 1 = the feature stays available | 1 | 1 | 1 | 0 |
| `web.sandbox` | WebKit's own sandbox switch that denies IOKit to web pages (iOS 16; later versions always deny it, iOS 15 has no such switch) | 1 | 1 | 1 | 1 |
| `web.native_lockdown` | Apple's Lockdown Mode for web pages (iOS 16 and later), and no shared workers | 0 | 0 | 0 | 1 |
| `media.types` | only common picture formats (up to iOS 17.1; later only WebKit has a list of its own), no PDF as a picture in web pages (iOS 16 and later) | 1 | 1 | 1 | 1 |
| `media.verify` | check WebP, TIFF and DNG structure before iOS decodes them | 1 | 1 | 1 | 1 |
| `msg.rare_previews` | 1 = iMessage previews passes, watch faces and orders by itself | 0 | 0 | 0 | 0 |
| `media.models` | 1 = Quick Look does not open 3D models | 0 | 1 | 1 | 1 |
| `lock.screen` | 1 = no Siri and no Today View on the lock screen (Apple's own settings; turned on again only if Hisn turned them off) | 0 | 0 | 0 | 1 |
| `airdrop.ask` | 1 = AirDrop asks before every file, also from the user's own devices (Apple's own setting; taken back only if Hisn set it) | 0 | 1 | 1 | 1 |
| `net.tls_leaf` | refuse a server or AirDrop sender whose own certificate cannot be read (CVE-2026-114015) | 1 | 1 | 1 | 1 |
| `net.brotli` | unpack brotli data with Google's corrected decoder (CVE-2026-111497) | 1 | 1 | 1 | 1 |
| `text.glyphs` | do not draw letters with extremely distant points (CVE-2026-86950) | 1 | 1 | 1 | 1 |
| `msg.resend` | iMessage sends again only messages you wrote (CVE-2025-43200) | 1 | 1 | 1 | 1 |
| `lock.usb` | a locked iPhone does not let USB accessories change their own restriction (CVE-2025-24200) | 1 | 1 | 1 | 1 |
| `web.animation` | an element stays in memory while the styles of its animation are saved (CVE-2023-32373, up to iOS 16.4) | 1 | 1 | 1 | 1 |
| `web.history` | what a page saved stays in memory while it moves between its states (CVE-2022-22620, up to iOS 15.3) | 1 | 1 | 1 | 1 |
| `web.color` | web pages cannot change the colour space of a WebGL drawing (CVE-2024-23214, iOS 16.4 to 17.2) | 1 | 1 | 1 | 1 |
| `backup.files` | files that somebody sent are copied into a backup without being opened as databases (CVE-2026-145459) | 1 | 1 | 1 | 1 |
| `backup.restore` | 1 = a computer cannot load a backup onto the device | 0 | 1 | 1 | 1 |
| `exclude` | bundle ids of messaging apps that `media.*` leaves alone | | | |

## Words

`blocked` (shown as *Closed*): the faulty code cannot be reached through the attack path that Hisn covers, or harmful data is refused before it. `repaired` (*Repaired*): Hisn corrects the fault itself, as Apple's fix does, in every app and service that loads it; the parts of iOS that load no tweaks keep the fault. `reduced` (*Made Harder*): only some of the ways in are covered, or an attack loses something that attacks commonly use. Where that is only the memory of level 3 that is no longer writable and executable, [COVERAGE.md](COVERAGE.md) counts it separately as general hardening. `detect`: only traces can be found afterwards. `none`: only an iOS update helps. The rules are in [db/README.md](../db/README.md).

## Why libraries in a few processes

| Way | Result |
|---|---|
| Patch the kernel | Impossible: its code is locked by hardware after start-up |
| Change system files | The volume is sealed; changing it endangers the phone's start-up and the jailbreak |
| A service that watches all the time | Uses battery and sees too late what happens inside the browser |
| A library in every process | Many places to break something. Only the repairs need it, because Apple's libraries are used everywhere. Each waits until its library is loaded, and stays out of processes it does not concern |
| **Small libraries in the processes that open strangers' data** | **Chosen.** Loading takes about 1 to 6 ms per process |

## Why not one patch per CVE

Apple's code is closed, and most flaws are never described in detail. But attack chains go through the same few steps: a flaw in WebKit, then running code, then leaving the sandbox, then the kernel. So Hisn removes what many of them need:

| Step | What Hisn does | Measured |
|---|---|---|
| Flaws in the optimizing JavaScript compilers | off from level 1 | no difference in Speedometer 3.0; most heavy calculations take 2 to 10 times as long |
| Memory that is writable and executable | none from level 3 | from 512 MB to 0 |
| Direct access from web pages to drivers | off from level 1, enforced by the kernel, cannot be undone from inside the page | opening `IOSurfaceRoot` worked before and is refused now |
| Rarely used features with many past flaws | XSLT and previews of passes off from level 1, others from level 2 | see [COVERAGE.md](COVERAGE.md) |
| Passes that iMessage opens by itself | not handed to BlastDoor, the closed-off process that reads them; Hisn itself does not run there | asked for once per pass before, not at all now |
| PAC, KASLR, PPL, SPTM | cannot be repaired from here | only published traces are searched |

**Other sandbox switches for web pages.** Apple's profile for the web process has more switches than the one that denies IOKit, and all of them were read in WebKit's published source. None is worth adding. On iOS 16.5, one is turned on by WebKit as soon as a page appears, and another belongs to an old cache that WebKit has turned off already. On iOS 17 and later there is an experimental one. In 17.4 to 17.7 it also denies system calls that pages rarely need, and from 18 on it only affects a few services. It could not be tried on a device, and a wrong guess would end every web page, so Hisn leaves it alone.

## Repairs

A few flaws are understood well enough to be repaired in the running program. `shared/hisn_fixes.h` lists them; [ADDING_A_FIX.md](ADDING_A_FIX.md) explains how to add one.

| Flaw | What the repair does | Where |
|---|---|---|
| CVE-2026-114015, server certificates | the first certificate must still be the one the server sent first, as in Apple's fix | every process that uses TLS |
| CVE-2026-111497, brotli | Google's corrected decoder 1.2.1 takes the place of Apple's old one | apps, extensions, web pages |
| CVE-2026-86950, letters | an outline with a point more than 65536 pixels away is drawn as an empty letter | apps, extensions, web pages |
| CVE-2025-43200, iMessage | a message is only sent again if this iPhone wrote it, as in Apple's fix | `imagent` |
| CVE-2025-24200, USB | the setting for USB accessories cannot be changed while the iPhone is locked, as in Apple's fix | `profiled` |
| CVE-2023-32373, animations | WebKit's own check of the animation runs first, and its element is kept until the work is done | web pages, up to iOS 16.4 |
| CVE-2022-22620, history | the saved state is kept until the page has moved | web pages, up to iOS 15.3 |
| CVE-2024-23214, WebGL | a change of the colour space is ignored, so the picture keeps ordinary colours | web pages, iOS 16.4 to 17.2 |
| CVE-2026-145459, backups | files that somebody sent are copied like a photo, and nothing written in other databases runs while they are copied | the backup service |
| 3D models, dozens of CVEs | Quick Look says "not supported" before it opens the file (from level 2) | Quick Look's two programs for 3D files |

On an iPhone 14, all repairs together take about 0.4 ms and 390 KB in an app, and 0.1 ms and 190 KB in a system service.

**AirDrop.** In December 2026 [Calif](https://calif.io/research/airdrop) showed that CVE-2026-114015 also lets a sender nearby pass as the owner of the iPhone, so that a file is accepted and opened without a tap, even with "Contacts Only". The repair for certificates works in AirDrop's service (`sharingd`) too, at every level. It does not cover the rest of that article: a second way for strangers, which has no CVE and no fix from Apple yet, keys that were already stolen from a device, and the later steps of the attack, which were not published. From level 2 on there is a second line of defence. `sharingd` accepts a file without a question only when it takes the sender for one of your own devices, and Apple's own switch `DisableAutoAccept` makes it ask then too. So a sender that gets past the certificate check still needs your tap. The switch closes no CVE by itself, and it is not counted for any. "Receiving Off" in Settings > General > AirDrop is the safest choice while you do not use it.

## Flaws that the jailbreak and TrollStore use themselves

Dopamine and TrollStore exist because of open flaws, so the same flaws are open for an attacker who already runs code on the phone. These are the ones known from public descriptions:

| Used for | Flaws | Can Hisn repair it? |
|---|---|---|
| Kernel | CVE-2025-43520 and CVE-2025-43510 (15.0 to 18.7.1, 26.0 to 26.0.1), CVE-2023-41974, CVE-2023-32434, CVE-2023-23536, CVE-2022-32845, CVE-2021-30937 (older versions) | No. The hardware locks the kernel's code after start-up |
| Page protection (PPL) and pointer signing (PAC) | CVE-2023-38606 and flaws without a CVE | No, same reason |
| App signatures (CoreTrust), which TrollStore needs | CVE-2023-41991 (up to 16.6.1, and 17.0), CVE-2022-26766 (up to 15.4.1) | No. The check is part of the kernel's locked code. Even if it were possible, TrollStore's apps would stop opening |

What helps instead: every one of these needs code that already runs on the phone. So Hisn works on the steps before that:

- the usual ways in: web pages, messages, pictures and connections;
- from level 2, a computer cannot load a manipulated backup onto the device. That is also how TrollStore is installed on some versions, so allow it in Advanced while you need it;
- `hisnctl scan` looks for published traces of the kits that used these flaws.

What you can do yourself: install only apps you trust, above all with TrollStore, whose apps may ask for more rights than others. Leave TrollStore's "URL Scheme" switch off, so that a web page cannot offer you an app to install. If you do not need the jailbreak, update iOS.

## Compatibility reports

One iPhone cannot show what works on dozens of versions, but people who use Hisn have them all. `hisnctl` already knows which functions it found, which repairs are in place and which parts failed. **Help Improve Hisn** in Settings turns this into a short text, tries the web features on a page that is part of the package, and lets the person read everything before sending it.

- Nothing is sent automatically and there is no server. The text has the device model, versions, settings and names of Hisn's parts, but no apps, accounts, files or serial numbers.
- A report may be wrong or invented. `tests/compat/reports.py` reads only known lines with known words, refuses what no device can say, notices when lines are missing, and only a maintainer can count a report, in `db/devices.json`.
- Two complete reports from different people confirm a version for one kind of processor, because arm64 and arm64e run different code. A problem with a newer Hisn ends that. Settings and [VERSIONS.md](VERSIONS.md) show it.
- A report never makes a claim about a flaw stronger. It shows that a part is in place, not that an attack fails.

## Other iOS versions

Names and switches differ between versions, so each one was looked up in WebKit's published source and in the function lists of Apple's SDKs. [VERSIONS.md](VERSIONS.md) has the result. What Hisn does differently:

| iOS | Difference |
|---|---|
| 15 | No Lockdown Mode, no switch for PDF pictures or IOKit; Hisn does not count them. Before 15.4, settings reach pages through another function |
| 16.0 to 16.3 | Lockdown Mode for web pages has another name |
| 17.0 and later | WebGL has one switch instead of two; iOS always denies IOKit to web pages |
| 17.2 and later | WebKit sets its own list of picture formats for web pages. Hisn no longer limits the formats in other apps |
| 18.4 and later | WebAssembly has to be turned off by its own option. The TLS library no longer offers the functions that read the certificate list, so Hisn reads it directly |

## Rules the code follows

- Prefer a switch that Apple already built over patching a function, and a public function over a private one.
- Private WebKit functions are found by name, once, by root, and stored together with the ID of the iOS build. If a name is missing, nothing is guessed: `hisnctl verify` and Settings say what does not work.
- Every check of a file has a fixed limit of work. A file that needs more is refused.
- A refused picture becomes an empty one, so that apps which do not check for errors keep working.
- A file may change while it is being checked. Parts that disappear read as zeros, and the file is checked again.
- A crash caused by a web page never turns Hisn off, or a page could switch the protection off. Only crashes in Hisn's own start-up count.

## Easy to get wrong

Whoever changes the code should know these cases.

- iMessage's preview service sets its own picture list when it starts and quits if that call fails. So Hisn sets its list only after the service did.
- Web pages reach XSLT in three ways: from a script, from a style sheet in a file, and from one inside the page. All three are refused.
- A web feature that is off in pages can still exist in workers, shared workers and service workers. With Lockdown Mode, shared workers would keep IndexedDB, so they are off at level 4.
- An app may rewrite a picture file at the moment in which it is checked.
- A small file can ask for a lot of work: a TIFF file of 57 KB can keep a checker busy for seconds. That is why every check has a limit.
- Many flaws in Apple's lists do not exist in every iOS version. A flaw whose code a version does not have is not counted there.
- `harden --fix` runs as root in folders where others may write. It changes no ownership of files that no package installed.

<p align="center"><img src="docs/images/icon.png" width="104" alt=""></p>
<h1 align="center">Hisn · حصن</h1>
<p align="center"><b>A security tweak for rootless jailbreaks:<br>patches and mitigations for known iOS vulnerabilities.</b><br>iPhone and iPad · iOS 15.0 to 18.7.1 and 26.0 to 26.0.1</p>
<p align="center"><a href="#installation"><b>Install</b></a> · <a href="#features">Features</a> · <a href="#protection-levels">Protection levels</a> · <a href="#limitations">Limitations</a> · <a href="docs/COVERAGE.md">CVE list</a> · <a href="#documentation">Documentation</a></p>
<p align="center"><sub><b>English</b> · <a href="docs/i18n/README.ar.md">العربية</a> · <a href="docs/i18n/README.zh-Hans.md">简体中文</a> · <a href="docs/i18n/README.zh-Hant.md">繁體中文</a> · <a href="docs/i18n/README.es.md">Español</a> · <a href="docs/i18n/README.fr.md">Français</a> · <a href="docs/i18n/README.de.md">Deutsch</a> · <a href="docs/i18n/README.it.md">Italiano</a> · <a href="docs/i18n/README.pt-BR.md">Português (Brasil)</a> · <a href="docs/i18n/README.ru.md">Русский</a> · <a href="docs/i18n/README.tr.md">Türkçe</a> · <a href="docs/i18n/README.hi.md">हिन्दी</a> · <a href="docs/i18n/README.id.md">Bahasa Indonesia</a> · <a href="docs/i18n/README.vi.md">Tiếng Việt</a> · <a href="docs/i18n/README.ja.md">日本語</a> · <a href="docs/i18n/README.ko.md">한국어</a></sub></p>

Jailbroken devices usually stay on an old iOS version, where vulnerabilities that Apple has since fixed remain open. Hisn protects the parts of iOS that handle untrusted data: WebKit, image decoding, iMessage, TLS, AirDrop and backups.

How many CVEs Hisn covers across the supported iOS versions and protection levels:

<div align="center">

| CVEs covered | Blocked or patched | Covered and exploited in the wild |
|:---:|:---:|:---:|
| **<!--covered-->188<!---->** | **<!--stopped-->149<!---->** | **<!--xcovered-->28<!---->** |

</div>

The covered CVEs that are not blocked or patched are mitigated.

Where Hisn only turns a feature or a compiler off and nothing shows that this affects a CVE, that is general hardening: it is not counted as covered.

> [!IMPORTANT]
> Hisn does not replace iOS updates. Kernel vulnerabilities and most bugs in system services cannot be fixed from a tweak.

## Features

Four protection levels, from no noticeable change in normal use to Apple's Lockdown Mode for web pages. Every protection also has its own switch.

| Area | What Hisn does |
|---|---|
| **WebKit hardening** | Optimizing JIT compilers off at every level, JIT completely off from level 3, and WebGL, Web Audio, WebRTC, XSLT and other features off depending on the level |
| **Patches** | In-memory patches for vulnerabilities in Apple's libraries, such as TLS certificates (CVE-2026-114015), Brotli (CVE-2026-111497), font rendering (CVE-2026-86950) and iMessage (CVE-2025-43200). Of these, only the TLS one counts as patched; the others count as mitigated, and the iMessage one rests on an outside analysis of Apple's fix. |
| **Images** | In web pages, Mail, Messages, WhatsApp, Telegram and Signal, WebP, TIFF and DNG files are checked before iOS decodes them. Up to iOS 17.1, only common image formats open there |
| **Vulnerability report** | A report with the status of each CVE that your iOS version does not fix, from a database of <!--total-->2205<!----> CVEs in Apple's security advisories, mostly from 2021 on |
| **Security scan** | A scan for published traces of the Coruna exploit kit and the DarkSword exploit chain, default passwords, SSH settings and file permissions |

- No always-running daemon, and no iOS system files are changed.
- The owner and permissions of jailbreak files change only if you run `sudo hisnctl harden --fix` (`--undo` restores them).
- Some protections switch Apple's own iOS settings, and removing Hisn switches them back.
- Level 1 has the same Speedometer 3.0 score as a device without Hisn.
- Settings in 16 languages, and `hisnctl` for the command line.

## Supported versions

| iOS | Processors |
|---|---|
| 15.0 to 17.3.1 | all |
| 17.4 to 18.7.1 | up to A13 |
| 26.0 to 26.0.1 | A12 and A13 |

These are the versions that Dopamine 3 supports. Hisn was tested on an iPhone 14 with iOS 16.5 and Dopamine 3.0.13; other jailbreaks, such as palera1n (rootless) and RootHide, are untested. Support for the other versions is based on Apple's published WebKit source and SDKs; see [what is expected to work on each version](docs/VERSIONS.md).

## Installation

Hisn needs a rootless jailbreak with ElleKit and PreferenceLoader.

1. Download the `.deb` from the [latest release](https://github.com/Yousef-Dev921/Hisn/releases/latest) and install it with Sileo or Zebra, or run `dpkg -i` as root.
2. Tap **Reboot Userspace** in your jailbreak app, so that running system services are patched too.
3. Open **Settings → Hisn** and choose a level, or let **Quick Setup** choose the settings with up to 10 questions.

After a change, open apps have to be reopened. Hisn can close apps that are suspended in the background for you.

### Troubleshooting

- If a site or an app stops working, choose a lower level or turn off a single protection under **Advanced**.
- `sudo hisnctl disable` turns Hisn off; apps that are already open keep it until they are reopened.
- Hisn turns itself off if its start-up causes three crashes within 24 hours.
- Crashes of App Store and sideloaded apps other than WhatsApp, Telegram and Signal do not count, so that an app cannot switch the protection off; if one of them stops opening, turn off **Protection** in **Settings → Hisn** or run `sudo hisnctl disable`.

### Uninstalling

Remove Hisn in Sileo or Zebra, then reboot userspace. Removing it also switches back the iOS settings that Hisn changed. If you ran `hisnctl harden --fix` and want the old file permissions back, run `sudo hisnctl harden --undo` before you remove Hisn.

> [!WARNING]
> Remove Hisn before you remove the jailbreak. Otherwise level 4 leaves Lockdown Mode for web pages on and Siri, Today View and Search off on the Lock Screen, and from level 2 AirDrop keeps asking before every file.

## Protection levels

| | 1 Balanced | 2 Enhanced | 3 Strong | 4 Maximum |
|---|---|---|---|---|
| Noticeable change | None on normal sites | 3D and audio tools on websites off, AirDrop always asks, no restoring from a computer | Web apps about 30% slower | Websites look simpler |
| Blocked CVEs | <!--16.5:1:blocked-->42<!----> | <!--16.5:2:blocked-->64<!----> | <!--16.5:3:blocked-->76<!----> | <!--16.5:4:blocked-->80<!----> |
| Patched CVEs | <!--16.5:1:repaired-->1<!----> | <!--16.5:2:repaired-->1<!----> | <!--16.5:3:repaired-->1<!----> | <!--16.5:4:repaired-->1<!----> |
| Mitigated CVEs | <!--16.5:1:reduced-->14<!----> | <!--16.5:2:reduced-->20<!----> | <!--16.5:3:reduced-->21<!----> | <!--16.5:4:reduced-->34<!----> |
| Exploited in the wild: blocked + patched + mitigated | <!--16.5:1:xblocked-->8<!----> + <!--16.5:1:xrepaired-->0<!----> + <!--16.5:1:xreduced-->8<!----> | <!--16.5:2:xblocked-->8<!----> + <!--16.5:2:xrepaired-->0<!----> + <!--16.5:2:xreduced-->9<!----> | <!--16.5:3:xblocked-->8<!----> + <!--16.5:3:xrepaired-->0<!----> + <!--16.5:3:xreduced-->10<!----> | <!--16.5:4:xblocked-->9<!----> + <!--16.5:4:xrepaired-->0<!----> + <!--16.5:4:xreduced-->11<!----> |
| CVEs with general hardening only (not counted) | <!--16.5:1:general-->0<!----> | <!--16.5:2:general-->37<!----> | <!--16.5:3:general-->73<!----> | <!--16.5:4:general-->90<!----> |
| Working web features, of 24 tested | 24 | 22 | 21 | 16 |
| Speedometer 3.0 (15.4 without Hisn)¹ | 15.4 | same JIT as level 1 | 10.5 | 8.8 |

The counts are for iOS 16.5, which lacks Apple's fix for <!--16.5:open-->1642<!----> known CVEs, <!--16.5:xopen-->38<!----> of them exploited in the wild.

¹ Without the subtests that use web components, which do not run in Lockdown Mode.

<details><summary><b>What each level changes</b></summary>

| Level | Protection | Trade-offs |
|---|---|---|
| 1 Balanced | All patches. Optimizing JIT compilers off. Common image formats only (up to iOS 17.1), with checks for WebP, TIFF and DNG. No IOKit access for web pages (iOS 16 and later). No XSLT | Heavy calculations in web pages are 2 to 10 times slower. No PDF files as images in web pages (iOS 16 and later), no automatic previews of Wallet passes, watch faces and orders in iMessage. Some old XML pages lose their styling (XSLT) |
| 2 Enhanced | WebGL, WebGPU, Web Audio and rarely used web features off. No previews of USDZ and Reality 3D files. No restoring of backups from a computer. AirDrop asks before every file | Some 3D games, maps, audio tools and folder uploads on websites do not work, and some browser calls have no end-to-end encryption. Restoring has to be allowed first; backing up still works |
| 3 Strong | JIT and WebAssembly off | Heavy calculations are 4 to 50 times slower, and a few web apps do not work |
| 4 Maximum | Apple's Lockdown Mode for web pages (iOS 16 and later). WebRTC off. No Siri, Today View or Search while the device is locked | No calls in the browser, most web fonts do not load, no offline storage, some uploads do not work. Math formulas show as plain text, and less common video and image formats do not load. Some modern sites look incomplete. Some calculations are up to 100 times slower |

</details>

### What the statuses mean

| Status | Meaning |
|---|---|
| Blocked | The vulnerable code cannot be reached through the attack path that Hisn covers, or malformed data is rejected before it gets there |
| Patched | Hisn corrects the bug in memory, in apps, web pages and most system services. Services that do not load tweaks stay vulnerable |
| Mitigated | Harder to attack, not fixed. Hisn closes one way to the bug, or removes something that an attack on it needs, and something known about this CVE shows that this matters. An attack may still work |
| General hardening | Hisn has turned off a feature or a compiler, but nothing shows that this makes any difference for this bug. It is not counted as mitigated or covered: treat the CVE as open |

Turning components off can also protect against bugs in them that are not public yet. The [CVE list](docs/COVERAGE.md) has every CVE that Hisn covers or can detect, with its status at each level and the evidence, and the exploited ones that it does not cover on iOS 16.5. `hisnctl audit --all` lists every CVE that your iOS version does not fix. [NOT_COVERED.md](docs/NOT_COVERED.md) lists the CVEs that Hisn covers on no iOS version; those that it covers only on some versions are not in it.

<details><summary><b>Parts of iOS with the most covered CVEs, on all supported versions</b></summary>

*Apple mostly names only "WebKit"; the features named here are Hisn's reading of the fixes, not Apple's statement.*

<!--parts-->

| Component | Protection (Level) | CVE |
|---|---|---|
| **Optimizing JIT Compilers**<br>Turn frequently used website code into very fast machine code. | JavaScript JIT: Baseline Only (1) | Blocked: 57, Mitigated: 2 |
| **WebAssembly**<br>Runs compiled code on websites at high speed, for example in games. | JavaScript JIT: Off (3) | Blocked: 32 |
| **WebGL**<br>Draws 3D graphics on websites, for example in games and maps. | Turned Off: 3D Graphics (2)<br>WebGL Color Space (1)<br>Lockdown Mode for Web Pages (4) | Blocked: 11, Mitigated: 3 |
| **Siri**<br>Listens to voice requests, answers questions and controls apps. | No Siri or Today View While Locked (4) | Mitigated: 13 |
| **Web Audio**<br>Creates and changes sound on websites, for example in games and music tools. | Turned Off: Audio Processing (2) | Blocked: 9 |
| **XSLT**<br>Styles XML pages, for example on old websites and in some RSS feeds. | Turned Off: Styled XML Pages (1) | Blocked: 7, Mitigated: 1 |
| **WebGPU**<br>Lets websites use the graphics chip for 3D graphics and calculations. | Turned Off: 3D Graphics (2) | Blocked: 7 |
| **WebRTC**<br>Makes voice and video calls possible in the browser. | Turned Off: Calls in the Browser (4)<br>Turned Off: Rarely Used Web Features (2) | Blocked: 5, Mitigated: 1 |

<!--/parts-->

</details>

<details><summary><b>CVEs exploited in the wild that Hisn blocks or patches</b></summary>

On supported versions. **Vulnerability Report** in Settings shows the ones that affect yours.

| Status | CVE |
|---|---|
| Blocked from level 1 | <!--used:1:blocked-->CVE-2022-42856, CVE-2023-23529, CVE-2023-32439, CVE-2023-37450, CVE-2023-41993, CVE-2023-42917, CVE-2024-23222, CVE-2024-44308, CVE-2025-43529, CVE-2026-125350<!----> |
| Blocked from level 3 | <!--used:3:blocked-->CVE-2022-48503, CVE-2023-32435<!----> |
| Blocked at level 4 | <!--used:4:blocked-->CVE-2022-2294, CVE-2023-5217<!----> |
| Patched at every level | <!--used:1:repaired-->CVE-2022-22620, CVE-2023-32373<!----> |

</details>

## Limitations

- Vulnerabilities in the kernel, in drivers and in most system services are not fixed. This includes the ones [used by Dopamine and TrollStore](docs/DESIGN.md#vulnerabilities-used-by-dopamine-and-trollstore).
- An attacker who already runs code outside the app sandbox, or has root or kernel access, can turn Hisn off.
- There is no protection in safe mode, or after a reboot until you jailbreak again.
- BlastDoor, the sandboxed process that parses iMessages, does not load tweaks, so Hisn does not run there.
- WebKit's GPU process, which likely draws the text of web pages, does not load tweaks. The font patch (CVE-2026-86950) does not reach it.
- From iOS 17 on, a font inside an SVG image can still load at level 4.
- The image checks do not run in app extensions, such as the notification and share extensions of WhatsApp, Telegram and Signal.
- Apps that still use UIWebView or bring their own image decoders are not covered in those parts.
- AirDrop: Hisn patches the certificate bug (CVE-2026-114015), but not a second method for unknown senders that had no fix from Apple in December 2026, and it cannot help if your AirDrop keys were already stolen. Set AirDrop to Receiving Off when you do not use it ([details](docs/DESIGN.md#airdrop)).
- CVE-2023-43000, used by Coruna on iOS 16.2 to 16.5.1, is not covered: from level 3 there is only general hardening, which is not counted.
- The scan looks for published traces only. A clean result does not prove that a device was never compromised.

Hisn was tested with ordinary and malformed files, not with real exploits. A CVE counts as not fixed if your iOS version lacks Apple's fix; Apple does not publish when a bug was introduced. See [how Hisn was tested](docs/TESTING.md).

## Compatibility reports

Hisn uses private iOS functions that change between versions, so reports from other devices are welcome, especially from iPads, A8 to A11 devices, and iOS 15.0 to 15.3, 17, 18 and 26 ([most wanted](docs/VERSIONS.md#most-wanted-reports)).

1. Open a website in Safari and open Messages, then go to **Settings → Hisn → Help Improve Hisn**.
2. Check the text. It contains your device model and processor, iOS and jailbreak versions, Hisn settings, what works on your device and how many pictures and other data Hisn refused, but no app names, accounts or files. Nothing is sent automatically.
3. Tap **Continue on GitHub**. Without a GitHub account, tap **Copy or Share** and send the text to [@yousef_dev921](https://x.com/yousef_dev921) on X.

Forms: [Compatibility report](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) · [Wrong or missing CVE](https://github.com/Yousef-Dev921/Hisn/issues/new?template=claim.yml) · [Bug report](https://github.com/Yousef-Dev921/Hisn/issues/new?template=problem.yml)

## Command line

| Command | What it does |
|---|---|
| `hisnctl status` | Settings and installed parts |
| `hisnctl level 1\|2\|3\|4` | Set the protection level |
| `hisnctl verify` | Check that Hisn is active in running apps |
| `hisnctl restart` | Close suspended apps that still use old settings |
| `hisnctl report` | Compatibility report for this device |
| `hisnctl audit` | Known CVEs that this iOS version does not fix |
| `hisnctl scan` | Look for traces of known exploit chains (read-only) |
| `hisnctl check FILE` | Check a WebP, TIFF or DNG image or a font |
| `hisnctl harden --check` | Find unsafe file permissions, default passwords, risky SSH settings and debug servers |
| `hisnctl harden --fix` | Change the owner and permissions of jailbreak files |
| `hisnctl harden --undo` | Restore their old owner and permissions |
| `hisnctl disable \| enable` | Turn Hisn off or on |

`status`, `audit` and `check` work without root; the other commands need `sudo`. Most commands support `--json`.

## Building

You need a Mac with Xcode, [Theos](https://theos.dev) in `~/theos`, `iPhoneOS16.5.sdk` from [theos/sdks](https://github.com/theos/sdks) in `~/theos/sdks`, and `brew install ldid xz`.

```sh
make package FINALPACKAGE=1
make test
```

## Documentation

| Page | What you find there |
|---|---|
| [CVE list](docs/COVERAGE.md) | Every CVE that Hisn covers or can detect, with its status at each level and the evidence |
| [Supported versions](docs/VERSIONS.md) | What is expected to work on each iOS version, and which reports are wanted |
| [Design](docs/DESIGN.md) | How Hisn works |
| [Testing](docs/TESTING.md) | What was tested, how, and what was not |
| [CVE database](db/README.md) | Where the data comes from and the rules for each status |
| [Adding a patch](docs/ADDING_A_FIX.md) | How to add a patch or a protection |
| [Contributing](CONTRIBUTING.md) | How to help, build and test |
| [Security policy](SECURITY.md) | How to report a vulnerability in Hisn privately |
| [Changelog](CHANGELOG.md) | What changed in each version |
| [License](LICENSE) | MIT |

## Credits

CVE data comes from Apple's security advisories, WebKit commits, the CISA KEV list, and reports from Google Threat Intelligence and Kaspersky. Several patches rest on public research by [Calif](https://calif.io/research/airdrop) (AirDrop and font rendering), the authors of BoringSSLCertFix and cve-2026-114015-fix (TLS certificates), Quarkslab (CVE-2025-24200) and jaybird1291 (CVE-2025-43200); the shutdown log check follows Kaspersky's iShutdown method. The Brotli decoder in `fixes/brotli` is by Google. Hisn and the decoder are released under the [MIT license](LICENSE).

<p align="center">Developer: <a href="https://x.com/yousef_dev921">@yousef_dev921</a></p>
<p align="center"><sub>Made with ❤️ in KSA</sub></p>

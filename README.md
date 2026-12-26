<p align="center"><img src="docs/images/icon.png" width="104" alt=""></p>
<h1 align="center">Hisn · حصن</h1>
<p align="center"><b>Guards jailbroken iPhones and iPads against many known iOS flaws.</b><br>Open source, for rootless jailbreaks. No file of iOS or of the jailbreak is changed.</p>
<p align="center"><b>English</b> · <a href="docs/i18n/README.ar.md">العربية</a> · <a href="docs/i18n/README.zh-Hans.md">简体中文</a> · <a href="docs/i18n/README.zh-Hant.md">繁體中文</a> · <a href="docs/i18n/README.es.md">Español</a> · <a href="docs/i18n/README.fr.md">Français</a> · <a href="docs/i18n/README.de.md">Deutsch</a> · <a href="docs/i18n/README.it.md">Italiano</a> · <a href="docs/i18n/README.pt-BR.md">Português</a> · <a href="docs/i18n/README.ru.md">Русский</a> · <a href="docs/i18n/README.tr.md">Türkçe</a> · <a href="docs/i18n/README.hi.md">हिन्दी</a> · <a href="docs/i18n/README.id.md">Indonesia</a> · <a href="docs/i18n/README.vi.md">Tiếng Việt</a> · <a href="docs/i18n/README.ja.md">日本語</a> · <a href="docs/i18n/README.ko.md">한국어</a></p>

<p align="center">
<picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/home-dark.png"><img src="docs/images/home.png" width="200" alt="Hisn in Settings"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/setup-dark.png"><img src="docs/images/setup.png" width="200" alt="Personal Setup"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/levels-dark.png"><img src="docs/images/levels.png" width="200" alt="Protection Level"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/report-dark.png"><img src="docs/images/report.png" width="200" alt="Vulnerability Report"></picture>
</p>

A jailbroken phone usually stays on an old iOS version, so flaws that Apple has fixed since then stay open. Hisn closes dozens of them and makes many others harder to use: in web pages, messages, pictures and connections. Nothing keeps running in the background.

> **Hisn does not replace an iOS update.** Most known flaws, above all those in the kernel, cannot be fixed from a jailbreak. For every CVE, Hisn says openly whether it helps.

## What it covers

| iOS | Processors |
|---|---|
| **15.0 to 17.3.1** | all |
| **17.4 to 18.7.1** | up to A13 |
| **26.0 to 26.0.1** | A12 and A13 |

These are the versions that Dopamine 3 supports. Tested on an iPhone 14 with iOS 16.5; for the other versions we compared Apple's published sources. [What works on your version](docs/VERSIONS.md)

| Flaws registered in | ≤ 2021 | 2022 | 2023 | 2024 | 2025 | 2026 | All |
|---|---|---|---|---|---|---|---|
| CVEs in the database | <!--year:2021-->83<!----> | <!--year:2022-->287<!----> | <!--year:2023-->327<!----> | <!--year:2024-->300<!----> | <!--year:2025-->343<!----> | <!--year:2026-->865<!----> | <!--total-->2205<!----> |

## Help wanted

So far, Hisn has run on one device only. Reports are needed above all from iPads, from A8 to A11 processors, and from iOS 15.0 to 15.3, 17, 18 and 26. [Most wanted reports](docs/VERSIONS.md#most-wanted-reports)

1. Open a website in Safari, and open Messages. Then open **Settings → Hisn → Help Improve Hisn**. After a few seconds it shows what works on your version.
2. Read the text. Hisn sends nothing by itself. The text names your device model, iOS version and Hisn's settings, but no apps, accounts or files.
3. Tap **Continue on GitHub**. Without a GitHub account, tap **Copy or Share** and send the text to [@yousef_dev921](https://x.com/yousef_dev921) on X.

Two reports without a problem, from two people, confirm a version for one kind of processor.

[Correct or add a CVE](https://github.com/Yousef-Dev921/Hisn/issues/new?template=claim.yml) · [Report a problem](https://github.com/Yousef-Dev921/Hisn/issues/new?template=problem.yml) · [Add a repair](docs/ADDING_A_FIX.md)

## Four levels

| | 1 Balanced | 2 Enhanced | 3 Strong | 4 Maximum |
|---|---|---|---|---|
| **What you notice** | Nothing on ordinary sites | Rare website features stop, no slowdown | Web apps are about a third slower | Websites look simpler |
| **Closed** | <!--16.5:1:blocked-->41<!----> | <!--16.5:2:blocked-->66<!----> | <!--16.5:3:blocked-->79<!----> | <!--16.5:4:blocked-->83<!----> |
| **Repaired** | <!--16.5:1:repaired-->6<!----> | <!--16.5:2:repaired-->5<!----> | <!--16.5:3:repaired-->5<!----> | <!--16.5:4:repaired-->5<!----> |
| **Made harder** | <!--16.5:1:reduced-->10<!----> | <!--16.5:2:reduced-->63<!----> | <!--16.5:3:reduced-->100<!----> | <!--16.5:4:reduced-->144<!----> |
| Used in real attacks: closed + repaired + made harder | <!--16.5:1:xblocked-->8<!----> + <!--16.5:1:xrepaired-->4<!----> + <!--16.5:1:xreduced-->4<!----> | <!--16.5:2:xblocked-->8<!----> + <!--16.5:2:xrepaired-->4<!----> + <!--16.5:2:xreduced-->6<!----> | <!--16.5:3:xblocked-->9<!----> + <!--16.5:3:xrepaired-->4<!----> + <!--16.5:3:xreduced-->8<!----> | <!--16.5:4:xblocked-->10<!----> + <!--16.5:4:xrepaired-->4<!----> + <!--16.5:4:xreduced-->8<!----> |
| Web features that work, of 24 tested | 24 | 22 | 21 | 16 |
| Speedometer 3.0 (without Hisn: 15.4)¹ | 15.4 | as level 1² | 10.5 | 8.8 |

The numbers are for iOS 16.5, which has no fix for <!--16.5:open-->1639<!----> known CVEs, <!--16.5:xopen-->37<!----> of them used in real attacks. **Closed:** an attack cannot reach the flaw. **Repaired:** Hisn corrects the flaw itself in apps, web pages and the system services it can reach; the others keep it. **Made harder:** an attack loses something it needs, but may find another way. **[Every CVE at every level, and what the claim rests on](docs/COVERAGE.md)**

These flaws were used in real attacks. Hisn closes or repairs them on most iOS versions that have them; **Vulnerability Report** in Settings shows which ones concern yours.

| Used in real attacks | CVE |
|---|---|
| **Closed** from level 1 | <!--used:1:blocked-->CVE-2022-42856, CVE-2023-23529, CVE-2023-32439, CVE-2023-37450, CVE-2023-41993, CVE-2023-42917, CVE-2024-23222, CVE-2024-44308, CVE-2025-43529, CVE-2026-125350<!----> |
| **Closed** from level 3 | <!--used:3:blocked-->CVE-2022-48503, CVE-2023-32435, CVE-2023-43010<!----> |
| **Closed** at level 4 | <!--used:4:blocked-->CVE-2022-2294, CVE-2023-5217<!----> |
| **Repaired** at every level | <!--used:1:repaired-->CVE-2022-22620, CVE-2023-32373, CVE-2025-24200, CVE-2025-43200, CVE-2026-86950, CVE-2026-111497<!----> |

<details><summary>What each level does</summary>

| Level | Adds | You lose |
|---|---|---|
| **1 Balanced** | Repairs for flaws in iOS itself: server certificates, compressed web data, drawing of letters, web animations, backups, resent iMessages, USB on a locked phone. Only common picture formats in Safari, Mail and messaging apps (up to iOS 17.1). WebP, TIFF and DNG pictures are checked before iOS opens them. Web pages lose direct access to hardware and the optimizing JavaScript compilers | Heavy calculations in web pages are 2 to 10 times slower. PDF files as pictures in web pages, automatic previews of Wallet passes in iMessage, and XSLT |
| **2 Enhanced** | No WebGL or WebGPU, no Web Audio, no rarely used web features, no previews of 3D models, no restoring of backups from a computer, AirDrop asks before every file | Some 3D games and maps, audio tools and folder uploads on websites, and end-to-end encryption in some browser calls. Restoring from a computer until you allow it; backing up still works. One tap for AirDrop files from your own devices |
| **3 Strong** | No JavaScript compiler at all, no WebAssembly | Heavy calculations are 4 to 50 times slower, and a few web apps stop working |
| **4 Maximum** | Apple's Lockdown Mode for web pages (iOS 16 and later), no WebRTC. Siri, Today View and Search are off while the phone is locked | Calls in the browser, web fonts, offline storage and uploads that read your file. Some modern sites stay incomplete. Some calculations are up to 100 times slower |

</details>

¹ Without its parts made of web components, which do not run in Apple's Lockdown Mode. ² Not run at level 2, which uses the same compilers as level 1.

**Personal Setup** asks at most ten simple questions, for example whether you make calls in the browser, and chooses the settings from your answers. Every protection also has its own switch under **Advanced**.

## Install

1. Download the `.deb` from the [Releases page](https://github.com/Yousef-Dev921/Hisn/releases) and open it in Sileo or Zebra, or run `dpkg -i` as root.
2. In your jailbreak app, tap **Reboot Userspace** once, so that system services get the repairs too.
3. Open **Settings → Hisn** and answer the questions, or skip them.

The pages follow the language of your phone (16 languages). After a change, Hisn offers to close apps that are paused in the background, so that they start with the new settings when you open them. Apps in use are never touched, but text that you have not saved or sent in a paused app may be lost.

If a site or an app misbehaves, choose a lower level first. `hisnctl disable` turns Hisn off for every app you open from then on. If Hisn itself crashes three times while starting, it turns itself off and Settings tells you.

## What it cannot do

- Fix flaws in the kernel, in drivers or in most system services. This includes the flaws that [Dopamine and TrollStore use themselves](docs/DESIGN.md#flaws-that-the-jailbreak-and-trollstore-use-themselves).
- Stop an attacker who already controls the phone.
- Protect web pages inside the few old apps that still use Apple's UIWebView, picture decoders that an app brings along, or anything while the phone is in safe mode, or after a restart until you turn the jailbreak on again.
- Work inside BlastDoor, the closed-off process in which iOS reads iMessages.
- Prove that a phone is clean. The safety check only looks for published traces of known spyware.

One example of the limits: on iOS 16.2 to 16.5.1 the spyware kit Coruna came in through CVE-2023-43000. Hisn makes that harder from level 3 on, but does not close it.

No real exploit was used for testing: "closed" means that the feature with the faulty code was gone, that harmful data was refused, or that the faulty function was replaced. "No fix" does not mean proven vulnerable, because Apple does not say when a flaw was introduced. [What was tested, and how](docs/TESTING.md)

<details><summary><b>Command line</b></summary>

```
hisnctl status            settings and installed parts
hisnctl level 1|2|3|4     choose a level
hisnctl verify            is Hisn really active in the open apps?
hisnctl restart           close paused apps that still use old settings
hisnctl report            what works on this iOS version, as text to send
hisnctl audit             known CVEs that your iOS version does not fix
hisnctl scan              look for traces of known attacks (changes nothing)
hisnctl check FILE        check a WebP, TIFF or DNG picture or a font before you open it
hisnctl harden --check    risky file permissions and SSH settings
hisnctl disable | enable  turn everything off or on
```

`status`, `audit` and `check` work without root; the other commands need it (`sudo`). With `--json`, most of them give machine-readable output.

</details>

## Build and take part

You need a Mac with Xcode, [Theos](https://theos.dev) in `~/theos`, `brew install ldid xz`, and `iPhoneOS16.5.sdk` from [theos/sdks](https://github.com/theos/sdks) in `~/theos/sdks`. Then run `make package FINALPACKAGE=1`. `make test` needs only Xcode and runs all tests that a Mac can do.

[Contributing](CONTRIBUTING.md) · [Adding a repair](docs/ADDING_A_FIX.md) · [Reporting a security problem](SECURITY.md) · [How Hisn works and why](docs/DESIGN.md) · [The CVE database](db/README.md) · [Changes](CHANGELOG.md)

MIT licence, also for Google's brotli decoder in `fixes/brotli`. Data: Apple security advisories, WebKit commits, CISA's list of exploited flaws, and Google's reports on Coruna and DarkSword.

<p align="center">Developer: <a href="https://x.com/yousef_dev921">@yousef_dev921</a></p>
<p align="center"><sub>Made With ❤️ in KSA</sub></p>

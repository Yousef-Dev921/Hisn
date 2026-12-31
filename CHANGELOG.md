# Changelog

## 1.0.3

The protections and the CVE statuses are the same as in 1.0.2.

- The page of a CVE in the Vulnerability Report explains it: the affected part of iOS, the type of bug and the impact, with one sentence for each, and the attack path, as far as Apple says them, in all 16 languages. It also says what each status means, and names the settings that cover the CVE with what they do. Where Apple names only "WebKit", a feature named here is from Hisn's reading of the fix, not from Apple.
- The search of the report also finds these words.
- The impact of many CVEs is more exact, for example Installed Apps Exposure instead of Data Exposure.
- [docs/NOT_COVERED.md](docs/NOT_COVERED.md) lists the CVEs that Hisn covers on no iOS version. The [CVE list](docs/COVERAGE.md) shows the affected part and the type of bug and explains the types of bugs and impacts, and the README files show which parts of iOS have the most covered CVEs.
- New CVEs in the database get an explanation automatically (`db/tools/explain.py`, `db/parts.json`).
- The compatibility report also says where a part failed (web pages, messages or apps), which fixes did not load and what Hisn refused; the note about the report now says that refused data is counted.

## 1.0.2

The protections are the same as in 1.0.1.

- Help Improve Hisn: when Messages is closed, a tap on its row opens it, and Hisn checks again when you come back.
- Help Improve Hisn: the report can no longer be sent while the web page is still being checked.
- Settings pages: fixed a mark drawn over its text while a page loads, and rows that could show old information after scrolling.

## 1.0.1

- Fixed: a crafted DNG file could pass the structure check for CVE-2025-43300.
- The time limits of `hisnctl` follow the clock, so they no longer stretch on a busy device.
- The description of level 2 no longer says that it has no slowdown: it keeps the slowdown of level 1.

## 1.0.0

Initial release for rootless jailbreaks on iOS 15.0 to 18.7.1 and 26.0 to 26.0.1. Tested on an iPhone 14 with iOS 16.5; see [TESTING.md](docs/TESTING.md) and [VERSIONS.md](docs/VERSIONS.md).

- Four protection levels, Quick Setup, and a switch for every protection.
- WebKit: optimizing JIT compilers and XSLT off at every level, and on iOS 16 and later no IOKit access and no PDF images in web pages; WebGL, WebGPU, Web Audio and rarely used features off from level 2; JIT and WebAssembly off from level 3; Lockdown Mode for web pages (iOS 16 and later), WebRTC off, and MathML off from iOS 15.4, at level 4.
- At level 4 on iOS 16, a web font loads only if it is one of the files on Apple's Lockdown Mode list (iOS 16.4 and later; no web font before), also inside SVG pictures, which Apple's Lockdown Mode misses there. Fonts that workers load are refused, and if Apple's check cannot be used, no web font loads.
- Images: WebP, TIFF and DNG files are checked before iOS decodes them in web pages, Mail, Messages, WhatsApp, Telegram and Signal; up to iOS 17.1 only common image formats open there.
- Patches for TLS certificates (CVE-2026-114015), Brotli (CVE-2026-111497), font rendering (CVE-2026-86950), iMessage (CVE-2025-43200) and USB Restricted Mode (CVE-2025-24200); on older versions also for WebKit animations (CVE-2023-32373), WebKit history (CVE-2022-22620) and the WebGL color space (CVE-2024-23214); and a partial patch for backups (CVE-2026-145459). The TLS, animation and history patches count as Patched, the color space patch counts as Blocked, and the others count as Mitigated.
- From level 2: AirDrop asks before every file, previews of USDZ and Reality 3D files are off, and restoring a backup from a computer is blocked until it is allowed. At level 4: no Siri, Today View or Search while the device is locked.
- Vulnerability report with the status of each CVE from Apple's security advisories that the installed iOS version does not fix ([what Hisn covers](docs/COVERAGE.md)).
- A CVE counts as mitigated only with evidence about that bug. Where a feature or a compiler is off but nothing shows that this affects it, it is shown as General hardening and not counted.
- Security scan for published traces of the Coruna exploit kit and the DarkSword exploit chain, default passwords, SSH settings and file permissions.
- A page in Settings shows whether Hisn is confirmed on your iOS and processor, what differs there and what to do if something breaks; `hisnctl status` says whether it is confirmed.
- Compatibility report to share what works on a device.
- `hisnctl` command line tool, and settings in 16 languages.

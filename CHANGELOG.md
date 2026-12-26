# Changelog

## 1.0.0

First release, for rootless jailbreaks on iOS 15.0 to 18.7.1 and 26.0 to 26.0.1. Tested on an iPhone 14 with iOS 16.5; [TESTING.md](docs/TESTING.md) says what was tried, and [VERSIONS.md](docs/VERSIONS.md) what to expect on other versions.

- Four levels, from no change on ordinary websites to Apple's Lockdown Mode for web pages. Personal Setup chooses the settings from a few simple questions, and every protection has its own switch.
- Web pages: no optimizing JavaScript compilers, no direct access to hardware, no XSLT and no PDF files as pictures at every level. WebGL, WebGPU, Web Audio and rarely used features are off from level 2, all JavaScript compilers and WebAssembly from level 3, WebRTC at level 4.
- Pictures: only common formats in Safari, Mail and messaging apps. WebP, TIFF and DNG files are checked before iOS opens them.
- Repairs in the running system for server certificates (CVE-2026-114015), compressed web data (CVE-2026-111497), drawing of letters (CVE-2026-86950), iMessage (CVE-2025-43200), USB on a locked device (CVE-2025-24200), backups (CVE-2026-145459), and on older versions animations (CVE-2023-32373), page history (CVE-2022-22620) and colours in WebGL (CVE-2024-23214).
- From level 2, AirDrop asks before every file, Quick Look opens no 3D models, and a computer cannot load a backup onto the device until you allow it. At level 4, no Siri and no Today View on the lock screen.
- A vulnerability report for your iOS version that says for every CVE whether Hisn closes it, repairs it, makes it harder or cannot help. The whole list is in [COVERAGE.md](docs/COVERAGE.md).
- A safety check that looks for published traces of known spyware, for risky file permissions and for SSH settings.
- `hisnctl` for the command line, and settings in 16 languages.
- A compatibility report, so that people can show what works on their device. Nothing is sent by itself.

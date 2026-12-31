[Hisn](../README.md) · [CVE list](COVERAGE.md) · [Supported versions](VERSIONS.md) · [Design](DESIGN.md) · **Testing** · [Adding a patch](ADDING_A_FIX.md) · [CVE database](../db/README.md)

# Testing

Version 1.0.0, 25 to 27 December 2026, iPhone 14 (iPhone14,7), iOS 16.5 (20F66), Dopamine 3.0.13. The device tests are in [tests/device](../tests/device/README.md), the Mac tests run with `make test`. "One-time test" marks a measurement whose program is not in this repository.

Version 1.0.1 was checked on the same iPhone on 29 December 2026, at level 4: the DNG check with crafted files, in the preview picker and in iMessage's attachment service, the patches, the backup protections, the certificate patch, the web features and the scan. The other results on this page are from 1.0.0.

Version 1.0.2 changes the Settings pages and the version number; the protections are the code of 1.0.1. On the same iPhone, on 29 December 2026 at level 4, the patches, the web features, the backup protections and the scan were checked again. The DNG check was not repeated.

Version 1.0.3 changes the CVE pages, the compatibility report and the version number; the protections are the code of 1.0.2. On the same iPhone, on 31 December 2026 at level 4, the patches (also with the test programs of `tests/device/fixes`), the web features of open pages and the scan were checked. The web features per level, message apps, the backup protections and the DNG check were not repeated.

No real exploit was used. The tests show that a feature is off or that a deliberately malformed file is rejected.

## On the iPhone

| Test | Result |
|---|---|
| Features that each level turns off, in pages, workers, shared workers and service workers | Off from the documented level, still available below it ([raw results](../tests/device/web/results-iPhone14,7-16.5.json)) |
| 24 common web features | 24, 22, 21 and 16 work at levels 1 to 4. Off from level 2: WebGL and Web Audio. From level 3: WebAssembly. At level 4: IndexedDB, WebRTC, file reading, service workers, MathML |
| Video (one-time test) | MP4 (H.264), HLS streams and MP3 play at levels 3 and 4. MP4 with HEVC does not play at level 4. Safari also tells pages there that it cannot play HLS, so a player that asks first may refuse |
| WebAssembly program of 15 MB with 24,000 functions (one-time test) | Starts and runs at level 1 as fast as without Hisn |
| JIT | At levels 3 and 4, the web process has no RWX memory |
| IOKit in the web process (one-time test) | Allowed before, denied after, checked with `sandbox_check` |
| Malformed WebP in Safari | Rejected at every level; valid WebP opens. Not tested without Hisn |
| iMessage's preview service | JPEG, PNG, HEIC, WebP, TIFF and a good DNG get a preview. AVIF, malformed WebP and malformed DNG do not, and neither do passes, watch faces and orders. Movies and contacts still do |
| Received pass | Sent to BlastDoor without Hisn, not sent with Hisn. This only covers the automatic preview; a pass that the user opens is opened |
| CVE-2026-114015, TLS certificates | An unreadable first certificate is rejected, also in lists of up to 5,000 certificates (one-time test), and accepted without Hisn. The way the patch reads the list after iOS 18.1 was only simulated on this iPhone. The patch is active in AirDrop's service, but no AirDrop transfer with such a certificate was tested. Ten HTTPS sites work as before (one-time test). About 110 to 190 KB more memory per process that uses TLS (single measurements) |
| AirDrop asks before every file (one-time test) | Apple's switch is on from level 2, and `sharingd` can read it. In its code, this is the only place that decides whether a file is accepted without asking, and the switch is read every time. Level 1, a cleanup and the kill switch revert it. An image sent from a Mac with the same Apple Account, which iOS normally accepts automatically, showed the accept or decline prompt; after Decline nothing was saved. The transfer was not repeated with the switch off |
| CVE-2023-32373, WebKit animations (one-time test) | iOS 16.5 has Apple's fix, so a test build of the patch treated the iPhone as iOS 16.4. The patch was active, and 23 ordinary uses of animations and history gave the same results with and without it |
| CVE-2024-23214, WebGL color space | Active; 15 drawings are the same with and without it, two of them with a change of the color space. The patch caught 23 such changes |
| CVE-2026-145459, backups | Active in the iOS backup service. In a test program that uses Apple's backup code, 24 ordinary databases are copied with the same content, received files in the folders that the patch lists are no longer opened as databases (received files elsewhere still are), and deleted rows are not in the copy. With the restore block on, a restore request is rejected and all other requests get through (182 checks) |
| After a userspace reboot (one-time test) | The jailbreak and Hisn start automatically, and no app or service crashed. A minute later, every level 1 patch that iOS 16.5 needs and that a running process uses was active, including the ones in `imagent` (CVE-2025-43200), `profiled` (CVE-2025-24200) and the backup service. `IDSBlastDoorService` and `dataaccessd`, which syncs calendar and contact accounts, load no tweaks and are not patched; `verify` names both |
| Compatibility report | The page tests the web features, finds its own web process and shows the text; `tests/compat/reports.py` reads it. Nothing was sent |
| Loading time per process | Usually 1 to 6 ms, up to 11 ms in Messages |
| Changing settings in Settings | Applied after 0.3 to 1 second |
| Checks in Settings | `verify` answers after 1.2 seconds, the security scan after 1 to 4 |
| Web process killed 8 times from outside (one-time test) | Hisn stays on |
| Deliberate crashes while Hisn loads (one-time test) | Hisn turned itself off after the third one, within 11 seconds |
| Writing to Hisn's files from Safari and from Telegram (one-time test) | Denied |
| Removal and reinstallation | Work; removal at level 4 turns off Lockdown Mode for web pages |
| `harden --fix`, `--undo`, `--fix` | 12 files corrected; undo restores owner and permissions |
| Crash logs of the day | No crash of a process with Hisn |
| Background processes | None |
| Quick Setup | The answers were saved, applied within seconds and shown again when the questions were opened a second time |
| `hisnctl restart` | Ended 8 suspended apps with old settings and their web processes. Apps in use and system processes kept running. Internal apps such as the Lock Screen wallpaper and Search are left out |
| Settings pages | Checked in English and Arabic (right to left), light, dark and with very large text |
| Patches in test programs, without installing the package ([fixes/run.sh](../tests/device/fixes/run.sh)) | Three downloads, 6 one-call decompressions and 16 drawn texts are the same with and without the patches, and every patch finds the function or class that it hooks, on arm64 and arm64e |
| CVE-2026-111497, Brotli (one-time test) | In a test program inside an app folder and under the name of a web process, the three stream functions and `compression_decode_buffer` go to Hisn's decoder, and ordinary data gives the same output. CoreText uses that function to unpack a WOFF2 font |
| CVE-2026-86950, font rendering (one-time test) | In an app, outlines that reach beyond 65536 pixels are rejected, also when a text matrix or transform makes them that large; 40959 pixels and less pass. From a font size of about 1150, CoreGraphics draws without the patched function; whether the bug can be reached that way was not tested |
| WebKit's GPU process (one-time test) | It loads no tweak and no Hisn library. It had the font files of page text open, so it likely draws that text; the drawing itself was not traced |
| Web fonts at level 4 (one-time test) | Files that are not on Apple's Lockdown Mode list are refused with `@font-face` and `FontFace`, and inside SVG, also in SVG shown as an image; they load at level 1. Listed files load, except in workers, where every font is refused |
| PDF files as images in web pages (one-time test) | At levels 1 to 4, a PDF fails as `<img>`, also from `data:` and `blob:` addresses, in `createImageBitmap` and inside SVG. Opening a PDF as a document was not tested, and Safari was not compared without Hisn |
| Image formats and checks in a test program (one-time test) | With a copy of HisnMedia, 13 formats decode instead of 56. The repository's malformed WebP and DNG files are rejected through Image I/O (data, file and incremental), UIImage, Core Image and animation; the good WebP opens, also when it is given as a `data:` address |
| 3D previews (one-time test) | At level 4 a thumbnail of a USDZ file is refused. USD, USDC, OBJ, STL, PLY, ABC, DAE and SCN files do not reach the patched extensions. The full-screen viewer was not tried |
| Lock Screen at level 4 (one-time test) | Apple's two settings for Siri and Today View while locked read as off. What the locked iPhone then offers, including Search, was not tried |
| CVE-2025-24200, other settings (one-time test) | With the patch active in `profiled`, Hisn could still change its two Lock Screen settings. A locked iPhone with a USB accessory was not tried |
| CVE-2025-31200, audio decoder (one-time test) | Core Audio lists 31 formats that it can decode, without `apac`, has no decoder for it, and `AudioConverterNew` from `apac` fails. That this bug is in the APAC decoder comes from outside research |

### Speed

Time for the same work compared with Hisn off (`tests/device/web/speed.html`), and Speedometer 3.0 (one-time test) without the subtests that use web components, which do not run in Lockdown Mode.

| | Level 1 | Level 2 | Level 3 | Level 4 |
|---|---|---|---|---|
| Integers | 3.0× | 3.1× | 4.8× | 4.9× |
| Floating point | 4.2× | 4.2× | 9.8× | 9.3× |
| Typed arrays | 2.5× | 2.6× | 28× | 28× |
| Objects | 7.6× | 8.2× | 26× | 101× |
| Function calls | 9.0× | 9.8× | 47× | 60× |
| Arrays | 5.1× | 5.2× | 16× | 17× |
| Strings | 5.3× | 5.3× | 12× | 14× |
| JSON | 1.1× | 1.1× | 1.2× | 1.2× |
| Regular expressions | 1.2× | 1.0× | 7.3× | 7.5× |
| WebAssembly, calculation | 2.0× | 2.0× | not available | not available |
| WebAssembly, memory access | 1.0× | 1.0× | not available | not available |
| The number loop of the web check | 9.6× | 9.6× | 9.9× | 10× |

| | Hisn off | Level 1 | Level 3 | Level 4 |
|---|---|---|---|---|
| Speedometer 3.0 (higher is better) | 15.4 | 15.4 | 10.5 | 8.8 |

Some of these tasks take only 3 to 6 ms without Hisn, so their numbers vary by a third between runs. Speedometer was not run at level 2, which uses the same JIT settings as level 1. It behaves like normal web apps, which spend little time in long calculations.

## On a Mac

- Image checks: 1,696 valid images and fonts, none rejected. 134 structural cases, all with the expected result: 73 malformed ones rejected, 61 valid or truncated ones accepted. 29,609 truncated WebP files, as they occur while loading: 6 were held back until complete. About a million random changes with AddressSanitizer: no crash. Files that Google's decoder still opened after a change were never rejected.
- 59 real camera and TIFF files (one-time test): none rejected.
- The slowest malicious file takes about 80 ms.
- An image file that is truncated while it is being checked (one-time test): 20,458 files opened during constant changes, no crash and none rejected by mistake.
- After iOS 18.1 the certificate patch reads a list that Apple does not document. It was checked on macOS 27.3, which has the same list.
- Patches: 1,003 checks with mock versions of Apple's classes.
- Dylibs in a process: 963 checks of what each level turns on, which settings file is accepted, and that a component that does not work reports it.
- The parser for compatibility reports rejects truncated texts, links, mentions, HTML, unknown lines and combinations that no device has, and counts an issue only once.
- The root tool, settings logic, crash guard and database have their own tests, all part of `make test`.

## From source only

[VERSIONS.md](VERSIONS.md) lists what is expected to work on iOS 15.0 to 26.0.1. Except for iOS 16.5, it is based on the published WebKit source and Apple's SDKs, not on devices.

## Not tested

- Any other device or iOS version. On iOS 16.0 to 16.4 and 16.6 to 16.7, the IOKit switch might affect how some pages are drawn; on 16.5 it did not.
- Real exploits.
- The patch for WebKit history (CVE-2022-22620, iOS 15.0 to 15.3) on a device: iOS 16.5 no longer has the vulnerable function. Its logic was tested on a Mac.
- A complete backup and a complete restore with a computer.
- An AirDrop transfer with a certificate as in CVE-2026-114015, and an accepted transfer: the tested one was declined.
- WebGPU, which only iOS 26 offers to web pages.
- Lockdown Mode for the whole device together with level 4.
- Signal and Mail (not installed on the test device).
- The image checks and format list inside live Messages, WhatsApp and Telegram with malformed files; only test programs and iMessage's preview service were used.
- Opening a PDF file as a document, and the full-screen 3D viewer.
- The pages Hisn on Your iOS and Supported iOS Versions.
- What a locked iPhone offers at level 4, including Search.
- Battery use. Nothing runs in the background, so no effect is expected, but it was not measured.
- Daily use over several days, and a large number of real sites.

## Known issues

- Lossless WebP images with more than about 25 million symbols are rejected, because checking them would take too long.
- From iOS 17 on, a web page can still load a font at level 4, inside an SVG image. This comes from WebKit's source, not from a test.
- Level 4 changes an iOS preference. If the jailbreak is removed without removing Hisn first, web pages stay in Lockdown Mode until Hisn is installed again and set to a lower level. Siri, Today View and Search also stay off on the Lock Screen; they can be turned on again in Settings > Face ID & Passcode. From level 2, AirDrop also keeps asking before every file. Hisn stores a marker next to these preferences, so a later installation can revert them.

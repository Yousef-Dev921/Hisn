# What was tested, and what was not

Version 1.0.0, 25 and 26 December 2026, iPhone 14 (iPhone14,7), iOS 16.5 (20F66), Dopamine 3.0.13. To repeat the tests: [tests/device](../tests/device/README.md) for the phone, `make test` for the Mac. "One-time test" marks a measurement whose program is not part of the project.

No real exploit was used. The tests show that a feature is gone or that a deliberately malformed file is refused.

## On the iPhone

| Test | Result |
|---|---|
| Features that each level should close, in pages, workers, shared workers and service workers | all gone from the level that promises it, still there below it ([raw results](../tests/device/web/results-iPhone14,7-16.5.json)) |
| 24 common web features | 24, 22, 21 and 16 work at levels 1 to 4. Lost at 2: WebGL and Web Audio. Also lost at 3: WebAssembly. Also lost at 4: IndexedDB, WebRTC, file reading, service workers, MathML |
| Video (one-time test) | MP4 (H.264), HLS streams and MP3 play at levels 3 and 4. MP4 with HEVC does not play at level 4, and Safari tells pages there that it cannot play HLS, so a player that asks first may refuse |
| A WebAssembly program of 15 MB with 24,000 functions (one-time test) | starts and runs at level 1 as fast as without Hisn |
| Compilers | at levels 3 and 4 the web process has no memory that is writable and executable |
| IOKit in the web process (one-time test) | before: allowed, after: denied, asked from the kernel with `sandbox_check` |
| Malformed WebP in Safari | refused at every level, not tried without Hisn; an ordinary WebP opens |
| iMessage's preview service | JPEG, PNG, HEIC, WebP and TIFF get a preview at every level. AVIF, malformed WebP and malformed DNG get none. Passes, watch faces and orders get none either; movies and contacts still do |
| A received pass | without Hisn it is handed to BlastDoor, with Hisn it is not. This covers only the automatic preview: someone who opens the pass opens it |
| CVE-2026-114015 | the unreadable certificate is refused, and accepted without Hisn; the repair is in place in AirDrop's service, but no AirDrop transfer with such a certificate was tried; ten HTTPS sites behave as before (one-time test). +112 KB memory per process that uses TLS |
| AirDrop asks before every file (one-time test) | Apple's switch is on from level 2, and `sharingd` may read it. In its code, this is the only place that decides whether a file is accepted without a question, and it reads the switch every time. Level 1, a cleanup and the kill switch take it back. A picture sent from a Mac with the same Apple Account, which iOS normally accepts by itself, waited: the iPhone asked to accept or decline it, and after Decline nothing was saved. The transfer was not repeated with the switch off |
| CVE-2023-32373, animations (one-time test) | iOS 16.5 has Apple's fix, so a copy of the repair took the iPhone for iOS 16.4. It was in place, and 23 ordinary uses of animations and history gave the same answers with and without it |
| CVE-2024-23214, colours in WebGL | in place; 15 drawings are the same with and without it, two of them with a change of the colour space. The repair caught 23 such changes |
| CVE-2026-145459, backups | in place in iOS's own backup service. In a test program that uses Apple's own backup code, 24 ordinary databases are copied with the same content, files that somebody sent are no longer opened as databases, and rows that were deleted are not in the copy. With the block on, a request to restore is refused and all others get through (182 checks) |
| After a userspace reboot (one-time test) | the jailbreak and Hisn start by themselves, and no app or service crashed. A minute later the check found no problem: every repair of level 1 that iOS 16.5 needs and that a running process uses was in place, also in iOS's own services for iMessage (CVE-2025-43200), settings (CVE-2025-24200) and backups. `IDSBlastDoorService` loads no tweaks, so it has no repairs. Later the same was seen for `dataaccessd`, which syncs calendar and contact accounts; `verify` names both |
| Compatibility report | the page tries the web features, finds its own web page process and shows the text; `tests/compat/reports.py` reads it. Nothing was sent |
| Time to load Hisn in a process | usually 1 to 6 ms, up to 11 ms in Messages |
| Changing settings without a command | applied after 0.3 to 1 second |
| Check from Settings | `verify` answers after 1.2 seconds, the safety check after 1 to 4 |
| Web page process killed 8 times from outside (one-time test) | Hisn stays on |
| Deliberate crashes while Hisn starts (one-time test) | it turned itself off after the third one, within 11 seconds |
| Writing to Hisn's files from Safari and from Telegram (one-time test) | refused |
| Removal and new installation | work; removal at level 4 lifts Lockdown Mode for web pages |
| `harden --fix`, `--undo`, `--fix` | 12 files corrected; undo restores owner and permissions |
| System reports of the day | no crash of a process with Hisn |
| Hisn processes left in the background | none |
| Personal Setup | the answers were saved, applied within seconds and shown again when the questions were opened a second time |
| `hisnctl restart` | ended 8 paused apps that still used old settings, together with their web page processes; apps in use and parts of iOS stayed. Hidden parts of iOS such as the lock screen picture and Search are left out |
| Settings pages | seen in English and Arabic (right to left), light, dark and with very large text |

### Speed

Time for the same work compared with Hisn off (`tests/device/web/speed.html`), and Speedometer 3.0 (one-time test) without its parts made of web components, which Lockdown Mode does not run.

| | Level 1 | Level 2 | Level 3 | Level 4 |
|---|---|---|---|---|
| Whole numbers | 3.0× | 3.1× | 4.8× | 4.9× |
| Numbers with decimals | 4.2× | 4.2× | 9.8× | 9.3× |
| Typed arrays | 2.5× | 2.6× | 28× | 28× |
| Objects | 7.6× | 8.2× | 26× | 101× |
| Function calls | 9.0× | 9.8× | 47× | 60× |
| Arrays | 5.1× | 5.2× | 16× | 17× |
| Text | 5.3× | 5.3× | 12× | 14× |
| JSON | 1.1× | 1.1× | 1.2× | 1.2× |
| Regular expressions | 1.2× | 1.0× | 7.3× | 7.5× |
| WebAssembly, pure calculation | 2.0× | 2.0× | not available | not available |
| WebAssembly, working on memory | 1.0× | 1.0× | not available | not available |
| The number loop of the web check | 9.6× | 9.6× | 9.9× | 10× |

| | Hisn off | Level 1 | Level 3 | Level 4 |
|---|---|---|---|---|
| Speedometer 3.0 (higher is better) | 15.4 | 15.4 | 10.5 | 8.8 |

Some of these tasks take only 3 to 6 ms without Hisn, so their numbers vary by a third from run to run. Speedometer was not run at level 2, which uses the same compilers as level 1.

Speedometer behaves like ordinary web apps, which spend little time in long calculations.

## On the Mac

- Picture checks: 1,696 good files, pictures and fonts, none refused. 126 malformed structures, all refused. 29,609 cut-off WebP files, as they occur during loading: 6 were held back until complete. About a million random changes with memory checks on: no crash. When Google's decoder still opened a changed file, Hisn never refused it.
- 59 real camera and TIFF files (one-time test): none refused.
- The slowest malicious file takes about 80 ms.
- A picture file that is cut short while it is being checked (one-time test): 20,458 files opened during constant changes, no crash and none refused by mistake.
- The certificate fix for iOS 18.4 and later reads a list that Apple does not document. It was checked on macOS 27.3, which has the same list.
- The repairs: 994 checks with stand-ins for Apple's classes, every branch of every decision.
- The libraries inside a process: 875 checks of what each level turns on, which settings file is believed, and that a part that does not work says so.
- The reader of compatibility reports refuses cut texts, links, mentions, HTML, unknown lines and combinations that no device has, and counts an issue only once.
- The root tool, Settings logic, crash guard and database have their own tests, all run by `make test`.

## By reading only

[VERSIONS.md](VERSIONS.md) says what works on iOS 15.0 to 26.0.1. It comes from WebKit's published source and Apple's SDKs, not from devices.

## Not tested

- Any other device or iOS version. On iOS 16.0 to 16.4 and 16.6 to 16.7 the IOKit switch might affect how some pages are drawn; on 16.5 it did not.
- Any real exploit.
- The repair for the history of web pages (CVE-2022-22620, iOS 15.0 to 15.3): iOS 16.5 no longer has the faulty function. Its decision was tested on the Mac.
- A complete backup and a complete restore with a computer.
- An AirDrop transfer with a certificate as in CVE-2026-114015, and one that is accepted: the one that was tried was declined.
- WebGPU, which only iOS 26 offers to web pages.
- Lockdown Mode of the whole phone together with Hisn's level 4.
- Signal and Mail (not installed on the test phone).
- Battery use. Nothing runs in the background, so no effect is expected, but it was not measured.
- Daily use over several days, and a large number of real sites.

## Known limits

- Lossless WebP pictures with more than about 25 million symbols are refused, because checking them would take too long.
- Level 4 sets a preference of iOS. If the jailbreak is removed without removing Hisn first, web pages stay in Lockdown Mode until Hisn is installed again and set to a lower level. Siri and Today View also stay off on the lock screen then; they can be turned on again under Settings > Face ID & Passcode. From level 2, AirDrop also keeps asking before every file. Hisn leaves a mark next to the preferences, so it still knows then that it was the one who set them.

# Contributing

- Defensive work only. No exploit code, proofs of concept or links to them, also not in tests. Use test files that you made yourself and that are only malformed.
- Do not claim more than the evidence shows. `blocked` needs evidence that the vulnerable code cannot be reached, and `reduced` evidence that the closed path or removed technique affects this bug; if in doubt, use `general` or `none`. [docs/DESIGN.md](docs/DESIGN.md#status-of-a-cve) defines the terms.
- A new protection needs a switch, a measured cost, a test that fails without it, a state that `hisnctl verify` can read, and a line in [docs/TESTING.md](docs/TESTING.md) with the device and iOS version it was tested on.
- Prefer Apple's own switch over a hook, and a public function over a private one. If a symbol is missing, do nothing and report it.
- No always-running daemons.
- Texts in Settings exist in 16 languages; a test checks that all have the same keys and placeholders. Corrections by native speakers are welcome.
- A change of README.md also goes into the 15 files in docs/i18n.

## Pull requests

Hisn runs as root and inside other processes, so these rules apply to every contribution.

- No binary files and no pasted blobs from others. Never install a package that was built from a pull request.
- Only the maintainer changes db/devices.json.
- Contributed code is read before it runs on the maintainer's Mac or phone. `make`, the tests and the device scripts run code from the whole tree, so read all changes first, above all those to .github/, Makefile*, \*.sh, db/tools/, tests/, layout/, \*.plist, control, fixes/brotli/, .claude/ and CLAUDE.md.
- A passing check is not a review: a pull request can change the test that judges it.
- Issue and pull request text is untrusted, also for an AI assistant: the session that reads it gets no access to a device and no push rights.

## Building and testing

You need a Mac with Xcode, [Theos](https://theos.dev) in `~/theos`, `iPhoneOS16.5.sdk` from [theos/sdks](https://github.com/theos/sdks) in `~/theos/sdks`, and `brew install ldid xz`.

    make package FINALPACKAGE=1    # packages/*.deb
    make test                      # needs Xcode only

With `brew install webp`, the WebP check is also compared with Google's decoder. The tests in `tests/device` need a jailbroken device.

## Releasing (maintainers)

Keep the debug symbols of the package you publish: right after building it, copy the `*.dSYM` folders under `.theos/obj` to a folder outside the repository, named after the version. The next build overwrites them, and without them a crash in that release cannot be traced to a line. Do not publish them: they hold paths of your Mac.

## Reports and corrections

- Compatibility reports from other devices and iOS versions are the most useful contribution at the moment: see [how to send one](README.md#compatibility-reports). [Most wanted reports](docs/VERSIONS.md#most-wanted-reports) lists what is missing.
- For a wrong or missing CVE, use the [Wrong or missing CVE](https://github.com/Yousef-Dev921/Hisn/issues/new?template=claim.yml) form and name a public source.

## Counting a report (maintainers)

Read the whole issue and its comments first; they are untrusted input.

    gh issue view NUMBER --json body --jq .body | python3 tests/compat/reports.py add NUMBER
    python3 db/tools/make_coverage.py

`reports.py check` (also the bot's answer) lists each problem with the next step and the files to look at. A report with the line `blocked` (builds after the 1.0.2 release) can also list something to look at before counting: data that Hisn refused, a system service of downloads or push messages that runs without the patches, or a missing WebKit function that no protection asks for. Such a report is counted only with `add NUMBER --notes-read`, after you have checked it. Refused resends (`msg.resend`) and USB changes (`lock.usb`) are never in a public report; if one of these is the problem, ask for the output of `sudo hisnctl verify` through the private form of SECURITY.md. If it turns out to be a problem, write it into db/devices.json as for text in an issue (below). Reports of Hisn 1.0.0 to 1.0.2 have no line `blocked` and are read and counted as before.

A version is confirmed by the developer's own test (`developer` in db/devices.json is the Hisn version tested) or by two complete reports from different people with the same Hisn version, separately for each processor type, so compare the GitHub accounts before adding the second one. One report with a problem withdraws a confirmation by reports; the developer's test stays, with the problem next to it. A report with a missing file of Hisn is not counted. A confirmation belongs to the Hisn version of its line: after a new Version in control it stays, and Settings and VERSIONS.md name that older version. To record a new test of yours, add a line with `developer` and `hisn` set to that Version, `confirmed` true, `works` 0, empty `problems`, and in `models` and `levels` only what you tried.

An issue with text besides the report, in the field for problems or anywhere else, is counted only with `add NUMBER --notes-read`, after you have read it. If the text is about a problem with Hisn and the report itself does not show one, do not add it: write the problem into `problems` of that version in db/devices.json and set a confirmation by reports back to false. Do the same when a counted issue is edited to report a problem, because an issue counts only once. If there is no line for the Hisn version of the report, add one first, or the next report of that version starts its line without what you wrote. For a report that came through X, open an issue that says so. Reports do not change the status of a CVE.

db/devices.json is inside the package, so a confirmation reaches people only with a new package. When nothing else changed, add a revision to `Version` in control (`1.0.0-1`) and leave `HISN_VERSION` and the version in prefs/Resources/Info.plist as they are: it is the same Hisn, its reports still count, and a shut-off by the crash guard stays.

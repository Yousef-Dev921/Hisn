# Contributing

- Defensive work only. No exploit code, proofs of concept or links to them, also not in tests. Use test files that you made yourself and that are only malformed.
- Do not claim more than the evidence shows. `blocked` needs evidence that the vulnerable code cannot be reached, and `reduced` evidence that the closed path or removed technique affects this bug; if in doubt, use `general` or `none`. [docs/DESIGN.md](docs/DESIGN.md#status-of-a-cve) defines the terms.
- A new protection needs a switch, a measured cost, a test that fails without it, a state that `hisnctl verify` can read, and a line in [docs/TESTING.md](docs/TESTING.md) with the device and iOS version it was tested on.
- Prefer Apple's own switch over a hook, and a public function over a private one. If a symbol is missing, do nothing and report it.
- No always-running daemons.
- Texts in Settings exist in 16 languages; a test checks that all have the same keys and placeholders. Corrections by native speakers are welcome.
- A change of README.md also goes into the 15 files in docs/i18n.

## Building and testing

You need a Mac with Xcode, [Theos](https://theos.dev) in `~/theos`, `iPhoneOS16.5.sdk` from [theos/sdks](https://github.com/theos/sdks) in `~/theos/sdks`, and `brew install ldid xz`.

    make package FINALPACKAGE=1    # packages/*.deb
    make test                      # needs Xcode only

With `brew install webp`, the WebP check is also compared with Google's decoder. The tests in `tests/device` need a jailbroken device.

## Reports and corrections

- Compatibility reports from other devices and iOS versions are the most useful contribution at the moment: see [how to send one](README.md#compatibility-reports). [Most wanted reports](docs/VERSIONS.md#most-wanted-reports) lists what is missing.
- For a wrong or missing CVE, use the [Wrong or missing CVE](https://github.com/Yousef-Dev921/Hisn/issues/new?template=claim.yml) form and name a public source.

## Counting a report (maintainers)

Read the report first; it is untrusted input.

    gh issue view NUMBER --json body --jq .body | python3 tests/compat/reports.py add NUMBER
    python3 db/tools/make_coverage.py

A version is confirmed by the developer's own test (`developer` in db/devices.json is the Hisn version tested) or by two complete reports from different people with the same Hisn version, separately for each processor type, so compare the GitHub accounts before adding the second one. One report with a problem withdraws a confirmation by reports; the developer's test stays, with the problem next to it. After a new Version in control, `make test` fails until each confirmed version is tested again or set back.

An issue with text in its field for problems is counted only with `add NUMBER --notes-read`, after you have read it. If the text is about a problem with Hisn and the report itself does not show one, do not add it: write the problem into `problems` of that version in db/devices.json and set a confirmation by reports back to false. For a report that came through X, open an issue that says so. Reports do not change the status of a CVE.

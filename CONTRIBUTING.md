# Contributing

- Defensive work only. No exploit code, proofs of concept or links to them, also not in tests. Test with files you make yourself that only have the wrong structure.
- Never claim more than was shown. `blocked` needs evidence that the code path cannot be reached; when in doubt use `reduced` or `none`. [docs/DESIGN.md](docs/DESIGN.md) defines the words.
- Every new protection needs: a switch, a measured cost, a test that fails without it, a state that `hisnctl verify` can read, and a line in [docs/TESTING.md](docs/TESTING.md) saying on which device and iOS version it was tested.
- Prefer a switch that Apple already built over patching a function, and a public function over a private one. If a symbol is missing, do nothing and report it.
- Nothing may keep running in the background.
- Build: a Mac with Xcode, [Theos](https://theos.dev) in `~/theos`, `brew install ldid xz`, and `iPhoneOS16.5.sdk` from [theos/sdks](https://github.com/theos/sdks) in `~/theos/sdks`. Then `make package FINALPACKAGE=1`; the package is in `packages/`.
- Tests: `make test` on a Mac with Xcode; it needs no Theos. With `brew install webp` the WebP check is also compared with Google's own decoder. The checks in `tests/device` need a jailbroken phone.
- Most useful now: reports from other devices and iOS versions. **Settings → Hisn → Help Improve Hisn** makes one in a few seconds; [Most wanted reports](docs/VERSIONS.md#most-wanted-reports) lists what is still missing. The form [Compatibility report](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) takes the text, and a check answers what it shows. Without a GitHub account, send the text to [@yousef_dev921](https://x.com/yousef_dev921) on X.
- A wrong or missing CVE: use the form [Wrong or missing CVE](https://github.com/Yousef-Dev921/Hisn/issues/new?template=claim.yml) and name a public source.
- Texts in Settings exist in 16 languages; a test checks that all have the same keys and placeholders. Corrections by native speakers are welcome.

## Counting a report

For maintainers. Read the report first; it is a text from a stranger.

    gh issue view NUMBER --json body --jq .body | python3 tests/compat/reports.py add NUMBER
    python3 db/tools/make_coverage.py

Two complete reports from different people confirm a version for one kind of processor, so compare the GitHub accounts before you add the second one. A report that came through X gets an issue of its own, opened by the maintainer, that says so. A report never changes what Hisn claims about a flaw.

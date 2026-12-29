[Hisn](../README.md) · [CVE list](COVERAGE.md) · [Supported versions](VERSIONS.md) · [Design](DESIGN.md) · [Testing](TESTING.md) · **Adding a patch** · [CVE database](../db/README.md)

# Adding a patch or a protection

There are four ways to handle a CVE. Prefer the ones at the top of the table, because less can break.

| Method | When | Where | Example |
|---|---|---|---|
| Apple's own switch | iOS has a setting that makes the vulnerable code unreachable | `web/`, `tool/` | WebGL off, Siri on the Lock Screen off, AirDrop always asks |
| Check before the vulnerable code | malicious data has a structure that valid data never has | `media/`, `shared/hisn_verify.c` | WebP, DNG |
| Patch | the cause is published and a small condition is enough | `fixes/` | TLS certificates, iMessage |
| Database only | the bug cannot be fixed from a tweak | `db/` | kernel bugs |

Do not patch a bug if its cause is not public, if the patch cannot be tested with valid data, or if a mistake could cause data loss. The general rules are in [CONTRIBUTING.md](../CONTRIBUTING.md).

## Adding a patch

A patch is one file in `fixes/` and one line in `shared/hisn_fixes.h`. The dylib, the policy, `hisnctl` and the Settings page all read that line. A patch that needs a private WebKit function also adds its name in `shared/hisn_symcache.c` and `tool/HCore.m`, because `hisnctl` looks those up once and WebContent only reads the result.

1. **Understand the cause** from a public source, and check that the vulnerable code is in your iOS version. If it is not, add `absent` in `db/overrides.json` and stop.
2. **Add the line** in `shared/hisn_fixes.h`: in this order: id, short name, setting, mitigation id, first level, CVE, the first vulnerable iOS version (`""` when 15.0 has it), the first version of each major that has Apple's fix, and the only vulnerable process (`""` when there are several). Hisn skips the patch on fixed versions.
3. **Write `fixes/fix_NAME.c`** with one `hisn_fix`:

   ```c
   const hisn_fix hisn_fix_ID = {
       "/Example.framework/Example",   // the vulnerable library; the patch waits until it is loaded
       here,                           // which processes need it (NULL: all that load the library)
       install,                        // installs the hook; true on success
       false                           // true if it hooks Objective-C methods, see below
   };
   ```

   `ID` is the first column of your line in `shared/hisn_fixes.h` (for example `hisn_fix_GLYPH`); the file name uses the second column (`fix_glyph.c`).

   - If a name is missing, `install` must change nothing and return false. `hisnctl verify` reports it.
   - dyld announces a library shortly before its Objective-C classes exist. With `true` as the last value, `install` is called again after 1 to 256 ms, so it must be able to fail without having changed anything.
   - For rejected data, return the same result that iOS returns for ordinary invalid data, and call `hisn_fix_refused`.
   - Find functions with `dlsym`. Linking a framework would load it into every process.
   - Keep `here` narrow. A hook costs a process 64 to 112 KB.
4. **Database:** add the mitigation id to `MITS` in `db/tools/build_db.py`, the CVE to `db/overrides.json` (`repaired` if the patch corrects the cause wherever the library loads, `reduced`, with a `specific` note on how it affects the bug, if it only covers a part of it), and a heading with the test result to `MITIGATIONS` and a row to `ROWS` in `db/tools/make_coverage.py` (and to `CHECK` if an internal detail was only confirmed on iOS 16.5). Rebuild as described in [db/README.md](../db/README.md).
5. **Texts:** the switch needs a title and an explanation, `KEY` and `KEY_SUB`, in all 16 files `prefs/Resources/*/Localizable.strings`. `KEY` is the name of the setting in capitals, with `_` for the dot (`media.models` → `MEDIA_MODELS`). `make -C prefs hosttest` names any that are missing. The switch also gets an icon: one line in `HisnIconFor` in `prefs/HisnLogic.m`, with the name of a drawing in `prefs/HisnIcons.m`.
6. **Mac test** in `tests/fixes/test.m`: mock versions of Apple's classes, every branch, and valid data with the same result as before.
7. **iPhone test:** `tests/device/fixes/run.sh` compares valid data with and without all patches and shows whether each one could be installed. It does not install the package.
8. **Other iOS versions:** add the names you need to `tests/compat/symbols.py` and run it. It looks them up in the symbol lists of Apple's SDKs from iOS 15.2 to 26.0. Add them to the lists in `tests/compat/firmware.py` too, which checks a build itself:
   `python3 tests/compat/firmware.py CACHE` reads its shared cache and says for each thing Hisn uses whether it is there, and for a missing WebKit function or Objective-C method which names are close.
   With `--programs` it also reads what Hisn uses inside Apple's programs. How to get both is at the top of the file.

`make test` runs all Mac tests. It also compares step 2 with the database, so a wrong version number fails.

## Tests

| Test | Finds |
|---|---|
| `tests/fixes` | wrong decisions, missing callbacks, damaged downloads, memory errors |
| `tests/libraries` | a protection that is not turned on or is reported although it does not work, untrusted settings files |
| `tests/verify` | valid images rejected, malformed ones accepted, crashes with random changes |
| `tests/compat/symbols.py` | functions that an iOS version does not have |
| `tests/compat/test_firmware.py` | something that Hisn uses and `firmware.py` does not check |
| `tests/compat/test_reports.py` | reports that are parsed wrongly, untrusted text that is passed on |
| `tool/test/run.sh` | settings, levels, kill switch, crash guard, reports, file permissions |
| `prefs` (`hosttest`) | missing texts, differences between Settings and `hisnctl` |
| `db/tools/test_db.py` | status without evidence, versions that do not match Apple's, missing advisories |
| `tests/device/fixes` | patches that cannot be installed, changed downloads or text, memory and time |
| `tests/device/web` | features that are still available at a level that turns them off |

## Testing another device or iOS version

1. `python3 db/tools/make_coverage.py --version 17.0` prints the CVEs of that version. [VERSIONS.md](VERSIONS.md) shows which protections are expected to work there.
2. Run `tests/device/fixes/run.sh` before installing the package.
3. Install, reboot userspace, open Safari and Messages, and then **Settings → Hisn → Help Improve Hisn**. The page tests the web features and shows a report; `hisnctl report` gives the same text without the web part. `python3 tests/compat/reports.py check FILE` explains a report: which part is not active, and which function has another name in this version.
4. Run the web checks in [tests/device](../tests/device/README.md) at all four levels.
5. Send the report with the form [Compatibility report](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml). After that, [TESTING.md](TESTING.md) can list the version as tested.

# Adding a repair or a protection

First choose the kind of work. The higher in this table, the better: fewer things can go wrong.

| Way | When | Where | Example |
|---|---|---|---|
| Apple's own switch | iOS has a setting that keeps the faulty code out of reach | `web/`, `tool/` | WebGL off, Siri on the lock screen off, AirDrop always asks |
| Check before the faulty code | the harmful data has a structure that good data never has | `media/`, `shared/hisn_verify.c` | WebP, DNG |
| Repair | the cause is published and a small condition is enough | `fixes/` | server certificates, iMessage |
| Data only | nothing can be done, but people should know | `db/` | kernel flaws |

Leave a flaw alone if the cause is not public, if the repair cannot be tested with ordinary data, or if a mistake could cost data. [Contributing](../CONTRIBUTING.md) has the general rules.

## A repair in eight steps

A repair is one file in `fixes/` and one line in `shared/hisn_fixes.h`. The library, the policy, `hisnctl` and the Settings page read that line, so nothing else in the code has to know about it. One exception: a repair that needs a private function of WebKit also adds its name in `shared/hisn_symcache.c` and `tool/HCore.m`, because `hisnctl` looks those up once and pages only read the result.

1. **Understand the cause** from a public source, and check that the faulty code is in the iOS version you have. If it is not, add `absent` in `db/overrides.json` and stop.
2. **Add the line** in `shared/hisn_fixes.h`: id, short name, setting, mitigation id, first level, CVE, and the first iOS version of each major that has Apple's fix. On those versions Hisn leaves the repair out by itself. If the faulty code came with a later version, also give the first one that has it.
3. **Write `fixes/fix_NAME.c`** with one `hisn_fix`:

   ```c
   const hisn_fix hisn_fix_NAME = {
       "/Example.framework/Example",   // the library with the flaw; the repair waits until it is loaded
       here,                           // which processes are concerned (NULL: all that load the library)
       install,                        // changes the code; true if it is in place
       false                           // true if it changes Objective-C methods, see below
   };
   ```

   - `install` must change nothing when a name is missing, and return false. `hisnctl verify` then says so.
   - The system announces a library a moment before its Objective-C classes exist. With `true` as the last value, `install` is called again after 1 to 256 ms. Such a repair must be able to fail without having changed anything.
   - Give refused data the same result that iOS gives for ordinary bad data, and call `hisn_fix_refused`.
   - Find functions with `dlsym`. Linking a framework would load it into every process.
   - Keep `here` narrow. A hook costs a process 64 to 112 KB.
4. **Database:** add the mitigation id to `MITS` in `db/tools/build_db.py`, the CVE to `db/overrides.json` (`repaired` if the repair corrects the cause wherever the library loads, `reduced` if it only covers a part of it), and a heading with what was tried to `MITIGATIONS` and `WORKS` in `db/tools/make_coverage.py`. Rebuild as described in [db/README.md](../db/README.md).
5. **Texts:** the switch needs a title and an explanation, `KEY` and `KEY_SUB`, in all 16 files `prefs/Resources/*/Localizable.strings`. `KEY` is the name of the setting in capitals, with `_` for the dot (`media.models` → `MEDIA_MODELS`). `make -C prefs hosttest` names any that are missing. The switch also gets an icon: one line in `HisnIconFor` in `prefs/HisnLogic.m`, with the name of a drawing in `prefs/HisnIcons.m`.
6. **Mac test** in `tests/fixes/test.m`: stand-ins for Apple's classes, every branch of the decision, and ordinary data with the same result as before.
7. **iPhone test:** `tests/device/fixes/run.sh` compares ordinary data with and without all repairs and shows whether each one finds its place. It installs nothing.
8. **Other iOS versions:** add the names you need to `tests/compat/symbols.py` and run it. It looks them up in Apple's function lists from iOS 15.2 to 26.0.

`make test` runs all tests that a Mac can do. Among other things it compares step 2 with the database, so a wrong version number does not get through.

## What each test protects against

| Test | Finds |
|---|---|
| `tests/fixes` | wrong decisions, a caller that never gets an answer, damaged downloads, memory errors |
| `tests/libraries` | a protection that is not turned on, or that is reported although it does not work; a settings file that must not be believed |
| `tests/verify` | good pictures refused, malformed ones accepted, crashes with random changes |
| `tests/compat/symbols.py` | functions that an iOS version does not have |
| `tests/compat/test_reports.py` | a report that is read wrongly, or a text from a stranger that gets further than it should |
| `tool/test/run.sh` | settings, levels, kill switch, crash guard, reports, file permissions |
| `prefs` (`hosttest`) | missing texts, a Settings page that says something else than `hisnctl` |
| `db/tools/test_db.py` | claims without evidence, versions that do not match Apple's, lost advisories |
| `tests/device/fixes` | repairs that iOS loads differently than expected, changed downloads or text, memory and time |
| `tests/device/web` | features that are still there although a level promises that they are gone |

## Another iPhone or iOS version

1. `python3 db/tools/make_coverage.py --version 17.0` prints the flaws of that version. [VERSIONS.md](VERSIONS.md) says which protections should work there.
2. Run `tests/device/fixes/run.sh` before you install anything.
3. Install, reboot userspace, open Safari and Messages, and then **Settings → Hisn → Help Improve Hisn**. The page tries the web features by itself and shows a report; `hisnctl report` gives the same text without the web part. `python3 tests/compat/reports.py check FILE` says what a report means: which part is not in place, and which function has another name in this version.
4. Run the web checks in [tests/device](../tests/device/README.md) at all four levels.
5. Send the report with the form [Compatibility report](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml). Only then may [TESTING.md](TESTING.md) name the version as tested.

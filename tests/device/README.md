# On-device checks

These need a jailbroken phone and the Mac. They use only files made for these tests: some have a wrong structure, none is an exploit. Results so far: [docs/TESTING.md](../../docs/TESTING.md).

## Web features per level

    python3 web/serve.py LEVEL

Forward the port (`ssh -R 8099:127.0.0.1:8099 root@PHONE`), choose the level, close Safari and open `http://127.0.0.1:8099`. The script says for every protection whether its feature is really gone in pages, workers, shared workers and service workers. Run level 0 (`hisnctl disable`) first and pass its number as `--off-ms` to check the JavaScript compilers too. `--font FILE.ttf` adds the web font check; any font whose letters are not all equally wide will do.

More pages use the same script: `features.html` tries 24 common features, `speed.html` measures calculations, `webgl.html` compares drawings, and `repairs.html` compares ordinary uses of animations and history. With `--save FILE.json` for every run, results are kept together and compared with level 0.

## iMessage attachments

`transcoder.m` asks iMessage's attachment service for previews of local files. Nothing is sent.

    xcrun -sdk iphoneos clang -arch arm64 -miphoneos-version-min=15.0 -fobjc-arc -framework Foundation -framework CoreGraphics transcoder.m -o transcoder
    ldid -Stranscoder.plist transcoder

Put test files in `/var/mobile/Library/SMS/hisn-test/` and run it as `mobile` with their paths. Expected: a size for JPEG, PNG, HEIC, WebP and TIFF, `refused` for malformed files, and `unanswered: 0`. Remove the folder afterwards. The service sets a picture list of its own and quits if that call fails, so this test shows whether attachments still get previews.

`previews.m` shows which program would make the preview, so it also covers passes, which cannot be made without Apple's signature:

    xcrun -sdk iphoneos clang -arch arm64 -miphoneos-version-min=15.0 -fobjc-arc -framework Foundation -sectcreate __TEXT __info_plist previews.plist previews.m -o previews
    ldid -Stranscoder.plist previews
    cp /var/jb/usr/lib/TweakInject/HisnMedia.dylib copy.dylib && ./previews ./copy.dylib malformed.dng good.dng

Expected: `no preview` for malformed files, and also for `pkpass`, `watchface` and `order`.

`blastdoor.m` shows that a received pass is handed to iMessage's parser without Hisn, and is not with it:

    xcrun -sdk iphoneos clang -arch arm64 -miphoneos-version-min=15.0 -fobjc-arc -framework Foundation -framework CoreGraphics -sectcreate __TEXT __info_plist previews.plist blastdoor.m -o blastdoor
    ldid -Stranscoder.plist blastdoor && ./blastdoor; ./blastdoor ./copy.dylib

## Repairs (HisnFix)

    HISN_SSH="ssh -p 2222 root@127.0.0.1" sh tests/device/fixes/run.sh

Copies the repairs to a folder of its own on the iPhone, runs them in small test programs and removes everything again. It installs nothing and does not touch system programs, so run it before the first installation on a new iOS version. It shows for `arm64` and `arm64e`:

- three downloads and 16 drawn texts are the same with and without the repairs;
- every repair finds the function or class that it changes. `=1` means in place, `=-1` means that this iOS version differs;
- time and memory in an app and in a system service.

`model.m` asks Quick Look for a preview of an ordinary 3D file; from level 2 it says "not supported".

## Backups

    HISN_SSH="ssh -p 2222 root@127.0.0.1" sh tests/device/backup/run.sh

Copies Apple's backup program from the iPhone, calls its classes in a process of its own with databases that the test makes, and removes everything again. It makes no backup and reads no data of the iPhone.

## Server certificates

`tls.m` shows whether iOS replaces an unreadable server certificate (CVE-2026-114015), without and with Hisn's fix:

    xcrun -sdk iphoneos clang -arch arm64 -miphoneos-version-min=15.0 -fobjc-arc -framework Foundation -framework Security tls.m -o tls && ldid -S tls
    openssl req -x509 -newkey rsa:2048 -nodes -keyout /dev/null -out c.pem -days 2 -subj /CN=test && openssl x509 -in c.pem -outform der -out c.der
    hisnctl disable; ./tls c.der; hisnctl enable    # iOS 16.5: VULNERABLE
    ./tls c.der                                     # ok: the fix is loaded like in any other program

# On-device checks

These tests need a jailbroken device and a Mac. They only use files made for these tests; some are malformed, none is an exploit. Results: [docs/TESTING.md](../../docs/TESTING.md).

Run the commands below in this folder (`tests/device`). Besides Xcode you need `ldid` (`brew install ldid`), and for the two `run.sh` scripts also Theos, as in [CONTRIBUTING.md](../../CONTRIBUTING.md). Copy the programs you built, and `files/good.dng`, `files/malformed.dng` or `c.der` where a command names them, to one folder on the iPhone, for example with `scp`, and run the "on the iPhone" commands there.

## Web features per level

    python3 web/serve.py LEVEL

Forward the port (`ssh -R 8099:127.0.0.1:8099 root@PHONE`), choose the level, close Safari and open `http://127.0.0.1:8099`. The script shows for each protection in its `CLOSED` table whether its feature is off in pages, workers, shared workers and service workers. Run level 0 (`hisnctl disable`) first and pass the time it prints after `number loop:` as `--off-ms` to the later runs; this also checks the JavaScript compilers. `--font FILE.ttf` adds the web font check; any proportional font works.

More pages use the same script: `features.html` tests 24 common features, `speed.html` measures calculations, `webgl.html` compares drawings, and `repairs.html` compares ordinary uses of animations and history. `--save FILE.json` collects the results of several runs and compares them with level 0.

## iMessage attachments

`transcoder.m` asks iMessage's attachment service for previews of local files. Nothing is sent.

    xcrun -sdk iphoneos clang -arch arm64 -miphoneos-version-min=15.0 -fobjc-arc -framework Foundation -framework CoreGraphics transcoder.m -o transcoder
    ldid -Stranscoder.plist transcoder

Put test files in `/var/mobile/Library/SMS/hisn-test/` and run it as `mobile` with their paths. Expected: a size for JPEG, PNG, HEIC, WebP and TIFF, `refused` for malformed files, and `unanswered: 0`. Remove the folder afterwards. The service sets its own image format list and exits if that call fails, so this test shows whether attachments still get previews.

`previews.m` shows which service would create the preview, so it also covers passes, which need Apple's signature:

    # on the Mac
    xcrun -sdk iphoneos clang -arch arm64 -miphoneos-version-min=15.0 -fobjc-arc -framework Foundation -sectcreate __TEXT __info_plist previews.plist previews.m -o previews
    ldid -Stranscoder.plist previews
    # on the iPhone
    cp /var/jb/usr/lib/TweakInject/HisnMedia.dylib copy.dylib && ./previews ./copy.dylib malformed.dng good.dng

Expected: `no preview` for malformed files, and also for `pkpass`, `watchface` and `order`.

`blastdoor.m` shows that a received pass is sent to BlastDoor without Hisn, and is not sent with it:

    # on the Mac
    xcrun -sdk iphoneos clang -arch arm64 -miphoneos-version-min=15.0 -fobjc-arc -framework Foundation -framework CoreGraphics -sectcreate __TEXT __info_plist previews.plist blastdoor.m -o blastdoor
    ldid -Stranscoder.plist blastdoor
    # on the iPhone
    ./blastdoor; ./blastdoor ./copy.dylib

## Patches (HisnFix)

    HISN_SSH="ssh -p 2222 root@127.0.0.1" sh fixes/run.sh

Copies the patches to a temporary folder on the device, runs them in small test programs and removes everything again. It does not install the package and does not touch system processes, so run it before the first installation on a new iOS version. It shows for `arm64` and `arm64e`:

- whether three downloads, 6 one-call decompressions and 16 drawn texts are the same with and without the patches;
- whether every patch finds the function or class that it hooks. `=1` means active, `=-1` means that this iOS version differs;
- time and memory in an app and in a system service.

Where Hisn is installed, the run "without" the patches already has the installed ones, and `hisnctl disable` alone does not help, because the test copy reads the same kill file. Compare on a device without Hisn.

`model.m` asks Quick Look for a preview of an ordinary 3D file that it writes itself. Expected: `image of ...` at level 1, `no image (...)` from level 2 on.

    # on the Mac
    xcrun -sdk iphoneos clang -arch arm64 -miphoneos-version-min=15.0 -fobjc-arc -framework Foundation -framework CoreGraphics -framework QuickLookThumbnailing -lz fixes/model.m -o model && ldid -S model
    # on the iPhone
    ./model

## Backups

    HISN_SSH="ssh -p 2222 root@127.0.0.1" sh backup/run.sh

Copies Apple's backup service from the device, calls its classes in a separate process with databases that the test creates, and removes everything again. It makes no backup and reads no user data.

## Server certificates

`tls.m` shows whether iOS replaces an unreadable server certificate (CVE-2026-114015), without and with Hisn's patch:

    # on the Mac
    xcrun -sdk iphoneos clang -arch arm64 -miphoneos-version-min=15.0 -fobjc-arc -framework Foundation -framework Security tls.m -o tls && ldid -S tls
    openssl req -x509 -newkey rsa:2048 -nodes -keyout /dev/null -out c.pem -days 2 -subj /CN=test && openssl x509 -in c.pem -outform der -out c.der
    # on the iPhone, as root
    hisnctl disable; ./tls c.der; hisnctl enable    # iOS 16.5: VULNERABLE
    ./tls c.der                                     # ok: the patch is loaded like in any other process

`tls.m` needs `sk_new_null` and `sk_push` from libboringssl. The SDK of iOS 16.5 exports them, the SDK of 27.3 does not; where they are missing, it reports that it found no function.

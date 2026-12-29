#!/usr/bin/env python3
"""Tests of firmware.py, without a shared cache. usage: python3 tests/compat/test_firmware.py"""
import glob
import os
import plistlib
import re
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import firmware as f

fails = []


def check(name, ok):
    if not ok:
        fails.append(name)
        print("FAIL", name)


# What the source asks iOS for by name, in the ways it does so today, must be in the lists. A new way needs a pattern here.
def files(*patterns):
    return "".join(f.source(os.path.relpath(p, f.ROOT)) for d in patterns for p in sorted(glob.glob(os.path.join(f.ROOT, d))))


CODE = files("fixes/*.c", "media/*.c", "web/*.c", "shared/hisn_imageio.c", "tool/HLockScreen.m", "tool/HAirDrop.m", "tool/HPolicy.m", "tool/HSymbols.m")
# Public names that every version has
PUBLIC_SELECTORS = {"path", "fileSystemRepresentation"}
PUBLIC_STRINGS = {"NSCocoaErrorDomain", "MBErrorDomain", "MCSettingsErrorDomain", "com.apple.Sharing", "public.jpeg-2000", "webp", "tiff", "raw", "file", "data"}


def lists_everything(name, found, listed, at_least):
    check("every %s: %s" % (name, sorted(found - listed)), len(found) >= at_least and found <= listed)


functions = {n for _, _, names in f.FUNCTIONS for n in names.split()}
looked_up = set(re.findall(r'dlsym\([^,]+, "(\w+)"\)', CODE)) - {"MSFindSymbol", "MSGetImageByName"}   # ElleKit's
# Hooked by name in the source; the short ones are variables that hold what dlsym or hisnctl returned
VARIABLES = {"f", "p", "d", "i", "b", "fn", "open", "target", "commit", "set"}
hooked = set(re.findall(r"(?:hook|MSHookFunction)\(\(void \*\)(\w+)\b", CODE)) - VARIABLES
in_arrays = {n for body in re.findall(r"names\[\d*\] = \{([^}]*)\}", CODE) for n in re.findall(r'"(\w+)"', body)}
lists_everything("function", looked_up | in_arrays | hooked, functions, 25)
named = set(re.findall(r'(?:objc_getClass|objc_lookUpClass|objc_getRequiredClass|NSClassFromString)\(@?"([\w.]+)"\)', CODE)) \
    | set(re.findall(r'(?:hisn_fix_method|replace)\("([\w.]+)"', CODE)) | set(re.findall(r'name\[\] = "(\w+)"', CODE)) | set(re.findall(r'hasNames\(\w+, "(\w+)"', CODE))
lists_everything("class", named, {m[2] for m in f.METHODS}, 9)
typed = set(re.findall(r'hisn_fix_method\([^,]+, (?:true|false), "([^"]+)", "([^"]+)"\)', CODE))
lists_everything("method with its types", typed, {(m[4], m[5]) for m in f.METHODS}, 9)
# Two places keep the types apart from the name
for path, pattern, names in [("fixes/fix_model.c", r'hisn_fix_method\(class_name, false, method, "([^"]+)"\)', ("provideThumbnailForFileRequest:completionHandler:", "preparePreviewOfFileAtURL:completionHandler:")),
                             ("media/HisnMedia.c", r'strcmp\(enc, "([^"]+)"\)', ("_previewGeneratorClassForSourceURL:",))]:
    types = set(re.findall(pattern, f.source(*path.split("/"))))
    for name in names:
        lists_everything("type of %s in %s" % (name, path), types, {m[5] for m in f.METHODS if m[4] == name}, 1)
selectors = set(re.findall(r'(?:sel_registerName|replace)\((?:"[\w.]+", )?"([\w:]+)"', CODE)) | set(re.findall(r"@selector\(([\w:]+)\)", CODE)) \
    | set(re.findall(r'"(_?\w+:[\w:]*)"', f.source("tool", "HSymbols.m")))
lists_everything("selector", selectors - PUBLIC_SELECTORS, {m[4] for m in f.METHODS}, 12)
given = set(re.findall(r'CFSTR\("([\w.\-]+)"\)', CODE)) | set(re.findall(r'setenv\("JSC_(\w+)"', CODE)) | set(re.findall(r'enable\("(\w+)"', CODE)) \
    | set(re.findall(r'"(WK\w+)"', CODE)) | set(re.findall(r'@"(allow\w+)"', CODE)) | set(re.findall(r'kSwitch = @"(\w+)"', CODE))
lists_everything("string handed to Apple's code", given - PUBLIC_STRINGS, {s for _, _, s in f.STRINGS}, 16)
programs = set(re.findall(r'hisn_fix_program\(\), "([\w.]+)"', CODE)) | set(re.findall(r'@"/(?:usr/libexec|System/Library/PrivateFrameworks/\w+\.framework)/(\w+)"', f.source("tool", "HSymbols.m")))
ids = {"com.apple.MobileSMS": "MobileSMS", "com.apple.mobilemail": "MobileMail", "com.apple.imtranscoding.IMTranscoderAgent": "IMTranscoderAgent"}
filtered = {ids.get(i, i) for i in re.findall(r'"(com\.apple\.[\w.]+)"', files("media/HisnMedia.plist")) }
listed = {name for _, name in f.PROGRAMS}
lists_everything("program of the source and of Messages and Mail", {p for p in programs if not any(n.startswith(p) for n in listed)} | filtered, listed, 3)
settings = set(re.findall(r'\{@"([a-z]+\.[\w]+)",', f.source("tool", "HCore.m"))) | set(f.KEYS.values()) | {"web.*"}
used = {r for rows_ in [f.FUNCTIONS, f.METHODS, f.STRINGS] for row in rows_ for r in row[0].split(", ")} | set(f.PROTECTION.values()) | {p for p, _ in f.PROGRAMS}
lists_everything("protection is a setting", used, settings, 15)
lists_everything("program that something is looked for in", {p for row in [*f.METHODS, *f.STRINGS] if not isinstance(row[1], str) for p in row[1]}, listed, 5)
check("every patch is known", set(f.PATCH.values()) <= set(f.FIXES) and set(f.FIXES) - set(f.PATCH.values()) == {"model", "restore"} and len(f.LIBRARIES) == len(f.FIXES))
check("the 27 WebKit names", len(f.NAMES) == 27 and all(n.startswith(("__ZN6WebKit", "__ZN7WebCore")) for n in f.NAMES))
check("every span names something that is listed", all(any(k in n for n in [*f.NAMES, *functions, *(s for _, _, s in f.STRINGS)]) for k in f.ONLY))

check("type encodings", f.signature("B48@0:8@16@24d32^@40") == ["_Bool", "id", "id", "double", "id*"] and f.signature("v32@0:8@16@?24") == ["void", "id", "id"]
      and f.signature("#24@0:8@16") == ["Class", "id"] and f.signature("v28@0:8B16@20") == ["void", "_Bool", "id"])
check("a method line", f.declared("- (void)setBoolValue:(_Bool)value forSetting:(id)setting;") == ("-", "setBoolValue:forSetting:", ["void", "_Bool", "id"])
      and f.declared("+ (id)sharedManager;") == ("+", "sharedManager", ["id"]) and f.declared("@property (readonly) Class superclass;") is None
      and f.declared("+ (_Bool)is:(_Bool *)result error:(id *)error;") == ("+", "is:error:", ["_Bool", "_Bool*", "id*"])
      and f.declared("- (void)go:(id /* block */)handler;") == ("-", "go:", ["void", "id"]))
check("the class and function of a C++ name", f.nested("__ZN6WebKit17WebPreferencesKey15webGLEnabledKeyEv") == ("WebPreferencesKey", "webGLEnabledKey")
      and f.nested("__ZZN6WebKit17WebPreferencesKey15webGLEnabledKeyEvE3key") is None and f.nested("_sqlite3_exec") is None
      and all(f.nested(n) for n in f.NAMES))
check("the closest names first", f.closest("webGPUEnabledKey", ["webAudioEnabledKey", "other", "gpuEnabledKey"]).startswith("gpuEnabledKey"))
check("a patch that Apple made itself", f.patched("", "15.3.1", "16.5") and not f.patched("", "26.7.3 27.2.1", "16.5") and f.patched("16.4", "16.7.5 17.3", "16.3")
      and not f.patched("16.4", "16.7.5 17.3", "16.5") and f.patched("", "15.7.6 16.5", "16.5") and not f.patched("", "15.7.6 16.5", "16.4"))


class Fake:
    """A cache that has everything Hisn needs on `os_version`, except what a test takes away."""

    def __init__(self, os_version="16.5", without=(), types=None, parents=None):
        self.os_version, self.without, self.types, self.parents, self.swift = os_version, set(without), types or {}, parents or {}, set()
        self.moved, self.holding, self.moved_classes = {}, {}, {}   # programs, strings and classes that are somewhere else

    def info(self):
        images = {m[1] for m in f.METHODS if isinstance(m[1], str)} | {i for _, i, _ in f.FUNCTIONS} | {f.library("WebKit"), f.library("WebCore")}
        images |= {"/usr/lib/libcompression.dylib", "/x" + f.library("CoreGraphics"), "/System/Library/CoreFoundation.framework/CoreFoundation",
                   "/x/AssetViewer.framework/AssetViewer", "/x/iMessage.imservice/iMessage"}
        return self.os_version, "UUID-1", sorted(images - self.without)

    def programs(self):
        return [self.moved.get(name, f.FIXED.get(name, "/usr/libexec/" + name)) for _, name in f.PROGRAMS if name not in self.without]

    def build(self):
        return "20F66"

    def symbols(self, image, exported=False):
        names = [n for n in f.NAMES if n.startswith("__ZN7WebCore") == image.endswith("WebCore")] if image.endswith(("WebKit", "WebCore")) else \
            ["_" + n for _, i, ns in f.FUNCTIONS if i == image for n in ns.split()]
        return {n: 0x1000 + 4 * k for k, n in enumerate(names) if n not in self.without}

    def base(self, image):
        return 0x1000

    def strings(self, wanted):
        return {**{s: {i.rsplit("/", 1)[1]} for _, i, s in f.STRINGS if isinstance(i, str) and s not in self.without}, **self.holding}

    def interface(self, image, name):
        if name in self.moved_classes:
            return fake_class(self, lambda where: True, name) if image == self.moved_classes[name] else None
        return None if name in self.swift else fake_class(self, lambda where: where == image, name)

    def swift_class(self, image, name):
        return name in self.swift

    def holds(self, image, string):
        return string not in self.without


class FakePrograms:
    """The programs of the same build."""

    def __init__(self, os_version="16.5", without=(), types=None, build="20F66", parents=None):
        self.os_version, self.without, self.types, self.parents = os_version, set(without), types or {}, parents or {}
        self.root, self.of_build, self.moved = "/x", build, {}

    def version(self):
        return self.os_version

    def build(self):
        return self.of_build

    def path(self, name):
        return None if name in self.without else self.root + self.moved.get(name, f.FIXED.get(name, "/usr/libexec/" + name))

    def interface(self, program, name):
        return fake_class(self, lambda where: program in where and not isinstance(where, str), name)

    def holds(self, program, string):
        return string not in self.without

    def swift_class(self, program, name):
        return False


def fake_class(fake, here, name):
    """What `interfaces` returns for a class of the lists, made from the lists themselves."""
    lines = []
    for _, where, c, kind, selector, encoding in f.METHODS:
        if not here(where) or c != fake.parents.get(name, name) or not selector or selector in fake.without or name in fake.parents:
            continue
        result, *args = f.signature(fake.types.get(selector, encoding))
        named = "".join("%s:(%s)a " % (label, t) for label, t in zip(selector.split(":"), args)) if args else selector
        lines.append("%s (%s)%s;" % (kind, result, named.strip()))
    listed = any(here(m[1]) and m[2] in (name, fake.parents.get(name)) for m in f.METHODS)
    return None if name in fake.without or not listed else (fake.parents.get(name), lines)


def state(rows, what):
    return next(r[0] for r in rows if what in r[2])


_, _, rows = f.check(Fake(without=["webGPUEnabledKey"]))
check("a build with everything: %s" % [r for r in rows if r[0] == "missing"], not any(r[0] == "missing" for r in rows))
check("without --programs, what is inside programs is not checked", state(rows, "MBDeviceManager") == "not checked" and state(rows, "DisableAutoAccept") == "not checked")
_, _, both = f.check(Fake(without=["webGPUEnabledKey"]), FakePrograms())
check("with the programs, everything is checked: %s" % [r for r in both if r[0] in ("missing", "not checked")], not any(r[0] in ("missing", "not checked") for r in both))
gone = f.check(Fake(without=["profiled"]), FakePrograms(without=["_handleRestoreMessage:", "DisableAutoAccept", "profiled"]))[2]
check("a method, a string and a program that are gone", all(state(gone, w) == "missing" for w in ("_handleRestoreMessage:", '"DisableAutoAccept"', "MCProfileServicer")))
check("other arguments inside a program", any(r[0] == "missing" and "other arguments" in r[3] and "backupd" in r[2]
      for r in f.check(Fake(), FakePrograms(types={"isSQLiteFileHandle:result:error:": "B40@0:8@16^@24^@32"}))[2]))
both_backups = [r for r in f.check(Fake(without=["backupd"]), FakePrograms(without=["backupd"]))[2] if "MBSQLiteFileHandle" in r[2]]
check("the backup protection needs the class in both programs", sorted({(r[0], r[2].rsplit(" ", 1)[1]) for r in both_backups}) == [("found", "BackupAgent2"), ("missing", "backupd")])
try:
    f.check(Fake(), FakePrograms("17.0"))
    check("programs of another version are refused", False)
except SystemExit as e:
    check("programs of another version are refused", "same build" in str(e))
def refused(programs):
    try:
        f.check(Fake(), programs)
        return ""
    except SystemExit as e:
        return str(e)


check("programs of another build of the same version are refused", "same build" in refused(FakePrograms(build="20F75")))
wanted = {p for row in f.METHODS if not isinstance(row[1], str) for p in row[1]} | {"sharingd"}
check("a folder without Hisn's programs is refused", "--dmg fs" in refused(FakePrograms(without=wanted)))
partial = f.check(Fake(), FakePrograms(without=["profiled"]))[2]
check("a program that the cache lists but the folder lacks is not called missing", state(partial, "MCProfileServicer") == "not checked")
check("the three fixed places", f.FIXED == {"sharingd": "/usr/libexec/sharingd", "BackupAgent2": "/usr/libexec/BackupAgent2",
      "backupd": "/System/Library/PrivateFrameworks/MobileBackup.framework/backupd"})
moved_cache, moved_programs = Fake(), FakePrograms()
moved_cache.moved = moved_programs.moved = {"sharingd": "/System/Library/PrivateFrameworks/Sharing.framework/sharingd"}
note = next(r for r in f.check(moved_cache, moved_programs)[2] if r[2] == "program sharingd")
check("a program that moved from the place Hisn opens: %s" % (note,), note[0] == "missing" and "moved to /System/Library/PrivateFrameworks/Sharing" in note[3]
      and next(r[0] for r in f.check(moved_cache)[2] if r[2] == "program sharingd") == "missing")
refactored = Fake()
MB = f.library("ManagedConfiguration")
refactored.moved_classes, refactored.holding = {"MBDeviceManager": MB}, {"\ufffdMBDeviceManager": {"ManagedConfiguration"}}
lead = next(r for r in f.check(refactored, FakePrograms(without=["MBDeviceManager"]))[2] if "_handleRestoreMessage:" in r[2])
check("a class that is gone from its program is not called found because a library has one: %s" % (lead,), lead[0] == "not checked" and "ManagedConfiguration has one" in lead[3])


class Child(FakePrograms):
    """MBDeviceManager's methods are in a parent that lies in a library."""

    def interface(self, program, name):
        return ("MBParent", []) if name == "MBDeviceManager" else FakePrograms.interface(self, program, name)


above = Fake()
above.moved_classes, above.holding = {"MBParent": MB}, {"\ufffdMBParent": {"ManagedConfiguration"}}
own = above.interface
above.interface = lambda image, name: (None, ["- (void)_handleRestoreMessage:(id)a;"]) if (image, name) == (MB, "MBParent") else own(image, name)
check("a method in a parent that lies in a library is found", state(f.check(above, Child())[2], "_handleRestoreMessage:") == "found")

# the real Cache.build(), on the folders of an image
with tempfile.TemporaryDirectory() as root:
    os.makedirs(os.path.join(root, "System/Library/CoreServices"))
    with open(os.path.join(root, "System/Library/CoreServices/SystemVersion.plist"), "wb") as out:
        plistlib.dump({"ProductVersion": "16.5", "ProductBuildVersion": "20F66"}, out)
    check("the build of the image that the cache lies in", f.Cache(os.path.join(root, "System/Library/Caches/com.apple.dyld/dyld_shared_cache_arm64e")).build() == "20F66")
    check("a cache copied elsewhere has no build", f.Cache(os.path.join(root, "dyld_shared_cache_arm64e")).build() is None)
check("Mail that a folder lacks is not called missing", state(f.check(Fake(without=["MobileMail"]), FakePrograms(without=["MobileMail"]))[2], "program MobileMail") == "not checked"
      and state(f.check(Fake(without=["imagent"]), FakePrograms(without=["imagent"]))[2], "program imagent") == "missing")
inherits = f.check(Fake(), FakePrograms(without=["_sendResponseMessageWithError:"], parents={}))[2]
check("a method gone from a class that only inherits from NSObject is missing", state(inherits, "_sendResponseMessageWithError:") == "missing")


class Unread(FakePrograms):
    def interface(self, program, name):
        got = FakePrograms.interface(self, program, name)
        return ("SomeFrameworkClass", got[1]) if got and name == "MBDeviceManager" else got


check("a method that a parent elsewhere may have is not called missing",
      state(f.check(Fake(), Unread(without=["_sendResponseMessageWithError:"]))[2], "_sendResponseMessageWithError:") == "not checked")


def viewer(without=()):
    fake = Fake(without=without)
    fake.swift = {"AssetViewer.PreviewViewController"}
    return next(r for r in f.check(fake)[2] if "PreviewViewController" in r[2])


check("a Swift class that is only in the Swift list is not called found or missing", viewer()[0] == "not checked")
check("its method's name gone is missing", viewer(without=["preparePreviewOfFileAtURL:completionHandler:"])[0] == "missing")
check("the class in ipsw's Swift list", f.swift_listed("class A.B: C {\n", "A.B") and f.swift_listed("class A.B {\n", "A.B")
      and not f.swift_listed("struct A.B {\nclass A.BC: C {\nclass A.B.D {\n", "A.B"))
check("a Swift class under its stored name", f.objc_name("ASVAssetThumbnail.ThumbnailProvider") == "_TtC17ASVAssetThumbnail17ThumbnailProvider"
      and f.objc_name("MBDeviceManager") == "MBDeviceManager")
check("the methods of a class in ipsw's output", f.interfaces("@interface A : B { // (Swift)\n    id x;\n}\n- (void)go:(id)x;\n@end\n", "A") == ("B", ["- (void)go:(id)x;"])
      and f.interfaces("@interface AB : B\n@end\n", "A") is None)
check("a method in a program that Apple has fixed is still listed", state(f.check(Fake("27.3.1"))[2], "MBSQLiteFileHandle") == "not needed")
check("a name of a later iOS is not needed", state(f.check(Fake(without=[f.NAMES[10]]))[2], f.NAMES[10]) == "not needed")
check("a name that is gone", state(f.check(Fake(without=[f.NAMES[4]]))[2], f.NAMES[4]) == "missing")
gone = f.check(Fake(without=["_compression_stream_init", "isDeviceLocked", "useJIT", "IMOrderPreviewGenerator", f.library("ImageIO")]))[2]
check("a function, a method, a string, a class and a library that are gone",
      all(state(gone, w) == "missing" for w in ("compression_stream_init", "isDeviceLocked", '"useJIT"', "class IMOrderPreviewGenerator", "CGImageSourceCreateWithData")))
check("other arguments count as missing", any(r[0] == "missing" and "other arguments" in r[3] for r in f.check(Fake(types={"setBoolValue:forSetting:": "v28@0:8i16@20"}))[2]))
check("other arguments of a patch that this iOS does not need are not missing",
      state(f.check(Fake(os_version="18.6", types={"messageWithGUID:": "@24@0:8q16"}))[2], "messageWithGUID:") == "not needed")
check("Apple's own fix makes a patch unnecessary", state(f.check(Fake("18.6", without=["_boringssl_helper_copy_certificates_from_CRYPTO_BUFFERs"]))[2], "boringssl_helper") == "missing"
      and state(f.check(Fake("27.3.1", without=["_boringssl_helper_copy_certificates_from_CRYPTO_BUFFERs"]))[2], "boringssl_helper") == "not needed")

REAL = ("   • parsing private symbols for image...\n"
        "0x1e70aead8:\t(private|__TEXT.__text)\t_lz4_encode_buffer\tlibcompression.dylib\n"
        "0x1e70af7f8: (regular) _compression_stream_init\n"
        "0x197d782bc: (external|__TEXT.__text)            __ZN7WebCore14JSWebAnimation9toWrappedERN3JSC2VMENS1_7JSValueE\n"
        "0x000000000: (external|undefined) _CGPathRelease\n"
        "0x1e70af168:\t(__TEXT.__text)\t_deflate_slow\tlibcompression.dylib\n"
        "0x188da62b0: (resolver=0x188e89b10) _CGApplyGainMapHeadRoom\n"
        "0x1d7057df8: (_kFSFontAssetType re-exported from FontServices) _kCTFontAssetType\n")
printed = f.Cache("x")
printed.ipsw = lambda *args: REAL
PUBLIC = {"_compression_stream_init": 0x1e70af7f8, "__ZN7WebCore14JSWebAnimation9toWrappedERN3JSC2VMENS1_7JSValueE": 0x197d782bc,
          "_CGApplyGainMapHeadRoom": 0x188da62b0, "_kCTFontAssetType": 0x1d7057df8}
asked = []
silent = f.Cache("x")
silent.ipsw = lambda *args: asked.append(args) or ""
check("no search without a string to search for", silent.strings([]) == {} and not asked)
check("private and public names, as ipsw prints them; imports are not the library's own",
      printed.symbols("y") == {**PUBLIC, "_lz4_encode_buffer": 0x1e70aead8, "_deflate_slow": 0x1e70af168})
check("only what dlsym can reach", printed.symbols("y", True) == PUBLIC)

AUDIO = next(n for n in f.NAMES if "webAudio" in n)
renamed = Fake(without=[AUDIO])
held = renamed.symbols
NEW = "__ZN6WebKit17WebPreferencesKey24webAudioOutputEnabledKeyEv"
renamed.symbols = lambda image, exported=False: {**held(image), **({NEW: 1, "__ZZN6WebKit17WebPreferencesKey24webAudioOutputEnabledKeyEvE3key": 2,
                                                    "__ZN6WebKit5Other18webAudioEnabledKeyEv": 3} if image.endswith("WebKit") else {})}
note = next(r[3] for r in f.check(renamed)[2] if r[2] == AUDIO)
check("a renamed function: its own class only, the new name first: %s" % note, note.startswith("closest in WebPreferencesKey: " + NEW + ",") and "Other" not in note and "__ZZ" not in note)
check("a program that is not listed is not called missing", state(f.check(Fake(without=["imagent"]))[2], "program imagent") == "not checked"
      and state(rows, "program imagent") == "found")

hidden = Fake()
all_of = hidden.symbols
hidden.symbols = lambda image, exported=False: {n: v for n, v in all_of(image).items() if not (exported and n == "_compression_stream_init")}
check("a function that dlsym can no longer reach", state(f.check(hidden)[2], "compression_stream_init") == "missing")

check("the second WebKit function is needed on 15.x too", state(f.check(Fake("15.3", without=[f.NAMES[1]]))[2], f.NAMES[1]) == "missing"
      and state(f.check(Fake("16.5", without=[f.NAMES[2]]))[2], f.NAMES[2]) == "not needed" and state(f.check(Fake("15.3", without=[f.NAMES[2]]))[2], f.NAMES[2]) == "missing")
check("a renamed Lockdown Mode key", state(f.check(Fake(without=["WKLockdownModeEnabled"]))[2], "WKLockdownModeEnabled") == "missing"
      and state(f.check(Fake(without=["WKCaptivePortalModeEnabled"]))[2], "WKCaptivePortalModeEnabled") == "not needed"
      and state(f.check(Fake("16.3", without=["WKCaptivePortalModeEnabled"]))[2], "WKCaptivePortalModeEnabled") == "missing")
check("the certificate list's layout is named where the patch reads it", state(f.check(Fake("18.6"))[2], "certificate list") == "not checked"
      and not any("certificate list" in r[2] for r in rows))
check("a library that is gone names its protections", [r[1] for r in f.check(Fake(without=["/x" + f.library("CoreGraphics"), f.library("CoreGraphics")]))[2]
      if r[0] == "missing" and r[2].startswith("library ")] == ["text.glyphs"])

text = "dsc=UUID-1 n=0\n" + "".join("%x %s\n" % (4 * k, n) for k, n in enumerate(x for x in f.NAMES if not x.startswith("__ZN7WebCore"))) + "0 backup.files\nsum=0\n"
wrong, same = f.positions(Fake(), text)
check("the positions of a device", not wrong and same == 21)
check("a position that differs", f.positions(Fake(), text.replace("\n0 ", "\n8 ", 1))[0] == [f.NAMES[0]])
check("a file of another build", f.positions(Fake(), "dsc=OTHER n=0\n")[1] == 0)
print("firmware: %s" % ("%d failed" % len(fails) if fails else "passed"))
sys.exit(bool(fails))

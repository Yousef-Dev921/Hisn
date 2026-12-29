#!/usr/bin/env python3
"""Does an iOS build have what Hisn needs? Reads the shared cache of that build, which holds Apple's libraries.

usage: python3 tests/compat/firmware.py CACHE [--programs ROOT] [--symbols symbols.conf]

CACHE is the file dyld_shared_cache_arm64e (or _arm64) with its other parts beside it. From iOS 16 on they lie in the
"SystemOS" image of Apple's firmware, about 1 GB to download and 3 GB on disk for iOS 16.5:

    ipsw extract --remote --dmg sys URL_OF_THE_IPSW      (ipsw download ipsw --device MODEL --build BUILD --urls)
    hdiutil attach -readonly -nobrowse FILE.dmg          the cache is in System/Library/Caches/com.apple.dyld

Programs (imagent, profiled, the backup service, sharingd) are not in the shared cache. To check what Hisn uses inside
them, give --programs the folder where the "OS" image of the same build is attached: `--dmg fs` in place of `--dmg sys`,
about 5 GB for iOS 16.5. Without it those rows are "not checked".

With --symbols, the positions of the WebKit functions are compared with the file that `hisnctl apply` wrote on a device
with the same build (/var/jb/etc/hisn/symbols.conf).

"found" says that a name is there, with the same arguments where that can be read. It does not say that the code behaves
as on iOS 16.5, or that memory layouts and argument positions are unchanged: only a device can. Needs ipsw
(brew install blacktop/tap/ipsw). Exit code 1: something is missing.
"""
import difflib
import os
import plistlib
import re
import subprocess
import sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")


def source(*path):
    with open(os.path.join(ROOT, *path), encoding="utf8") as f:
        return f.read()


# the WebKit and WebCore functions that `hisnctl apply` looks up
NAMES = re.findall(r'"(__ZN\w+)"', source("shared", "hisn_symcache.c"))
TABLE = re.findall(r'X\((\w+),\s*"[^"]*",\s*"([^"]+)",\s*"[^"]*",\s*\d,\s*"[^"]*",\s*"([^"]*)",\s*"([^"]*)"', source("shared", "hisn_fixes.h"))
FIXES = {name.lower(): (since, fixed) for name, _, since, fixed in TABLE}
KEYS = {name: key for name, key, _, _ in TABLE}                                     # the setting of each patch
LIBRARIES = sorted((KEYS[name], path) for f in os.listdir(os.path.join(ROOT, "fixes")) if f.endswith(".c")
                   for name, path in re.findall(r'hisn_fix hisn_fix_(\w+) = \{"([^"]+)"', source("fixes", f)))
FRAMEWORK, PRIVATE = "/System/Library/Frameworks/%s.framework/%s", "/System/Library/PrivateFrameworks/%s.framework/%s"


def library(name):
    return {"WebKit": FRAMEWORK, "WebCore": PRIVATE, "CoreGraphics": FRAMEWORK, "ImageIO": FRAMEWORK, "CoreText": FRAMEWORK, "JavaScriptCore": FRAMEWORK,
            "ManagedConfiguration": PRIVATE, "IMDaemonCore": PRIVATE, "IMSharedUtilities": PRIVATE, "AssetViewer": PRIVATE}[name] % (name, name)


BORING, SQLITE, XSLT = "/usr/lib/libboringssl.dylib", "/usr/lib/libsqlite3.dylib", "/usr/lib/libxslt.1.dylib"
IMESSAGE = "/System/Library/Messages/PlugIns/iMessage.imservice/iMessage"
# (protection, library, C functions)
FUNCTIONS = [
    ("net.tls_leaf", BORING, "boringssl_helper_copy_certificates_from_CRYPTO_BUFFERs CRYPTO_BUFFER_data CRYPTO_BUFFER_len sk_num sk_value"),
    ("net.brotli", "/usr/lib/libcompression.dylib", "compression_stream_init compression_stream_process compression_stream_destroy compression_decode_buffer"),
    ("text.glyphs", library("CoreGraphics"), "CGGlyphBitmapCreateWithPathAndDilation CGPathApply CGPathCreateMutable CGPathRelease"),
    ("web.animation", library("JavaScriptCore"), "JSContextGetGroup"),
    ("backup.files", SQLITE, "sqlite3_open_v2 sqlite3_db_config sqlite3_exec"),
    ("web.xslt", XSLT, "xsltParseStylesheetDoc xsltLoadStylesheetPI xsltParseStylesheetImportedDoc"),
    ("web.sandbox", "/usr/lib/system/libsystem_sandbox.dylib", "sandbox_enable_state_flag"),
    ("web.native_lockdown", library("CoreText"), "CTFontManagerCreateFontDescriptorsFromData"),
    ("media.types", library("CoreGraphics"), "CGEnterLockdownModeForPDF"),
    ("media.types", library("ImageIO"), "CGImageSourceSetAllowableTypes CGImageSourceCopyTypeIdentifiers"),
    ("media.verify", library("ImageIO"), "CGImageSourceCreateWithData CGImageSourceCreateWithURL CGImageSourceCreateWithDataProvider CGImageSourceUpdateData "
                                         "CGImageSourceUpdateDataProvider CGAnimateImageAtURLWithBlock CGAnimateImageDataWithBlock"),
]
# (protection, library, or the programs that must each have it, class, "+" or "-", method, type encoding as the source expects it)
METHODS = [
    ("lock.usb", library("ManagedConfiguration"), "MCPasscodeManager", "+", "sharedManager", "@16@0:8"),
    ("lock.usb", library("ManagedConfiguration"), "MCPasscodeManager", "-", "isDeviceLocked", "B16@0:8"),
    ("lock.usb", ("profiled",), "MCProfileServicer", "-", "setParametersForSettingsByType:configurationUUID:toSystem:user:passcode:credentialSet:completion:", "v64@0:8@16@24B32B36@40@48@?56"),
    ("lock.screen", library("ManagedConfiguration"), "MCProfileConnection", "+", "sharedConnection", "@16@0:8"),
    ("lock.screen", library("ManagedConfiguration"), "MCProfileConnection", "-", "effectiveBoolValueForSetting:", "i24@0:8@16"),
    ("lock.screen", library("ManagedConfiguration"), "MCProfileConnection", "-", "setBoolValue:forSetting:", "v28@0:8B16@20"),
    ("msg.resend", IMESSAGE, "MessageServiceSession", "-",
     "_reAttemptMessageDeliveryForGUID:toIdentifier:fromIdentifier:fromIDSID:isReflection:shouldShowError:cacheFlushError:imdAccount:", "v68@0:8@16@24@32@40B48B52B56@60"),
    ("msg.resend", library("IMDaemonCore"), "IMDMessageStore", "+", "sharedInstance", "@16@0:8"),
    ("msg.resend", library("IMDaemonCore"), "IMDMessageStore", "-", "messageWithGUID:", "@24@0:8@16"),
    ("msg.resend", library("IMSharedUtilities"), "IMMessageItem", "-", "isFromMe", "B16@0:8"),
    ("media.verify, msg.rare_previews", library("IMSharedUtilities"), "IMPreviewGeneratorManager", "-", "_previewGeneratorClassForSourceURL:", "#24@0:8@16"),
    ("media.verify, msg.rare_previews", library("IMSharedUtilities"), "IMPreviewGenerator", None, None, None),
    ("msg.rare_previews", library("IMSharedUtilities"), "IMPassPreviewGenerator", None, None, None),
    ("msg.rare_previews", library("IMSharedUtilities"), "IMWatchfacePreviewGenerator", None, None, None),
    ("msg.rare_previews", library("IMSharedUtilities"), "IMOrderPreviewGenerator", None, None, None),
    ("backup.files", ("backupd", "BackupAgent2"), "MBSQLiteFileHandle", "+", "isSQLiteFileHandle:result:error:", "B40@0:8@16^B24^@32"),
    ("backup.files", ("backupd", "BackupAgent2"), "MBSQLiteFileHandle", "+", "copySQLiteFileAtPath:toPath:timeout:error:", "B48@0:8@16@24d32^@40"),
    ("backup.files", ("backupd", "BackupAgent2"), "MBSQLiteFileHandle", "+", "compactSQLiteDatabaseAtPath:toPath:error:", "B40@0:8@16@24^@32"),
    ("backup.restore", ("BackupAgent2",), "MBDeviceManager", "-", "_handleRestoreMessage:", "v24@0:8@16"),
    ("backup.restore", ("BackupAgent2",), "MBDeviceManager", "-", "_sendResponseMessageWithError:", "v24@0:8@16"),
    ("media.models", ("ASVAssetThumbnail",), "ASVAssetThumbnail.ThumbnailProvider", "-", "provideThumbnailForFileRequest:completionHandler:", "v32@0:8@16@?24"),
    ("media.models", library("AssetViewer"), "AssetViewer.PreviewViewController", "-", "preparePreviewOfFileAtURL:completionHandler:", "v32@0:8@16@?24"),
]
# (protection, library, or the programs that must each have it, string that Hisn hands to Apple's code)
STRINGS = [("web.jit", library("JavaScriptCore"), s) for s in "useJIT useWasm useDFGJIT useFTLJIT useOMGJIT webAssemblyBBQAirModeThreshold allowDoubleShape".split()] + [
    ("web.sandbox", library("WebKit"), "BlockIOKitInWebContentSandbox"),
    ("web.native_lockdown", library("WebKit"), "WKLockdownModeEnabled"),
    ("web.native_lockdown", library("WebKit"), "WKCaptivePortalModeEnabled"),
    ("web.native_lockdown", library("WebKit"), "WKCaptivePortalModeContainerConfigurationChanged"),
    ("web.native_lockdown", library("WebKit"), "LDMGlobalEnabled"),
    ("lock.screen", library("ManagedConfiguration"), "allowAssistantWhileLocked"),
    ("lock.screen", library("ManagedConfiguration"), "allowLockScreenTodayView"),
    ("lock.usb", library("ManagedConfiguration"), "restrictedBool"),
    ("lock.usb", library("ManagedConfiguration"), "allowUSBRestrictedMode"),
    ("airdrop.ask", ("sharingd",), "DisableAutoAccept"),
]
# (protection, program that Hisn has to run in)
PROGRAMS = [("msg.resend", "imagent"), ("lock.usb", "profiled"), ("backup.files", "backupd"), ("backup.files", "BackupAgent2"), ("backup.restore", "BackupAgent2"),
            ("net.brotli", "nsurlsessiond"), ("airdrop.ask", "sharingd"), ("media.models", "ASVAssetThumbnail"), ("media.models", "ASVAssetViewer"),
            ("media.verify", "MobileSMS"), ("media.verify", "MobileMail"), ("media.verify", "IMTranscoderAgent"), ("web.*", "com.apple.WebKit.WebContent"),
            ("web.native_lockdown", "com.apple.WebKit.WebContent.CaptivePortal")]
# The programs that the tool itself opens at a fixed place (HAirDropCanAsk, backupPatches): anywhere else it does not see them
FIXED = {path.rsplit("/", 1)[1]: path for path in re.findall(r'"(/(?:usr|System)/[\w./]+)"', source("tool", "HSymbols.m") + source("tool", "HCore.m"))
         if path.rsplit("/", 1)[1] in {name for _, name in PROGRAMS}}
# The cache's list never has these, so a folder without one says nothing about the build
UNLISTED = {"MobileMail"}
# Names that Hisn needs only on some versions, as the source says: (from this version, up to but not including this one)
ONLY = {"webGPUEnabledKey": ("17.0", None), "webGL2EnabledKey": (None, "17.0"), "mathMLEnabledKey": ("15.4", None), "webRTCEncodedTransformEnabledKey": ("15.4", None),
        "hyperlinkAuditingEnabledKey": (None, "26.0"), "updateSettingsGenerated": ("15.4", None), "loadInSameDocument": (None, "15.4"),
        "setDrawingBufferColorSpace": ("16.4", None), "17updatePreferences": (None, "15.4"), "isFontBinaryAllowed": ("16.4", "17.0"), "CTFontManagerCreateFontDescriptorsFromData": ("16.0", "17.0"),
        "CGEnterLockdownModeForPDF": ("16.0", None), "BlockIOKitInWebContentSandbox": ("16.0", "17.0"), "sandbox_enable_state_flag": ("16.0", "17.0"),
        "CGImageSourceSetAllowableTypes": (None, "17.2"), "WKLockdownModeEnabled": ("16.4", None),
        "WKCaptivePortalModeEnabled": ("16.0", "16.4"), "WKCaptivePortalModeContainerConfigurationChanged": ("16.0", None), "LDMGlobalEnabled": ("16.0", None),
        "useWasm": ("18.4", None), "allowDoubleShape": ("16.4", None), "sk_num": (None, "18.2"), "sk_value": (None, "18.2")}
# The patches: a version with Apple's own fix needs nothing
PATCH = {"net.tls_leaf": "tls", "net.brotli": "brotli", "text.glyphs": "glyph", "web.animation": "animation", "web.history": "history", "web.color": "color",
         "backup.files": "backup", "msg.resend": "resend", "lock.usb": "usb"}
# The setting of each WebKit function, by a part of its name; the others serve all the web switches
PROTECTION = {"webGL": "web.webgl", "webGPU": "web.webgl", "webAudio": "web.webaudio", "peerConnection": "web.webrtc", "mathML": "web.mathml",
              "sharedWorker": "web.native_lockdown", "hyperlinkAuditing": "web.extras", "speechRecognition": "web.extras", "broadcastChannel": "web.extras",
              "dataListElement": "web.extras", "directoryUpload": "web.extras", "offscreenCanvas": "web.extras", "systemPreview": "web.extras",
              "webRTCEncodedTransform": "web.extras", "commitStyles": "web.animation", "jsWebAnimation_effect": "web.animation", "JSWebAnimation9toWrapped": "web.animation", "setJSKeyframeEffect_target": "web.animation",
              "loadInSameDocument": "web.history", "setDrawingBufferColorSpace": "web.color", "isFontBinaryAllowed": "web.native_lockdown"}
TYPES = {"v": "void", "B": "_Bool", "c": "char", "i": "int", "q": "longlong", "Q": "unsignedlonglong", "d": "double", "f": "float", "@": "id", "#": "Class", ":": "SEL"}


def vkey(v):
    return tuple((list(map(int, v.split("."))) + [0, 0])[:3])


def patched(since, fixed, os_version):
    """Has this version Apple's fix, or not the bug? As hisn_fix_needed in shared/hisn_fixes.h."""
    have = vkey(os_version)
    if since and have < vkey(since):
        return True
    newer = not fixed
    for first in fixed.split():
        if vkey(first)[0] == have[0]:
            return have >= vkey(first)
        newer |= vkey(first)[0] > have[0]
    return not newer


def needed(protection, name, os_version):
    since, until = next((span for key, span in ONLY.items() if key in name), (None, None))
    if (since and vkey(os_version) < vkey(since)) or (until and vkey(os_version) >= vkey(until)):
        return False
    return not (protection in PATCH and patched(*FIXES[PATCH[protection]], os_version))


def signature(encoding):
    """["void", "id", "_Bool*"] of a type encoding: the result and the arguments, without self and _cmd. A block is an id."""
    parts = [(TYPES[t[-1]] if t[-1] != "?" else "id") + ("*" if t.startswith("^") else "") for t in re.findall(r"\^?@\??|\^?[vBciqQdf#:]", encoding)]
    return parts[:1] + parts[3:]


def objc_name(name):
    """The name under which the Objective-C runtime lists a class: Swift's "Module.Class" is stored mangled."""
    return "_TtC" + "".join("%d%s" % (len(part), part) for part in name.split(".")) if "." in name else name


def interfaces(text, name):
    """(superclass or None, method lines) of the class in the output of `ipsw class-dump`, or None if it is not there."""
    blocks = re.findall(r"^@interface %s\b(?: *: *([\w.]+))?(.*?)^@end" % re.escape(name), text, re.M | re.S)
    if not blocks:
        return None
    return next((parent for parent, _ in blocks if parent), None), [line for _, body in blocks for line in body.splitlines() if line.startswith(("- (", "+ ("))]


def swift_listed(text, name):
    """Whether "Module.Class" is among the classes of `ipsw ... --swift`. Some exist only there: iOS registers them while it runs."""
    return re.search(r"^class %s[:\s]" % re.escape(name), text, re.M) is not None


def system_version(root):
    with open(os.path.join(root, "System/Library/CoreServices/SystemVersion.plist"), "rb") as f:
        return plistlib.load(f)


def declared(line):
    """(kind, selector, signature) of a method line of `ipsw class-dump`, or None."""
    m = re.match(r"([-+]) \((.*?)\)([^;]*);", re.sub(r"\s*/\*.*?\*/", "", line))
    if not m:
        return None
    kind, result, rest = m.groups()
    args = re.findall(r"(\w*):\((.*?)\)\w+", rest)
    selector = "".join(label + ":" for label, _ in args) if args else rest.strip()
    return kind, selector, [t.replace(" ", "") for t in [result] + [t for _, t in args]]


def words(name):
    return {w.lower() for w in re.findall(r"[A-Z]?[a-z]{2,}|[A-Z]{2,}(?![a-z])", name)}


def closest(want, others, key=str):
    """The names that share the most words with `want`: leads to read in the binary, not answers."""
    shared = {n: len(words(want) & words(key(n))) for n in others}
    ranked = sorted((n for n in shared if shared[n]), key=lambda n: (-shared[n], -difflib.SequenceMatcher(None, want.lower(), key(n).lower()).ratio(), n))
    return ", ".join(ranked[:10]) + (" and %d more" % (len(ranked) - 10) if len(ranked) > 10 else "") if ranked else "none"


def nested(name):
    """(class or namespace, function) of a C++ function: ("WebPreferencesKey", "webGLEnabledKey"). None for anything else."""
    m = re.match(r"__ZNK?", name)
    parts, rest = [], name[m.end():] if m else ""
    while m := re.match(r"L?(\d+)", rest):
        end = m.end() + int(m[1])
        parts.append(rest[m.end():end])
        rest = rest[end:]
    return tuple(parts[-2:]) if len(parts) > 1 else None


class Cache:
    """What ipsw reads from one shared cache."""

    def __init__(self, path):
        self.path, self.known = path, {}

    def ipsw(self, *args):
        key = args
        if key not in self.known:
            p = subprocess.run(["ipsw", *args, "--no-color"], stdin=subprocess.DEVNULL, capture_output=True, text=True, errors="replace")
            if p.returncode:
                sys.exit("ipsw %s failed: %s" % (" ".join(args[:2]), p.stderr.strip()[-300:]))
            self.known[key] = p.stdout
        return self.known[key]

    def info(self):
        text = self.ipsw("dyld", "info", self.path, "--dylibs")
        return (re.search(r"^OS Version\s*=\s*([\d.]+)", text, re.M)[1], re.search(r"^> Cache UUID: (\S+)", text, re.M)[1],
                re.findall(r"^\s*\d+: \([^)]*\)\s+(/.+)$", text, re.M))

    def build(self):
        """The build of the image that the cache lies in, or None if the cache was copied elsewhere."""
        root = os.path.abspath(self.path)
        for _ in "System/Library/Caches/com.apple.dyld/the file".split("/"):
            root = os.path.dirname(root)
        try:
            return system_version(os.path.join(root, ""))["ProductBuildVersion"]
        except (OSError, KeyError):
            return None

    def programs(self):
        """Paths of the system programs that this build was made with. A program that is not listed can still exist."""
        return [line for line in self.ipsw("dyld", "image", self.path).splitlines() if line.startswith("/")]

    def symbols(self, image, exported=False):
        """{name: address} of what the library itself holds. With `exported`, only what dlsym and the linker can reach."""
        lines = re.findall(r"^(0x[0-9a-f]+):[ \t]+\(([^)]*)\)[ \t]+([^ \t\n]+)", self.ipsw("dyld", "symaddr", self.path, "--image", image), re.M)
        return {name: int(address, 16) for address, kind, name in lines if "undefined" not in kind
                and (not exported or kind.startswith(("regular", "resolver", "external")) or "re-exported" in kind)}

    def base(self, image):
        return int(re.search(r"addr=(0x[0-9a-f]+)-\S+\s+\S+\s+__TEXT\b", self.ipsw("dyld", "macho", self.path, image))[1], 16)

    def strings(self, wanted):
        """{string: names of the libraries that hold exactly this string}"""
        if not wanted:
            return {}   # without a string, `ipsw dyld str` waits for them on its input
        text = self.ipsw("dyld", "str", self.path, *wanted)
        found = {}
        for s, image in re.findall(r'^0x[0-9a-f]+: "(.*)"\timage=(.+)$', text, re.M):
            found.setdefault(s, set()).add(image.strip())
        return found

    def interface(self, image, name):
        """The class in this library, or None."""
        stored = objc_name(name)
        return interfaces(self.ipsw("class-dump", self.path, image, "--class", "^%s$" % re.escape(stored)), stored)

    def swift_class(self, image, name):
        return swift_listed(self.ipsw("dyld", "macho", self.path, image, "--swift"), name)

    def holds(self, image, string):
        return image.rsplit("/", 1)[1] in self.strings([string]).get(string, ())


class Programs:
    """What the programs of an attached "OS" image hold."""

    def __init__(self, root):
        self.root, self.paths, self.known = root, None, {}

    ipsw = Cache.ipsw

    def version(self):
        return system_version(self.root)["ProductVersion"]

    def build(self):
        return system_version(self.root).get("ProductBuildVersion")

    def path(self, name):
        """The program's file, or None. Accessibility bundles have the same names and are not the program."""
        if name in FIXED and os.path.isfile(self.root + FIXED[name]):
            return self.root + FIXED[name]
        if self.paths is None:
            self.paths, wanted = {}, {n for _, n in PROGRAMS}
            for folder, _, files in os.walk(self.root):
                for f in wanted.intersection(files):
                    parent = os.path.basename(folder)
                    if parent in (f + ".app", f + ".appex", f + ".xpc", "libexec") or parent.endswith(".framework"):
                        self.paths.setdefault(f, os.path.join(folder, f))
        return self.paths.get(name)

    def interface(self, program, name):
        stored = objc_name(name)
        return interfaces(self.ipsw("class-dump", self.path(program), "--class", "^%s$" % re.escape(stored), "-V"), stored)

    def swift_class(self, program, name):
        return swift_listed(self.ipsw("macho", "info", self.path(program), "--swift"), name)

    def holds(self, program, string):
        with open(self.path(program), "rb") as f:
            return b"\0" + string.encode() + b"\0" in f.read()


def library_of(cache, name):
    """The library of the shared cache that has this class, or None."""
    # in the cache a class name can have a stray byte before it, so the end of the string counts; class-dump then decides
    holders = {image for string, images in cache.strings([name]).items() if string.endswith(name) for image in images}
    for path in cache.info()[2] if holders else []:
        if path.rsplit("/", 1)[1] in holders and cache.interface(path, name):
            return path
    return None


def method(cache, reader, image, name, kind, selector):
    """The method in the class or in a parent, wherever the parent is. Returns (signature or None, every selector seen,
    whether the class was found, a parent that could not be read, a library that has the class if it is not in its place)."""
    seen, found = [], False
    while name and name not in ("NSObject", "_TtCs12_SwiftObject"):
        got = reader.interface(image, name)
        if not got:
            elsewhere = library_of(cache, name)
            if not found:   # whether a process loads that library cannot be told, so it is a lead and not an answer
                return None, seen, False, None, elsewhere
            if not elsewhere:
                return None, seen, True, name, None
            reader, image = cache, elsewhere
            got = reader.interface(image, name)
        found = True
        name, lines = got
        for d in filter(None, map(declared, lines)):
            seen.append(d[1])
            if d[:2] == (kind, selector):
                return d[2], seen, True, None, None
    return None, seen, found, None, None


def check(cache, programs=None):
    """(os version, cache UUID, [(state, protection, what, note)]); state is "found", "missing", "not needed" or "not checked"."""
    os_version, uuid, libraries = cache.info()
    if programs:
        for what, theirs, ours in (("iOS", programs.version(), os_version), ("build", programs.build(), cache.build())):
            if theirs and ours and theirs != ours:
                sys.exit("the programs are of %s %s, the shared cache of %s %s: they must be of the same build" % (what, theirs, what, ours))
        if not any(programs.path(p) for row in METHODS + [(*s, None, None, None) for s in STRINGS] if not isinstance(row[1], str) for p in row[1]):
            sys.exit("--programs holds none of the programs that Hisn changes: attach the OS image (--dmg fs), not the one with the cache")
    paths = cache.programs()
    listed = {line.rsplit("/", 1)[-1] for line in paths}
    rows, symbols = [], {}

    def add(protection, what, name, found, note=""):
        if found:
            rows.append(("found", protection, what, ""))
        else:
            rows.append(("missing", protection, what, note) if needed(protection, name, os_version) else ("not needed", protection, what, "on iOS " + os_version))

    def in_program(protection, what, name, program, look):
        """A row about something inside a program: look() once it is known that the program is there."""
        if not needed(protection, name, os_version):
            rows.append(("not needed", protection, what, "on iOS " + os_version))
        elif not programs:
            rows.append(("not checked", protection, what, "in a program: give --programs"))
        elif not programs.path(program):
            rows.append(("not checked", protection, what, "the cache lists the program, --programs does not hold it") if program in listed
                        else ("missing", protection, what, "the program is not there"))
        else:
            look()

    def table(image, exported=False):
        if (image, exported) not in symbols:
            symbols[image, exported] = cache.symbols(image, exported) if image in libraries else {}
        return symbols[image, exported]

    def look_method(reader, image, present, protection, what, name, kind, selector, encoding):
        if selector and "." in name and present and reader.interface(image, name) is None and reader.swift_class(image, name):
            if reader.holds(image, selector):
                rows.append(("not checked", protection, what, "a Swift class that iOS registers while it runs: the class and a method of this name are there"))
            else:
                add(protection, what, selector, False, "the class is there, a method of this name is not")
            return
        if not selector:
            add(protection, what, name, present and reader.interface(image, name) is not None)
            return
        have, seen, there, unread, moved = method(cache, reader, image, name, kind, selector) if present else (None, [], False, None, None)
        if have is not None and have != signature(encoding) and needed(protection, selector, os_version):
            rows.append(("missing", protection, what, "other arguments: (%s), expected (%s)" % (", ".join(have), ", ".join(signature(encoding)))))
        elif have is not None and have != signature(encoding):
            rows.append(("not needed", protection, what, "on iOS " + os_version))
        elif moved and needed(protection, selector, os_version):
            rows.append(("not checked", protection, what, "the class is not in its place; %s has one of this name" % moved.rsplit("/", 1)[1]))
        elif have is None and unread and needed(protection, selector, os_version):
            rows.append(("not checked", protection, what, "not in the class; its parent %s could not be read and may have it" % unread))
        else:
            add(protection, what, selector, have is not None, "closest: " + closest(selector, seen) if there else "the class is not there")

    for name in NAMES:
        image = library("WebCore" if name.startswith("__ZN7WebCore") else "WebKit")
        protection = next((p for key, p in PROTECTION.items() if key in name), "web.*")
        note = ""
        if name not in table(image):
            owner, function = nested(name)
            same = [n for n in table(image) if (nested(n) or ("",))[0] == owner]
            note = "closest in %s: %s" % (owner, closest(function, same, lambda n: nested(n)[1]))
        add(protection, name, name, name in table(image), note)
    for protection, image, functions in FUNCTIONS:
        for f in functions.split():
            add(protection, "%s in %s" % (f, image.rsplit("/", 1)[1]), f, "_" + f in table(image, True))   # looked up with dlsym or linked
    for protection, where, name, kind, selector, encoding in METHODS:
        what = "%s[%s %s]" % (kind, name, selector) if selector else "class " + name
        if isinstance(where, str):
            look_method(cache, where, where in libraries, protection, what, name, kind, selector, encoding)
            continue
        for program in where:
            label = "%s in %s" % (what, program)
            in_program(protection, label, selector or name, program,
                       lambda: look_method(programs, program, True, protection, label, name, kind, selector, encoding))
    held = cache.strings([s for _, where, s in STRINGS if isinstance(where, str)])
    for protection, where, s in STRINGS:
        if isinstance(where, str):
            name = where.rsplit("/", 1)[1]
            add(protection, '"%s" in %s' % (s, name), s, name in held.get(s, ()))
            continue
        for program in where:
            label = '"%s" in %s' % (s, program)
            in_program(protection, label, s, program, lambda: add(protection, label, s, programs.holds(program, s)))
    for protection, name in PROGRAMS:
        fixed = FIXED.get(name)
        if fixed and (fixed in paths or (programs and programs.path(name) == programs.root + fixed)):
            rows.append(("found", protection, "program " + name, ""))
        elif fixed and (name in listed or (programs and programs.path(name))):
            now = next((line for line in paths if line.endswith("/" + name)), None) or programs.path(name)[len(programs.root):]
            add(protection, "program " + name, name, False, "moved to %s; Hisn opens %s" % (now, fixed))
        elif not fixed and (name in listed or (programs and programs.path(name))):
            rows.append(("found", protection, "program " + name, ""))
        elif programs and name not in UNLISTED:
            add(protection, "program " + name, name, False, "neither in the cache's list nor under --programs")
        else:
            rows.append(("not checked", protection, "program " + name, "not in the cache's list of programs"))
    for protection, path in LIBRARIES:
        add(protection, "library " + path, "", any(l.endswith(path) for l in libraries))
    # From 18.2 on there is no function that reads the list, and no name says how it is laid out
    if vkey(os_version) >= vkey("18.2") and needed("net.tls_leaf", "", os_version):
        rows.append(("not checked", "net.tls_leaf", "layout of BoringSSL's certificate list", "the patch reads it itself"))
    return os_version, uuid, rows


def positions(cache, text):
    """The lines of a device's symbols.conf that do not match this cache, and how many match."""
    os_version, uuid, _ = cache.info()
    if not text.startswith("dsc=%s " % uuid):
        return ["the file is of another build (%s), this cache is %s" % (text.split(" ", 1)[0], uuid)], 0
    wrong, same = [], 0
    for offset, name in re.findall(r"^([0-9a-f]+) (__ZN\w+)$", text, re.M):
        image = library("WebCore" if name.startswith("__ZN7WebCore") else "WebKit")
        address = cache.symbols(image).get(name)
        if address is None or address - cache.base(image) != int(offset, 16):
            wrong.append(name)
        else:
            same += 1
    return wrong, same


def main(args):
    options = dict(zip(args[1::2], args[2::2]))
    if (not args or len(args) % 2 == 0 or len(options) != len(args) // 2 or set(options) - {"--programs", "--symbols"} or not os.path.isfile(args[0])
            or ("--programs" in options and not os.path.isfile(os.path.join(options["--programs"], "System/Library/CoreServices/SystemVersion.plist")))):
        print(__doc__)
        return 2
    cache = Cache(args[0])
    os_version, uuid, rows = check(cache, Programs(options["--programs"]) if "--programs" in options else None)
    print("iOS %s, shared cache %s\n" % (os_version, uuid))
    for state, protection, what, note in sorted(rows, key=lambda r: (["missing", "not checked", "not needed", "found"].index(r[0]), r[1], r[2])):
        print("%-12s %-22s %s%s" % (state, protection, what, "  (%s)" % note if note else ""))
    count = {s: sum(r[0] == s for r in rows) for s in ("found", "missing", "not needed", "not checked")}
    print("\n" + ", ".join("%s: %d" % c for c in count.items()))
    print("Not checked anywhere: how the code behaves, memory layouts and argument positions. Only a device can.")
    wrong = []
    if "--symbols" in options:
        with open(options["--symbols"], encoding="utf8") as f:
            wrong, same = positions(cache, f.read())
        print("positions as on the device: %d%s" % (same, ", different: " + ", ".join(wrong) if wrong else ""))
    return 1 if wrong or count["missing"] else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))

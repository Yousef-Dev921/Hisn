#!/usr/bin/env python3
"""Which iOS versions have the functions and classes that Hisn needs?

usage: python3 tests/compat/symbols.py [CACHE_FOLDER]
Reads Apple's function lists (.tbd files) from the published SDK collection at github.com/xybp888/iOS-SDKs and prints one
line per protection and version. A name that exists does not prove that it behaves as on iOS 16.5; a name that is missing
means that the protection stays out there, and "?" that the collection has no list of that library. Add a line to NEEDS for a new fix.
Names inside programs and Swift classes that Apple does not offer to others are not in these lists: the methods of iMessage
and profiled that msg.resend and lock.usb change, the classes of the backup service, the two classes of media.models, and
WebCore's own functions. `hisnctl verify` checks them on a device, and `hisnctl report` puts the answer into a report.
"""
import concurrent.futures
import os
import re
import ssl
import sys
import tempfile
import urllib.error
import urllib.request

BASE = "https://raw.githubusercontent.com/xybp888/iOS-SDKs/master/iPhoneOS%s.sdk/%s"
VERSIONS = "15.2 15.5 15.6 16.1 16.2 16.4 16.5 17.0 17.1 17.2 17.3.1 17.4 17.5 18.0 18.1 18.2.1 18.3 18.4 18.5 18.6 26.0".split()
P, F = "System/Library/PrivateFrameworks/%s.framework/%s.tbd", "System/Library/Frameworks/%s.framework/%s.tbd"
NEEDS = {  # protection: [(library, names)]; "a|b" means either
    "net.tls_leaf": [("usr/lib/libboringssl.tbd", "boringssl_helper_copy_certificates_from_CRYPTO_BUFFERs CRYPTO_BUFFER_data CRYPTO_BUFFER_len")],
    "net.brotli": [("usr/lib/libcompression.tbd", "compression_stream_init compression_stream_process compression_stream_destroy compression_decode_buffer")],
    "text.glyphs": [(F % (("CoreGraphics",) * 2), "CGGlyphBitmapCreateWithPathAndDilation CGPathApply CGPathCreateMutable")],
    "msg.resend": [(P % (("IMDaemonCore",) * 2), "IMDMessageStore"), (P % (("IMSharedUtilities",) * 2), "IMMessageItem")],
    "lock.usb": [(P % (("ManagedConfiguration",) * 2), "MCPasscodeManager")],
    "web.animation": [(F % (("JavaScriptCore",) * 2), "JSContextGetGroup")],
    "backup.files": [("usr/lib/libsqlite3.tbd", "sqlite3_open_v2 sqlite3_db_config sqlite3_exec")],
    "lock.screen": [(P % (("ManagedConfiguration",) * 2), "MCProfileConnection MCFeatureAssistantWhileLockedAllowed MCFeatureLockScreenTodayViewAllowed")],
    "media.types": [(F % (("ImageIO",) * 2), "CGImageSourceSetAllowableTypes")],
}

# macOS keeps its certificates here; Python from python.org does not find them by itself
TLS = ssl.create_default_context(cafile="/etc/ssl/cert.pem" if os.path.exists("/etc/ssl/cert.pem") else None)


def fetch(cache, version, path):
    at = os.path.join(cache, version, os.path.basename(path))
    if not os.path.exists(at):
        data = b""   # stays empty if the library is not in this SDK
        for place in (path, "System/Cryptexes/OS/" + path):   # from iOS 16.4 on, WebKit's libraries are in the second one
            try:
                with urllib.request.urlopen(BASE % (version, place), timeout=30, context=TLS) as r:
                    data = r.read(20 << 20)
                break
            except urllib.error.HTTPError as e:
                if e.code != 404:
                    raise
        os.makedirs(os.path.dirname(at), exist_ok=True)
        with open(at + ".part%d" % os.getpid(), "wb") as f:
            f.write(data)
        os.replace(f.name, at)
    with open(at, encoding="utf8", errors="replace") as f:
        return set(re.findall(r"[A-Za-z0-9_$.]+", f.read()))


def has(names, want):
    return any(w in names or "_" + w in names for w in want.split("|"))


def main():
    cache = sys.argv[1] if len(sys.argv) > 1 else tempfile.mkdtemp()
    jobs = {(v, path) for v in VERSIONS for need in NEEDS.values() for path, _ in need}
    with concurrent.futures.ThreadPoolExecutor(8) as pool:
        lists = dict(zip(jobs, pool.map(lambda j: fetch(cache, *j), jobs)))
    print("%-14s %s" % ("", " ".join("%-6s" % v for v in VERSIONS)))
    missing = set()
    for name, need in NEEDS.items():
        row = []
        for v in VERSIONS:
            gone = [w for path, names in need for w in names.split() if lists[v, path] and not has(lists[v, path], w)]
            row.append("no" if gone else "yes" if all(lists[v, path] for path, _ in need) else "?")
            missing |= {(name, w, v) for w in gone}
        print("%-14s %s" % (name, " ".join("%-6s" % c for c in row)))
    for name, w in sorted({m[:2] for m in missing}):
        print("missing for %s: %s in %s" % (name, w, " ".join(v for v in VERSIONS if (name, w, v) in missing)))


if __name__ == "__main__":
    main()

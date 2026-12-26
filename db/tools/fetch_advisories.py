#!/usr/bin/env python3
"""Download Apple iOS security advisories into a folder. Resumable and polite.

usage: python3 -I fetch_advisories.py <folder> [--refresh] [--index URL]

<folder>/list.json maps advisory id -> title and is updated from Apple's index
page (https://support.apple.com/en-us/100100) on every run. Apple removes old
advisories from that page, so the ones in ../hisn-db.json are added. Pages already
present are skipped, so the command can be repeated until nothing is missing.
Pages for iOS whose title names no iOS version cannot be used; they are listed
as "read manually".
--refresh downloads every page again: Apple adds entries to old advisories.
"""
import concurrent.futures as cf
import html
import json
import os
import re
import ssl
import sys
import threading
import time
import urllib.error
import urllib.request

KEV = "https://www.cisa.gov/sites/default/files/feeds/known_exploited_vulnerabilities.json"
INDEX = "https://support.apple.com/en-us/100100"
UA = "Mozilla/5.0 (compatible; advisory-fetch/1.0)"
# Older iOS 15 releases that Apple moved to an archive page. iOS 15.0 itself is left out: every supported device has it.
EXTRA = {"HT212976": "iOS 15.2 and iPadOS 15.2", "HT212867": "iOS 15.1 and iPadOS 15.1",
         "HT212846": "iOS 15.0.2 and iPadOS 15.0.2"}
WORKERS = 3
SPACING = 1.5
MAX_TRIES = 7
MAX_BYTES = 8 * 1024 * 1024
ID_RE = re.compile(r"(?:HT)?\d{6}\Z")
_gate = threading.Lock()
_not_before = 0.0  # shared by all workers: a 429 slows everyone down


def _tls():
    """Verified TLS. python.org builds on macOS ship no CA list, so add the system one."""
    ctx = ssl.create_default_context()
    if not ctx.cert_store_stats()["x509_ca"] and os.path.exists("/etc/ssl/cert.pem"):
        ctx.load_verify_locations("/etc/ssl/cert.pem")
    return ctx


TLS = _tls()


def _pause(seconds):
    global _not_before
    with _gate:
        _not_before = max(_not_before, time.time() + seconds)


def _wait():
    """Give each request its own slot, at least SPACING seconds apart."""
    global _not_before
    while True:
        with _gate:
            left = _not_before - time.time()
            if left <= 0:
                _not_before = time.time() + SPACING
                return
        time.sleep(min(left, 5))


def get(url):
    delay = 5
    for _ in range(MAX_TRIES):
        _wait()
        try:
            req = urllib.request.Request(url, headers={"User-Agent": UA, "Accept-Language": "en"})
            with urllib.request.urlopen(req, timeout=30, context=TLS) as r:
                return r.read(MAX_BYTES)
        except urllib.error.HTTPError as e:
            if e.code == 404:
                return None
            if e.code in (403, 429, 500, 502, 503, 504):
                ra = e.headers.get("Retry-After", "")
                _pause(min(int(ra), 120) if ra.isdigit() else delay)
            else:
                raise
        except OSError as e:
            if isinstance(getattr(e, "reason", e), ssl.SSLError):
                sys.exit("TLS error, stopping: %s" % e)
            print("retry:", e, file=sys.stderr, flush=True)
            time.sleep(delay)
        delay = min(delay * 2, 90)
    return None


def build_list(index_url):
    t = get(index_url)
    if not t:
        sys.exit("cannot read the index page")
    out, unread = {}, {}
    for ident, title in re.findall(r'<a[^>]+href="[^"]*?/((?:HT)?\d{6})"[^>]*>(.*?)</a>', t.decode("utf8", "replace"), re.S):
        title = re.sub(r"\s+", " ", html.unescape(re.sub(r"<[^>]+>", "", title))).strip()
        m = re.match(r"(?:iOS|iPadOS) (\d+)", title)
        if m and int(m.group(1)) >= 15:
            out[ident] = title
        elif not m and re.search(r"\b(?:iOS|iPadOS)\b", title):
            unread[ident] = title
    for ident, title in unread.items():
        print("read manually, no iOS version in the title: https://support.apple.com/en-us/%s %s" % (ident, title), flush=True)
    return {**EXTRA, **out}


def known():
    """Advisories that the present database was built from."""
    try:
        with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "hisn-db.json"), encoding="utf8") as f:
            return {s["id"]: s["title"] for s in json.load(f)["sources"] if ID_RE.match(s["id"])}
    except (OSError, ValueError, KeyError):
        return {}


def looks_valid(b):
    return b is not None and len(b) > 5000 and (b"CVE-" in b or b"no published CVE" in b)


def one(folder, ident, refresh):
    if not ID_RE.match(ident):
        return ident, "bad id"
    dst = os.path.join(folder, "a_%s.html" % ident)
    if not refresh and os.path.exists(dst) and os.path.getsize(dst) > 5000:
        return ident, "have"
    body = get("https://support.apple.com/en-us/" + ident)
    if not looks_valid(body):
        return ident, "failed"
    tmp = dst + ".part"
    with open(tmp, "wb") as f:
        f.write(body)
    os.replace(tmp, dst)
    time.sleep(1)
    return ident, "ok"


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    folder = sys.argv[1]
    index = sys.argv[sys.argv.index("--index") + 1] if "--index" in sys.argv else INDEX
    os.makedirs(folder, exist_ok=True)
    lp = os.path.join(folder, "list.json")
    old = json.load(open(lp)) if os.path.exists(lp) else {}
    new = build_list(index)
    if len(new) < 50:
        sys.exit("the index page lists only %d advisories; its layout may have changed" % len(new))
    with open(lp, "w") as f:
        json.dump({**known(), **old, **new}, f, indent=1)
    kev = get(KEV)
    if kev and "vulnerabilities" in json.loads(kev):
        with open(os.path.join(folder, "kev.json"), "wb") as f:
            f.write(kev)
    ids = list(json.load(open(lp)))
    bad = 0
    with cf.ThreadPoolExecutor(WORKERS) as ex:
        for ident, state in ex.map(lambda i: one(folder, i, "--refresh" in sys.argv), ids):
            if state not in ("ok", "have"):
                bad += 1
            if state != "have":
                print(ident, state, flush=True)
    print("missing after this run:", bad)
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())

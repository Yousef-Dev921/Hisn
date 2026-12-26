#!/usr/bin/env python3
"""Check on a phone which web features each Hisn level really closes.

usage: python3 serve.py LEVEL [--port 8099] [--font FILE.ttf] [--off-ms N] [--save results.json]
LEVEL is 0 (Hisn off) or 1 to 4. Serves this folder on 127.0.0.1, waits for one report from the page and compares it
with CLOSED. features.html reports 24 common features, speed.html how long calculations take, webgl.html what 15 drawings
look like (not from level 2 on), and repairs.html what animations and the history of a page answer. The last two must give
the same as at level 0. Exit code 0: as expected. Forward the port to the phone, for example: ssh -R 8099:127.0.0.1:8099 ...
The malformed picture is not sent at level 0: an unprotected phone should not open it.
"""
import http.server
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
TYPES = {"html": "text/html", "js": "text/javascript", "webp": "image/webp", "pdf": "application/pdf", "xml": "application/xml", "xsl": "application/xml", "ttf": "font/ttf"}
WORKERS = ("worker", "sharedWorker", "serviceWorker")
# protection: (first level, page features that must be gone, worker features that must be gone)
CLOSED = {
    "WEB_PDF_OFF": (1, ["pdfPicture"], []),
    "IMG_VERIFY_WEBP": (1, ["malformedWebP"], []),
    "WEB_WASM_OFF": (3, ["WebAssembly"], ["WebAssembly"]),
    "WEB_XSLT_OFF": (1, ["xsltScript", "xsltFile", "xsltId", "xsltXmlId"], []),
    "WEB_WEBGL_OFF": (2, ["WebGL", "WebGL2"], ["WebGL"]),
    "WEB_WEBAUDIO_OFF": (2, ["AudioContext", "webkitAudioContext", "OfflineAudioContext"], []),
    "WEB_EXTRAS_OFF": (2, ["BroadcastChannel", "OffscreenCanvas", "webkitSpeechRecognition", "HTMLDataListElement", "folderUpload", "suggestionList", "arLink", "linkPing"], ["BroadcastChannel", "OffscreenCanvas"]),
    "WEB_WEBRTC_OFF": (4, ["RTCPeerConnection", "webkitRTCPeerConnection"], []),
    "WEB_LDM_NATIVE": (4, ["indexedDB", "VideoDecoder", "VideoEncoder", "mediaDevices", "serviceWorker", "SharedWorker", "webFont"], ["indexedDB"]),
}


def judge(r, level, off_ms):
    """{protection: "closed" | "open" | what is wrong}"""
    out, page = {}, r["page"]
    workers = [r[w] for w in WORKERS if isinstance(r.get(w), dict)]
    broken = [w for w in WORKERS if isinstance(r.get(w), str)]
    for name, (first, gone, wgone) in CLOSED.items():
        if name == "IMG_VERIFY_WEBP" and not level:
            continue
        left = [f for f in gone if page.get(f)] + ["%s in workers" % f for f in wgone if any(w.get(f) for w in workers)]
        if level >= first:
            out[name] = "WRONG, still there: " + ", ".join(left) if left else "closed"
        else:
            out[name] = "open" if left else "WRONG, gone too early"
    if off_ms:
        ratio = page["numbersMs"] / off_ms
        good = ratio >= 2 if level else ratio < 2
        out["WEB_JIT_OPT_OFF"] = "%s, the number loop takes %.1f times as long as without Hisn" % (("closed" if level else "open") if good else "WRONG", ratio)
    if not page["goodWebP"]:
        out["good WebP"] = "WRONG, refused"
    if broken:
        out["workers"] = "WRONG, no answer: " + ", ".join(broken)
    return out


class Handler(http.server.BaseHTTPRequestHandler):
    def log_message(self, *a):
        pass

    def reply(self, body, kind="text/plain"):
        self.send_response(200)
        for k, v in (("Content-Type", kind), ("Cache-Control", "no-store"), ("Content-Length", str(len(body)))):
            self.send_header(k, v)
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        name = os.path.basename(self.path.split("?")[0]) or "index.html"
        path = self.server.font if name == "font.ttf" else None if name == "malformed.webp" and not self.server.level else os.path.join(HERE, name)
        ext = name.rsplit(".", 1)[-1]
        if not path or ext not in TYPES or not os.path.isfile(path):
            self.send_error(404)
            return
        self.reply(open(path, "rb").read(), TYPES[ext])

    def do_POST(self):
        body = self.rfile.read(int(self.headers.get("Content-Length", 0)))
        if self.path.startswith("/ping"):
            self.server.pings.add(self.path[6:])
            self.reply(b"")
            return
        self.server.result = json.loads(body)
        self.reply(b"done, see the Mac")


def main():
    opt = {k: sys.argv[sys.argv.index(k) + 1] for k in ("--port", "--font", "--off-ms", "--save") if k in sys.argv}
    if len(sys.argv) < 2 or sys.argv[1] not in ("0", "1", "2", "3", "4"):
        sys.exit(__doc__)
    level = int(sys.argv[1])
    s = http.server.ThreadingHTTPServer(("127.0.0.1", int(opt.get("--port", 8099))), Handler)
    s.level, s.font, s.pings, s.result, s.timeout = level, opt.get("--font"), set(), None, 1
    waited = 0
    while s.result is None and waited < 60:
        s.handle_request()
        waited += 1 if s.result is None else 0
    if s.result is None:
        sys.exit("no report within a minute")
    old = json.load(open(opt["--save"])) if os.path.exists(opt.get("--save", "")) else {}
    save = lambda: json.dump(old, open(opt["--save"], "w"), indent=1, sort_keys=True) if "--save" in opt else None
    for kind in ("features", "speed", "webgl", "repairs"):  # the page of the same name
        if kind in s.result:
            r = s.result[kind]
            old.setdefault(kind, {})[str(level)] = r
            off = old[kind].get("0", {})
            for k, v in r.items():
                print("level %d  %-16s %s%s" % (level, k, v, "  (x%.1f)" % (v / off[k]) if kind == "speed" and level and v and off.get(k) else ""))
            if kind == "features":
                tested = [v for v in r.values() if v == "ok" or str(v).startswith("FAIL")]  # videoTypes is only information
                print("%d of %d work" % (tested.count("ok"), len(tested)))
            save()
            if kind in ("webgl", "repairs"):
                bad = [k for k, v in r.items() if not k.startswith("~") and (v.startswith("FAIL") or v != off.get(k))]
                sys.exit("WRONG or not compared with level 0: " + ", ".join(bad) if bad else print("%d answers are the same as at level 0" % sum(not k.startswith("~") for k in r)))
            return
    s.result["page"]["linkPing"] = s.result["id"] in s.pings
    verdict = judge(s.result, level, float(opt.get("--off-ms", 0)))
    del s.result["id"]
    old[str(level)] = {"verdict": verdict, "report": s.result}
    save()
    for k, v in sorted(verdict.items()):
        print("level %d  %-18s %s" % (level, k, v))
    print("number loop: %d ms" % s.result["page"]["numbersMs"])
    sys.exit(any(v.startswith("WRONG") for v in verdict.values()))


if __name__ == "__main__":
    main()

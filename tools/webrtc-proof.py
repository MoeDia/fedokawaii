# tools/webrtc-proof.py — the local end of tools/webrtc-proof.sh: serves the page, takes the recording and the page's
# log; `--check DIR` decodes the recordings (ffmpeg) and looks for 440 Hz and 880 Hz with an FFT.
import http.server
import os
import subprocess
import sys

import numpy as np

OUT = ""


def band(x, sr, f):
    n = len(x)
    sp = np.abs(np.fft.rfft(x * np.hanning(n))) / n
    k = np.fft.rfftfreq(n, 1 / sr)
    m = (k > f - 15) & (k < f + 15)
    return float(sp[m].max())


def check(out):
    ok = True
    for mode in ("on", "off"):
        lp = f"{out}/page-{mode}.json"
        log = open(lp).read() if os.path.exists(lp) else "(no log)"
        print(f"[{mode}] page: " + log.replace("\n", " | "))
        rec = f"{out}/rec-{mode}.webm"
        if not os.path.exists(rec) or not os.path.getsize(rec):
            print(f"[{mode}] no recording")
            ok = False
            continue
        cmd = ["ffmpeg", "-loglevel", "error", "-i", rec, "-ac", "1", "-ar", "48000", "-f", "f32le", "-"]
        raw = subprocess.run(cmd, capture_output=True, check=False).stdout
        x = np.frombuffer(raw, np.float32)[48000:]  # skip the first second
        if len(x) < 48000:
            print(f"[{mode}] recording too short ({len(x)} samples)")
            ok = False
            continue
        v, t = band(x, 48000, 440), band(x, 48000, 880)
        rms = float(np.sqrt((x**2).mean()))
        print(f"[{mode}] voice 440 Hz {v:.4f}  tone 880 Hz {t:.4f}  rms {rms:.4f}")
        if mode == "on":
            ok = ok and v > 0.01 and t > 0.01
        else:
            ok = ok and v < 0.002 and t < 0.002
    print("webrtc-proof:", "both heard, silent without them" if ok else "FAILED")
    return 0 if ok else 1


class H(http.server.BaseHTTPRequestHandler):
    def log_message(self, *a):
        pass

    def do_GET(self):
        d = open(f"{OUT}/www/index.html", "rb").read()
        self.send_response(200)
        self.send_header("Content-Type", "text/html")
        self.end_headers()
        self.wfile.write(d)

    def do_POST(self):
        path, _, mode = self.path.partition("?mode=")
        body = self.rfile.read(int(self.headers.get("Content-Length", 0)))
        name = f"{OUT}/rec-{mode}.webm" if path == "/rec" else f"{OUT}/page-{mode}.json"
        open(name, "wb").write(body)
        self.send_response(200)
        self.end_headers()


if __name__ == "__main__":
    if sys.argv[1] == "--check":
        sys.exit(check(sys.argv[2]))
    OUT = sys.argv[1]
    s = http.server.ThreadingHTTPServer(("127.0.0.1", 0), H)
    open(f"{OUT}/port", "w").write(str(s.server_port))
    s.serve_forever()

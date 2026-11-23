#!/usr/bin/python3 -I
# tools/ffpolicies.py — the installed Firefox's own word on its enterprise policies (S196.3i: "Firefox's policy
# loaded"): a headless Firefox on a throw-away profile, asked over Marionette (its remote protocol, chrome
# context) for Services.policies.status (1 = active) and the names of the active policies; nothing of a real
# profile is read or written. Prints "status N" and one active policy a line. Exit 0 active, 1 not, 2 no answer.
#   python3 tools/ffpolicies.py [FIREFOX]
import json
import os
import shutil
import socket
import subprocess
import sys
import tempfile
import time

def main():
    ff = sys.argv[1] if len(sys.argv) > 1 else "firefox"
    prof = tempfile.mkdtemp(prefix="ffpolicies.", dir="/dev/shm" if os.path.isdir("/dev/shm") else None)
    with socket.socket() as s:
        s.bind(("127.0.0.1", 0))
        port = s.getsockname()[1]
    with open(os.path.join(prof, "user.js"), "w") as f:
        f.write(f'user_pref("marionette.port", {port});\n')
    env = dict(os.environ, HOME=prof, MOZ_HEADLESS="1", MOZ_REMOTE_ALLOW_SYSTEM_ACCESS="1")   # (its chrome context: Firefox 160 asks for it)
    p = subprocess.Popen([ff, "--headless", "--marionette", "--no-remote", "--profile", prof, "about:blank"],
                         env=env, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    try:
        conn = None
        for _ in range(120):
            try:
                conn = socket.create_connection(("127.0.0.1", port), timeout=5)
                break
            except OSError:
                time.sleep(0.25)
        if conn is None:
            print("no answer from Firefox's Marionette")
            return 2
        f = conn.makefile("rb")
        def read():
            n = b""
            while not n.endswith(b":"):
                n += f.read(1)
            return json.loads(f.read(int(n[:-1])))
        mid = [0]
        def call(name, params):
            mid[0] += 1
            body = json.dumps([0, mid[0], name, params]).encode()
            conn.sendall(str(len(body)).encode() + b":" + body)
            r = read()
            if r[2]:
                raise RuntimeError(r[2])
            return r[3]
        read()                                              # the server's hello
        call("WebDriver:NewSession", {"capabilities": {}})
        call("Marionette:SetContext", {"value": "chrome"})
        v = call("WebDriver:ExecuteScript", {"script": "return [Services.policies.status, Object.keys(Services.policies.getActivePolicies() || {})];", "args": []})["value"]
        status, names = v
        print(f"status {status}")
        for n in sorted(names):
            print(n)
        try:
            call("Marionette:Quit", {"flags": ["eForceQuit"]})
        except Exception:
            pass
        return 0 if status == 1 and names else 1
    finally:
        try:
            p.wait(timeout=10)
        except subprocess.TimeoutExpired:
            p.kill()
            p.wait()
        shutil.rmtree(prof, ignore_errors=True)

sys.exit(main())

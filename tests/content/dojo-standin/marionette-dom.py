#!/usr/bin/env python3
"""marionette-dom.py URL PROFILE_DIR — the DOM of URL once its scripts have run, from headless Firefox.

Firefox has no --dump-dom; its own remote control (Marionette, the protocol geckodriver speaks:
firefox-source-docs.mozilla.org/testing/marionette/Protocol.html, read 2026-11-23) is a length-prefixed JSON
stream on a TCP port. Loads URL, then reads the DOM once the page has loaded, no request it made is open (browse's
first script counts them in window.__open) and the DOM has not changed for half a second (15 s at most). That
script is not in the DOM it gives."""
import json
import os
import socket
import subprocess
import sys
import time

url, profile = sys.argv[1:3]
s0 = socket.socket()
s0.bind(("127.0.0.1", 0))
port = s0.getsockname()[1]
s0.close()
os.makedirs(profile, exist_ok=True)
with open(os.path.join(profile, "user.js"), "w") as f:
    f.write(f'user_pref("marionette.port", {port});\n'
            'user_pref("browser.shell.checkDefaultBrowser", false);\n'
            'user_pref("datareporting.policy.dataSubmissionEnabled", false);\n')
ff = subprocess.Popen(["firefox", "--headless", "--no-remote", "--marionette", "--profile", profile],
                      stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
try:
    sock = None
    for _ in range(150):
        try:
            sock = socket.create_connection(("127.0.0.1", port), 1)
            break
        except OSError:
            time.sleep(0.1)
    if sock is None:
        sys.exit("marionette: Firefox did not answer")
    sock.settimeout(15)
    buf = b""

    def recv():
        global buf
        while b":" not in buf:
            buf += sock.recv(65536)
        n, rest = buf.split(b":", 1)
        n = int(n)
        while len(rest) < n:
            rest += sock.recv(65536)
        buf = rest[n:]
        return json.loads(rest[:n])

    mid = 0

    def call(cmd, params=None):
        global mid
        mid += 1
        m = json.dumps([0, mid, cmd, params or {}]).encode()
        sock.sendall(str(len(m)).encode() + b":" + m)
        while True:
            r = recv()
            if isinstance(r, list) and r[0] == 1 and r[1] == mid:
                if r[2]:
                    sys.exit(f"marionette: {cmd}: {r[2]}")
                return r[3]

    recv()  # the hello
    call("WebDriver:NewSession", {"capabilities": {}})
    call("WebDriver:Navigate", {"url": url})
    read = ("const d = document.documentElement.cloneNode(true); d.querySelector('#dojo-wait')?.remove(); "
            "return [document.readyState == 'complete' && !window.__open, '<!DOCTYPE html>' + d.outerHTML]")
    dom, same, t0 = None, 0, time.time()
    while time.time() - t0 < 15 and same < 2:
        done, cur = call("WebDriver:ExecuteScript", {"script": read, "args": []})["value"]
        same = same + 1 if done and cur == dom else 0
        dom = cur
        time.sleep(0.25)
    sys.stdout.write(dom)
finally:
    ff.terminate()
    try:
        ff.wait(10)
    except subprocess.TimeoutExpired:
        ff.kill()

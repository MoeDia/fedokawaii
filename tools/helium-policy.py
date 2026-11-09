#!/usr/bin/env python3
# tools/helium-policy.py — chrome://policy as Helium shows it (r28 s67g): a throw-away headless Helium
# driven over --remote-debugging-pipe (stdlib only), the page text read through its shadow roots.
# Run where the policy file is installed (the VM): python3 -I tools/helium-policy.py > policy.txt
# Each set policy reads "NAME VALUE Platform Machine Mandatory STATUS" (OK, Deprecated, Error …).
# Exit 0 · 1 the browser closed its pipe
import json
import os
import subprocess
import sys
import tempfile
import time

home = tempfile.mkdtemp()
r1, w1 = os.pipe()                               # the browser reads its fd 3 from this
r2, w2 = os.pipe()                               # and writes its fd 4 into this
r1, w1, r2, w2 = (os.dup2(f, 20 + i, inheritable=True) or 20 + i for i, f in enumerate((r1, w1, r2, w2)))
for f in (3, 4, 5, 6):                           # the pipes' first numbers: free for the dup2s below
    try:
        os.close(f)
    except OSError:
        pass


def child_fds():
    os.dup2(r1, 3)
    os.dup2(w2, 4)
    for f in (20, 21, 22, 23):
        os.close(f)


browser = subprocess.Popen(["helium", "--headless=new", "--no-first-run", "--user-data-dir=" + home,
                            "--remote-debugging-pipe", "about:blank"],
                           preexec_fn=child_fds, close_fds=False, stderr=subprocess.DEVNULL)
os.close(r1)
os.close(w2)
out = os.fdopen(w1, "wb")
count = 0
buf = b""


def call(method, params=None, session=None):
    global count, buf
    count += 1
    msg = {"id": count, "method": method, "params": params or {}}
    if session:
        msg["sessionId"] = session
    out.write(json.dumps(msg).encode() + b"\0")
    out.flush()
    while True:
        while b"\0" not in buf:
            chunk = os.read(r2, 65536)
            if not chunk:
                sys.exit("helium-policy: the browser closed its pipe")
            buf += chunk
        line, buf = buf.split(b"\0", 1)
        answer = json.loads(line)
        if answer.get("id") == count:
            return answer


target = call("Target.createTarget", {"url": "chrome://policy"})["result"]["targetId"]
session = call("Target.attachToTarget", {"targetId": target, "flatten": True})["result"]["sessionId"]
time.sleep(6)                                    # the table fills after the page's load
TEXT = r"""(() => { let t = '';
  const go = x => { if (x.nodeType === 3) t += x.textContent + ' ';
    if (x.shadowRoot) go(x.shadowRoot); for (const c of x.childNodes || []) go(c); };
  go(document.body); return t.replace(/\s+/g, ' ').trim(); })()"""
answer = call("Runtime.evaluate", {"expression": TEXT, "returnByValue": True}, session)
print(answer.get("result", {}).get("result", {}).get("value", answer))
browser.kill()

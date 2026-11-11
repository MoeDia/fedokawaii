#!/usr/bin/env python3
"""drives_state_fuzz.py — kawa-drives' readers of what it keeps (S60.3): STATE
($XDG_RUNTIME_DIR/kawa-drives), one file a device "DISK<tab>LABEL<tab>open|closed<tab>SECONDS"
and the eject./asked. marks, read when a drive is closed, pulled out or plugged in again. STATE:
missing, a file in its place, or a folder holding the stick's file (sdb1) in every shape (noise,
not UTF-8, NUL, CR, no newline, empty fields, a state of other words, a time that is 08, 30
digits, negative, a float, a[$(touch x)]), other devices' files, folders, links to /dev/zero
and to a fifo, eject marks new and old.
Run inside test_drives.sh's sandbox (the stubs, $CALLS). Checks: exit 0, nothing on stderr, no
command run from a file. Closed: sdb1 (when it was a file) becomes "DISK LABEL closed NOW".
Pulled out: sdb1 gone; the critical notice exactly when no eject mark of its disk is under a
minute old and it was open, or closed at most 3 s ago by a time of 1-12 digits.
A failure prints the seed.

    python3 -B -I drives_state_fuzz.py KAWA_DRIVES DIR [--rounds N] [--seed S]"""
import argparse
import os
import random
import re
import shutil
import subprocess
import sys
import time

ap = argparse.ArgumentParser()
ap.add_argument("drives")
ap.add_argument("dir")
ap.add_argument("--rounds", type=int, default=100)
ap.add_argument("--seed", type=int, default=None)
a = ap.parse_args()
STATE = os.path.join(os.environ["XDG_RUNTIME_DIR"], "kawa-drives")
CALLS = os.environ["CALLS"]
PULLED = 3


def clear(p):
    if os.path.isdir(p) and not os.path.islink(p):
        shutil.rmtree(p)
    elif os.path.lexists(p):
        os.remove(p)


def field_t(r, now):
    return r.choice([str(now), str(now - 1), str(now - 3), str(now - 4), str(now - 60), str(now + 5),
                     "0" + str(now), "08", "9" * r.randint(13, 30), "-%d" % now, "%d.5" % now, "",
                     "a[$(touch x)]", "x[$(touch x)]", "now", "1e9", "%d\r" % now, " %d" % now])


def stick(r, now):
    """the stick's file, as bytes"""
    k = r.choice(["line", "line", "line", "line", "bytes", "empty", "latin", "many"])
    if k == "bytes":
        return bytes(r.randrange(256) for _ in range(r.randint(1, 120)))
    if k == "empty":
        return b""
    disk = r.choice(["/dev/sdb", "/dev/sdb", "/dev/sdc", "", "sdb", "/dev/sdb x", "$(touch x)"])
    label = r.choice(["KINGSTON", "", "my stick", "名前", "a\x00b", "x" * 300])
    state = r.choice(["open", "open", "closed", "closed", "", "opened", "OPEN", "open\r"])
    fields = [disk, label, state, field_t(r, now)]
    if r.random() < .15:
        fields = fields[:r.randint(0, 3)]
    sep = "\t\t" if r.random() < .1 else "\t"
    end = r.choice(["\n", "\n", "", "\r\n", "\n\tsecond\tline\n", "\tmore\n"])
    data = sep.join(fields) + end
    if k == "latin":
        return data.encode("latin-1", "replace") + b"\xff\xfe\n"
    if k == "many":
        return (data * r.randint(2, 50)).encode()
    return data.encode()


def build(r, now):
    clear(STATE)
    shape = r.choice(["missing", "file", "folder", "folder", "folder", "folder"])
    if shape == "missing":
        return shape, None
    if shape == "file":
        open(STATE, "w").write("not a folder\n")
        return shape, None
    os.mkdir(STATE, 0o700)
    data = None
    s = r.choice(["file", "file", "file", "file", "none", "folder", "zero", "fifo"])
    p = os.path.join(STATE, "sdb1")
    if s == "file":
        data = stick(r, now)
        open(p, "wb").write(data)
    elif s == "folder":
        os.mkdir(p)
    elif s == "zero":
        os.symlink("/dev/zero", p)
    elif s == "fifo":
        if not os.path.exists(os.path.join(a.dir, "fifo")):
            os.mkfifo(os.path.join(a.dir, "fifo"))
        os.symlink(os.path.join(a.dir, "fifo"), p)
    for _ in range(r.randint(0, 4)):
        name = r.choice(["sdc1", "sdb2", "mapper", "loop0", "eject.sdc", "asked.sdb", "x\ny"])
        q = os.path.join(STATE, name)
        if os.path.lexists(q):
            continue
        k = r.choice(["line", "line", "folder", "zero", "noise"])
        if k == "folder":
            os.mkdir(q)
        elif k == "zero":
            os.symlink("/dev/zero", q)
        elif k == "noise":
            open(q, "wb").write(bytes(r.randrange(256) for _ in range(r.randint(0, 60))))
        else:
            open(q, "w").write("%s\tOTHER\topen\t%s\n" % (r.choice(["/dev/sdb", "/dev/sdc", ""]), field_t(r, now)))
    if r.random() < .3:
        q = os.path.join(STATE, "eject.sdb")
        open(q, "w").close()
        if r.random() < .5:
            os.utime(q, (now - 300, now - 300))
    return shape + "/" + s, data


def fields(data):
    """bash's IFS=$'\\t' read -r disk label state t of the file's first line"""
    line = data.split(b"\n")[0].replace(b"\x00", b"").decode("utf-8", "surrogateescape").strip("\t")
    parts = re.split(r"\t+", line, maxsplit=3) if line else []
    return (parts + [""] * 4)[:4]


seed = a.seed if a.seed is not None else random.randrange(1 << 30)
r = random.Random(seed)
os.makedirs(a.dir, exist_ok=True)
bad = 0
for i in range(a.rounds):
    now = int(time.time())
    shape, data = build(r, now)
    ev = r.choice(["device_unmounted", "device_removed", "device_removed", "device_added"])
    open(CALLS, "w").close()
    try:
        p = subprocess.run([a.drives, "event", ev, "/dev/sdb1", "True", "KINGSTON", ""], capture_output=True,
                           cwd=a.dir, timeout=20, stdin=subprocess.DEVNULL)
        rc, err = p.returncode, p.stderr
    except subprocess.TimeoutExpired:
        rc, err = "hung", b""
    errs = []
    if rc or err:
        errs.append("rc %s err %r" % (rc, err[:300]))
    sdb1 = os.path.join(STATE, "sdb1")
    if data is not None and ev == "device_unmounted" and not errs:
        try:
            got = open(sdb1, "rb").read()
        except OSError as e:
            got = repr(e).encode()
        m = re.fullmatch(rb"(.*)\tclosed\t([0-9]+)\n", got, re.S)
        if not m or abs(int(m.group(2)) - now) > 5:
            errs.append("closed: %r" % got[:200])
    if data is not None and ev == "device_removed" and not errs:
        d, lab, state, t = fields(data)
        if os.path.lexists(sdb1):
            errs.append("pulled out: still kept")
        try:                                      # (an eject mark of its disk made in the last minute)
            eject = d != "" and os.lstat(os.path.join(STATE, "eject." + d.rsplit("/", 1)[-1])).st_mtime > now - 60
        except (OSError, ValueError):
            eject = False
        pulled = not eject and (state == "open" or (re.fullmatch(r"[0-9]{1,12}", t) is not None and now - int(t) <= PULLED))
        said = "critical" in open(CALLS, errors="replace").read()
        # (a second's tick between this clock and the script's: a time 3-4 s ago is either)
        edge = re.fullmatch(r"[0-9]{1,12}", t) is not None and now - int(t) in (PULLED, PULLED + 1) and state != "open"
        if said != pulled and not edge:
            errs.append("pulled out: notice %s, expected %s (state %r t %r disk %r)" % (said, pulled, state, t, d))
    if errs:
        bad += 1
        if bad <= 6:
            print("seed %d round %d: %s %s %r\n  %s" % (seed, i, ev, shape, (data or b"")[:200], "\n  ".join(errs)))
if os.path.exists(os.path.join(a.dir, "x")):
    print("seed %d: a kept file ran a command" % seed)
    bad += 1
clear(STATE)
print("drives_state_fuzz: seed %d, %d rounds, %d failed" % (seed, a.rounds, bad))
sys.exit(1 if bad else 0)

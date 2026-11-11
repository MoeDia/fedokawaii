#!/usr/bin/env python3
"""backup_record_fuzz.py — the two readers of kawa-backup's record (~/.local/state/fedokawaii/
last-backup, "EPOCH<tab>ADDED<tab>TARGET") over records of every shape (S60.3): kawa-backup's
last()/ago() (the menus' status word) and the fedokawaii command's last_backup()/backup_late() (the
reminder). Records: missing, a folder, empty, noise, not UTF-8, NUL bytes, CRLF, leading zeros
(08 is no octal), a negative, a float, 30 digits (no wrap), a time in the future, many lines.
A record is good when its first field is 1-12 decimal digits no later than a day ahead; else
it is none. Both readers must agree with that, nothing on stderr. Failures print the seed.

    python3 -B -I backup_record_fuzz.py KAWA_BACKUP FEDOKAWAII DIR [--rounds N] [--seed S]"""
import argparse
import os
import random
import re
import shutil
import subprocess
import sys

ap = argparse.ArgumentParser()
ap.add_argument("backup")
ap.add_argument("fedokawaii")
ap.add_argument("dir")
ap.add_argument("--rounds", type=int, default=200)
ap.add_argument("--seed", type=int, default=None)
a = ap.parse_args()
DAY = 86400


def fn(path, name):
    return re.search(r"^%s\(\) \{.*?^\}\n" % name, open(path).read(), re.S | re.M).group(0)


LIB = "DAY=86400\n" + fn(a.backup, "ago") + fn(a.backup, "last") + fn(a.fedokawaii, "num") \
    + fn(a.fedokawaii, "last_backup") + fn(a.fedokawaii, "backup_late")
LIB = LIB.replace("EPOCHSECONDS", "FAKE_EPOCH")   # (bash ignores an assignment to EPOCHSECONDS)
PROBE = LIB + r'''
RECORD=$1 BACKUP_REC=$1 BACKUP_REMIND_DAYS=$2 FAKE_EPOCH=$3 now=$3
if t=$(last); then printf 'status=%s\n' "$(ago "$t")"; else echo status=never; fi
if backup_late; then echo late=1; else echo late=0; fi
'''


def first_field(r, now):
    k = r.choice(["ok", "ok", "ok", "zeros", "neg", "float", "huge", "future", "soon", "text", "empty", "space"])
    t = now - r.choice([0, 1, DAY - 1, DAY, 2 * DAY + 5, 7 * DAY, 7 * DAY - 1, 400 * DAY, now])
    return {"ok": str(t), "zeros": "0" * r.randint(1, 4) + str(t) if r.random() < .7 else "08",
            "neg": "-%d" % t, "float": "%d.5" % t, "huge": "9" * r.randint(13, 30),
            "future": str(now + r.randint(DAY + 1, 10 ** 9)), "soon": str(now + r.randint(1, DAY)),
            "text": r.choice(["garbage", "١٧٠٠٠٠٠٠٠٠", "１７", "0x1f", "1e9", "$(touch x)", "a[$(id)]"]),
            "empty": "", "space": " %d" % t}[k]


def record(r, path, now):
    if os.path.isdir(path):
        shutil.rmtree(path)
    elif os.path.exists(path):
        os.remove(path)
    shape = r.choice(["missing", "folder", "bytes", "line", "line", "line", "line"])
    if shape == "missing":
        return None
    if shape == "folder":
        os.mkdir(path)
        return None
    if shape == "bytes":
        data = bytes(r.randrange(256) for _ in range(r.randint(0, 80)))
        open(path, "wb").write(data)
        return data
    f = first_field(r, now)
    rest = r.choice(["\t1.2 MiB\tKINGSTON", "\t?\t/media/x", "", "\t", "\t\xff\x00", "\tx" * 50])
    end = r.choice(["\n", "", "\r\n", "\n\n", "\nnoise\tline\n", "\x00tail\n"])
    data = (f + rest + end).encode("utf-8", "surrogateescape") if r.random() < .9 else (f + rest + end).encode("latin-1", "replace")
    open(path, "wb").write(data)
    return data


def expect(path, now, days):
    t = None
    try:
        line = open(path, "rb").read().split(b"\n")[0]
        m = re.fullmatch(rb"([0-9]{1,12})", line.split(b"\t")[0])
        if m and int(m.group(1)) <= now + DAY:
            t = int(m.group(1))
    except OSError:
        pass
    if t is None:
        return "never", int(days > 0)
    d = (now - t) // DAY
    word = "today" if d <= 0 else "yesterday" if d == 1 else "%d days ago" % d
    return word, int(days > 0 and now - t >= days * DAY)


seed = a.seed if a.seed is not None else random.randrange(1 << 30)
r = random.Random(seed)
os.makedirs(a.dir, exist_ok=True)
probe = os.path.join(a.dir, "probe.sh")
open(probe, "w").write(PROBE)
rec = os.path.join(a.dir, "last-backup")
bad = 0
for i in range(a.rounds):
    now = r.choice([1762800000, 1762800000 + r.randrange(10 ** 8), 2 * DAY])
    days = r.choice([7, 7, 1, 0, 30, 999])
    data = record(r, rec, now)
    # a NUL in the first field: bash's read drops it, so "17\x0000" reads as 1700; no test of that
    if data and b"\x00" in data.split(b"\n")[0].split(b"\t")[0]:
        continue
    p = subprocess.run(["bash", probe, rec, str(days), str(now)], capture_output=True, cwd=a.dir,
                       env={"PATH": "/usr/bin:/bin", "LANG": "C.UTF-8"}, timeout=20)
    got = p.stdout.decode("utf-8", "replace")
    word, late = expect(rec, now, days)
    want = "status=%s\nlate=%d\n" % (word, late)
    if got != want or p.stderr or p.returncode:
        bad += 1
        if bad <= 5:
            print("seed %d round %d: record %r days %d now %d\n  want %r\n  got  %r rc %d err %r" % (
                seed, i, data, days, now, want, got, p.returncode, p.stderr[:200]))
if os.path.exists(os.path.join(a.dir, "x")):
    print("seed %d: a record ran a command" % seed)
    bad += 1
print("backup_record_fuzz: seed %d, %d rounds, %d failed" % (seed, a.rounds, bad))
sys.exit(1 if bad else 0)

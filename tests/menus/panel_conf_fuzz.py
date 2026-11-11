#!/usr/bin/env python3
"""panel_conf_fuzz.py — kawa-panel's colours() (the theme's panel.conf) on files of every size and
shape (S60.3): missing, empty, a folder, unreadable, noise, not UTF-8, 4 MB, and lines that almost
parse (odd lengths, other digits, signs, spaces, no name, '=' twice, CR, NUL). It must never raise,
and take only NAME=rrggbb / NAME=rrggbbaa lines: three or four inks in 0…1. Failures print the seed.

    python3 -B -I panel_conf_fuzz.py KAWA_PANEL GI_STUB_DIR DIR [--rounds N] [--seed S]"""
import argparse
import importlib.machinery
import importlib.util
import os
import random
import re
import shutil
import sys
import traceback

ap = argparse.ArgumentParser()
ap.add_argument("panel")
ap.add_argument("gi")
ap.add_argument("dir")
ap.add_argument("--rounds", type=int, default=300)
ap.add_argument("--seed", type=int, default=None)
a = ap.parse_args()
sys.dont_write_bytecode = True
sys.path.insert(0, a.gi)
loader = importlib.machinery.SourceFileLoader("kawa_panel", a.panel)
spec = importlib.util.spec_from_loader("kawa_panel", loader)
kp = importlib.util.module_from_spec(spec)
loader.exec_module(kp)
NAMES = ("ground", "surface", "text", "accent", "hair", "shadow1", "select_lo", "")
GOOD = re.compile(r"[A-Za-z_][A-Za-z0-9_]*=([0-9a-fA-F]{6}|[0-9a-fA-F]{8})")


def value(r):
    return r.choice(["181715", "e7cfa180", "EB5324", "", "f", "18171", "1817150", "181715aa0", "zzzzzz", "-1-1-1",
                     "１８１７１５", "١٨١٧١٥", "0x1817", " 181715", "18 17 15", "²²²²²²", "181715\x00",
                     "".join(r.choice("0123456789abcdef") for _ in range(r.randrange(20)))])


def line(r):
    k = r.choice(NAMES)
    s = r.choice([f"{k}={value(r)}", f"{k}={value(r)}", f"{k}={value(r)}={value(r)}", f"# {k}={value(r)}",
                  f"  {k} = {value(r)}", value(r), "=", f"{k}"])
    return s + r.choice(["\n", "\n", "\r\n", "", "\x00\n"])


def fill(r, path):
    shape = r.choice(["missing", "empty", "folder", "unreadable", "noise", "latin1", "huge", "lines", "lines", "lines"])
    if shape == "missing":
        return shape
    if shape == "folder":
        os.makedirs(path)
        return shape
    with open(path, "wb") as f:
        if shape == "noise":
            f.write(r.randbytes(r.randrange(1, 70000)))
        elif shape == "latin1":
            f.write("ground=181715\ntext=caf\xe9\n".encode("latin1") * r.randrange(1, 50))
        elif shape == "huge":
            one = line(r).encode()
            f.write(one * (4_000_000 // max(1, len(one))))
        elif shape == "lines":
            f.write("".join(line(r) for _ in range(r.randrange(1, 200))).encode())
    if shape == "unreadable":
        os.chmod(path, 0)
    return shape


seed = a.seed if a.seed is not None else random.randrange(10 ** 9)
print(f"seed {seed}")
fails = 0
for n in range(a.rounds):
    r = random.Random(seed * 1000 + n)
    shutil.rmtree(a.dir, ignore_errors=True)
    os.makedirs(a.dir)
    path = os.path.join(a.dir, "panel.conf")
    shape = fill(r, path)
    try:
        got = kp.colours(path)
        ok = GOOD.fullmatch
        try:
            with open(path, encoding="utf-8", errors="replace") as f:
                want = {s.strip().split("=", 1)[0] for s in f if ok(s.strip())}
        except OSError:
            want = set()
        bad = [(k, v) for k, v in got.items() if k not in want or len(v) not in (3, 4) or not all(0 <= x <= 1 for x in v)]
        assert not bad and set(got) == want, f"took {bad[:3]}, missed {sorted(want - set(got))[:3]}"
    except Exception:
        fails += 1
        print(f"FAIL round {n} (--seed {seed} --rounds {n + 1}): file {shape}\n{traceback.format_exc()[-900:]}")
    if os.path.exists(path):
        os.chmod(path, 0o700)
print(f"{a.rounds} rounds, {fails} failed")
sys.exit(1 if fails else 0)

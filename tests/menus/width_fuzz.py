#!/usr/bin/env python3
"""width_fuzz.py — width.sh's readers (~/.config/fedokawaii/width.sh, sourced by kawa-drives,
kawa-share, kawa-file, kawa-hush, kawa-clip, kawa-dwlstatus, kawa-nowplaying, kawa-weather)
over texts and widths of every shape (S60.3): cut_cols TEXT N, air TEXT [r], cols TEXT.
Texts: ASCII, kanji and kana, icons (plane 15), combining marks, Arabic, newlines, tabs and
other control signs, runs of spaces, dashes and middle dots, very long words, the empty text.
Widths: 0-60, negative, leading zeros (08 is no octal), not a number, an arithmetic trap.
cut_cols must end (under a second), print one line with no control sign, a prefix of the text
(control signs as spaces) in at most max(N, 0) columns, never ending on a space or a lone dash,
and the whole text when it fits. air must answer "lN rM" from the tables (a letter past ASCII
0). cols of printable ASCII is its length. Nothing on stderr. Failures print the seed.

    python3 -B -I width_fuzz.py WIDTH_SH DIR [--rounds N] [--seed S]"""
import argparse
import os
import random
import re
import signal
import subprocess
import sys

ap = argparse.ArgumentParser()
ap.add_argument("width")
ap.add_argument("dir")
ap.add_argument("--rounds", type=int, default=300)
ap.add_argument("--seed", type=int, default=None)
a = ap.parse_args()
seed = a.seed if a.seed is not None else random.randrange(1 << 30)
r = random.Random(seed)
src = open(a.width, encoding="utf-8").read()
T = {k: re.search(r"^__%s=(\d+)$" % k, src, re.M).group(1) for k in ("AIR16_L", "AIR16_R", "AIR16B_L", "AIR16B_R")}
os.makedirs(a.dir, exist_ok=True)
TRAP = os.path.join(a.dir, "trapped")

# one bash, every case: "cut\0TEXT\0N\0", "air\0TEXT\0r|b\0", "cols\0TEXT\0-\0"; answers NUL-ended
PROBE = r'''. "$1"
while IFS= read -r -d '' k && IFS= read -r -d '' t && IFS= read -r -d '' n; do
  case $k in
    cut) o=$(cut_cols "$t" "$n"); printf '%s\0%s\0' "$o" "$(cols "$o")" ;;
    air) __air=''; if [[ $n == r ]]; then air "$t" r; else air "$t"; fi; printf '%s\0-\0' "$__air" ;;
    cols) printf '%s\0-\0' "$(cols "$t")" ;;
  esac
done
'''
WORDS = ["Weekly", "sync", "—", "–", "-", "·", "|", "/", "日本語", "かな", "テキスト", "\U000fe003",
         "é", "مرحبا", "a" * 70, "x", "", " ", "  ", "\t", "\n", "\r\n", "\x1b[31m", "\x7f",
         "file.tar.gz", "$(touch %s)" % TRAP, "*", "~", "１７"]


def text():
    if r.random() < .1:
        return "".join(chr(r.choice([r.randint(1, 0x7f), r.randint(0xa0, 0x2fff), r.randint(0x3000, 0x9fff),
                                     r.randint(0xfe000, 0xfe0ff)])) for _ in range(r.randint(0, 40)))
    return r.choice(["", " ", "\t"]) + r.choice([" ", "  ", "\n", " "]).join(
        r.choice(WORDS) for _ in range(r.randint(0, 9))) + r.choice(["", " ", " —", "\n"])


def width():
    return r.choice([str(r.randint(0, 60))] * 6 + ["-%d" % r.randint(1, 40), "0" + str(r.randint(0, 9)),
                     "", "abc", "1e3", "a[$(touch %s)]" % TRAP, "99999999999999999999", " 5"])


def flat(t):
    return "".join(" " if (ord(c) < 32 or ord(c) == 127) else c for c in t)


def num(n):
    return int(n) if re.fullmatch(r"[0-9]{1,6}", n) else 0


cases = []
for _ in range(a.rounds):
    k = r.choice(["cut", "cut", "cut", "air", "cols"])
    t = text()
    if k == "cols":
        t = "".join(c for c in t if 32 <= ord(c) < 127)
    cases.append((k, t, width() if k == "cut" else (r.choice(["r", "b"]) if k == "air" else "-")))
blob = b"".join(b"%s\0%s\0%s\0" % (k.encode(), t.encode(), n.encode()) for k, t, n in cases)
env = dict(os.environ, LC_ALL="C")   # (callers' locale: anything; width.sh sets its own)
p = subprocess.Popen(["bash", "-c", PROBE, "_", a.width], stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                     stderr=subprocess.PIPE, env=env, start_new_session=True)
try:
    p.stdout, p.stderr = p.communicate(blob, timeout=max(10, a.rounds // 10))
except subprocess.TimeoutExpired:
    os.killpg(p.pid, signal.SIGKILL)   # (the looping $( ) too, not just the bash)
    p.wait()
    sys.exit("seed %d: width.sh hung (a case never ended)" % seed)
bad = []
if p.stderr:
    bad.append("stderr: %r" % p.stderr[-300:])
if os.path.exists(TRAP):
    bad.append("an arithmetic trap ran a command")
out = p.stdout.split(b"\0")
for i, (k, t, n) in enumerate(cases):
    if 2 * i + 1 >= len(out):
        bad.append("%s %r %r: no answer" % (k, t, n))
        break
    o, c = out[2 * i].decode("utf-8", "replace"), out[2 * i + 1].decode()
    why = []
    if k == "cut":
        f, m = flat(t), num(n)
        if any(ord(ch) < 32 or ord(ch) == 127 for ch in o):
            why.append("a control sign kept")
        if not f.startswith(o):
            why.append("not a prefix of the text")
        if not c.isdigit() or int(c) > m:
            why.append("%s columns, more than %d" % (c, m))
        if o != f and (o.endswith(" ") or o.rsplit(" ", 1)[-1] in ("—", "–", "-", "·", "|", "/") and " " in o):
            why.append("ends on a space or a lone dash")
        if len(f) <= m and all(ord(ch) < 0x1100 for ch in f) and o != f:
            why.append("fits, but was cut")
    elif k == "air":
        L, R = (T["AIR16_L"], T["AIR16_R"]) if n == "r" else (T["AIR16B_L"], T["AIR16B_R"])
        def lo(ch, tab):
            return tab[ord(ch) - 33] if 32 < ord(ch) < 127 else "0"

        want = "l%s r%s" % (lo(t[0], L), lo(t[-1], R)) if t else "l0 r0"
        if o != want:
            why.append("%r, not %r" % (o, want))
    elif o != str(len(t)):
        why.append("%s columns, not %d" % (o, len(t)))
    if why:
        bad.append("%s %r %r → %r: %s" % (k, t, n, o, "; ".join(why)))
if bad:
    print("seed %d: %d of %d wrong" % (seed, len(bad), len(cases)))
    print("\n".join(bad[:8]))
    sys.exit(1)
print("seed %d: %d cases right" % (seed, len(cases)))

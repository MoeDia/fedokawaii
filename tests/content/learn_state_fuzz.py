#!/usr/bin/env python3
"""learn_state_fuzz.py — kawa-learn on state files of every size and shape (S60.3): each round fills its
kept files (days, reviews, learn.at, learn.screen, learn.place, learn.guide, learn/behind.tsv) with
something drawn at random — missing, empty, a folder, unreadable, huge, noise, not UTF-8, lines that
almost parse (impossible dates, far years, other digits, tabs too many or too few, CR, NUL, ids that
are not lessons) — then opens the room at a random part and size, and asks --place and --text.
Any traceback, hang or exit other than 0 is a failure, printed with the seed that replays it.

    python3 -B -I learn_state_fuzz.py REPO LESSONS [--rounds N] [--seed S]

Its environment is the test's sandbox (HOME, XDG_STATE_HOME; kawa-learn on PATH)."""
import argparse
import os
import random
import shutil
import subprocess
import sys

ap = argparse.ArgumentParser()
ap.add_argument("repo")
ap.add_argument("lessons")
ap.add_argument("--rounds", type=int, default=40)
ap.add_argument("--seed", type=int, default=None)
a = ap.parse_args()
sys.path.insert(0, os.path.join(a.repo, "lib"))
import lessons   # noqa: E402
import review   # noqa: E402

course = lessons.load(a.lessons)
IDS = list(course["lessons"])
CARDS = list(review.cards(course))
ST = os.path.join(os.environ["XDG_STATE_HOME"], "fedokawaii")
PTY = os.path.join(os.path.dirname(os.path.abspath(__file__)), "learn_pty.py")
FILES = ("days", "reviews", "learn.at", "learn.screen", "learn.place", "learn.guide", "learn/behind.tsv")
PARTS = ("home", "page", "day", "review", "map", "about", "badges", "progress", "reader", "tour", "", "x" * 300)


def date(r):
    return r.choice(["2026-11-11", "2026-02-29", "2024-02-29", "2026-13-45", "2026-00-10", "0000-00-00", "9999-12-31",
                     "9000-12-31", "1969-12-31", "1970-01-01", "２０２６-１１-１１", "٢٠٢٦-١١-١١", "2026-11-1", "2026/11/11",
                     f"{r.randrange(10000):04d}-{r.randrange(100):02d}-{r.randrange(100):02d}"])


def ident(r):
    return r.choice([r.choice(IDS), r.choice(CARDS), r.choice(IDS) + "#0", r.choice(IDS) + "#٣", "no-such-lesson",
                     "", "A", "a" * 5000, "../../etc", "京", r.choice(IDS) + "\x00"])


def line(r, name):
    if name == "days":
        c = [date(r), ident(r)]
    elif name == "reviews":
        c = [date(r), ident(r), r.choice(["right", "wrong", "RIGHT", "", "maybe"])]
    elif name == "learn.at":
        c = [ident(r), r.choice(["0", "3", "99999999999999999999", "-1", "²", "١", "", "x"])]
    elif name == "learn.screen":
        c = [r.choice(PARTS)]
    elif name == "learn.place":
        c = [str(r.randrange(-5, 10 ** 6)) for _ in range(r.randrange(7))]
    elif name == "learn.guide":
        k = r.choice(["chapter", "block", "tour", "toured", "read", "", "x"])
        c = [k + " " + r.choice(["0", "7", "²", "-3", "99999999999999999999", "nope", "京", ""])]
    else:
        c = [ident(r), "fd", "1.0", r.choice(["2.0", "", "x\ty"])]
    r.shuffle(c) if r.random() < 0.1 else None
    if r.random() < 0.15:
        c = c[:r.randrange(len(c) + 1)] + [""] * r.randrange(3)
    return "\t".join(c) + r.choice(["\n", "\n", "\r\n", "", "\x00\n"])


def fill(r, name):
    path = os.path.join(ST, name)
    os.makedirs(os.path.dirname(path), exist_ok=True)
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
            f.write(b"\xff\xfe" + "café\t\xe9\n".encode("latin1") * r.randrange(1, 50))
        elif shape == "huge":
            one = line(r, name).encode("utf-8", "surrogatepass")
            f.write(one * (4_000_000 // max(1, len(one))))
        elif shape == "lines":
            f.write("".join(line(r, name) for _ in range(r.randrange(1, 300))).encode("utf-8"))
    if shape == "unreadable":
        os.chmod(path, 0)
    return shape


def run(cmd, timeout):
    try:
        p = subprocess.run(cmd, capture_output=True, timeout=timeout, stdin=subprocess.DEVNULL)
        return p.returncode, (p.stdout + p.stderr).decode("utf-8", "replace")
    except subprocess.TimeoutExpired:
        return 124, "no answer in %d s" % timeout


seed = a.seed if a.seed is not None else random.randrange(10 ** 9)
print(f"seed {seed}")
fails = 0
for n in range(a.rounds):
    r = random.Random(seed * 1000 + n)
    shutil.rmtree(ST, ignore_errors=True)
    os.makedirs(ST)
    shapes = {name: fill(r, name) for name in FILES}
    size = f"{r.choice([118, 80, 40, 39, 20])}x{r.choice([40, 24, 10, 9, 5])}"
    keys = [r.choice(["l", "r", "p", "b", "m", "w", "s", "\r", "\x1b", "j", " ", "h"]) for _ in range(r.randrange(6))]
    for cmd, t in (([sys.executable, "-B", "-I", PTY, size, *keys, "!dump", "\x1b", "\x1b", "\x1b"], 30),
                   (["kawa-learn", "--place"], 20), (["kawa-learn", "--text", "--cols", "60"], 20)):
        code, out = run(cmd, t)
        if code != 0 or "Traceback" in out:
            fails += 1
            print(f"FAIL round {n} (--seed {seed} --rounds {n + 1}): {' '.join(cmd[3:] if cmd[0] == sys.executable else cmd)!r} "
                  f"exit {code}; files {shapes}\n{out[-1200:]}")
            break
    for root, dirs, files in os.walk(ST):       # (an unreadable file left behind blocks the next round's rmtree on some systems)
        for x in dirs + files:
            os.chmod(os.path.join(root, x), 0o700)
print(f"{a.rounds} rounds, {fails} failed")
sys.exit(1 if fails else 0)

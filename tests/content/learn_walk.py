#!/usr/bin/env python3
"""learn_walk.py REPO FOLDER WIDTH… — every lesson of FOLDER laid out at each width in one run of kawa-learn's own
code, its answer shown: no line wider than the width, no word of its text lost (a keycap read as its letters),
nothing dotted that the text does not have, no key markup ([[Enter]]) left raw on screen. Prints what is wrong; says how many lines it read. Exit 1 when something is."""
import importlib.machinery
import importlib.util
import os
import re
import sys

repo, folder = sys.argv[1:3]
os.environ.update(KAWA_TOOLKIT=repo, KAWA_LEARN=folder)
sys.dont_write_bytecode = True
loader = importlib.machinery.SourceFileLoader("kawa_learn", os.path.join(repo, "bin/kawa-learn"))
spec = importlib.util.spec_from_loader("kawa_learn", loader)
k = importlib.util.module_from_spec(spec)
loader.exec_module(k)
course = k.Course()
bad = 0
lines = 0
PICT = {0xFF01B: " super ", 0xFF01C: " shift ", 0xFF02B: " "}    # (a chord's tile: Super and Shift its pictures, + between)


def cap(c):
    """a keycap's cell read back as what it says: its ends a space, Super and Shift their names, a letter itself"""
    n = ord(c[0])
    if n >= 0x100000:                                   # (S246.2: a sign dropped or raised, or an end with more or less air)
        n = 0xFF002 if n >= 0x100800 else 0xFF000 + (n - 0x100000) % 0x80
    return PICT.get(n, " " if n <= 0xFF002 else chr(n - 0xFF000))


for le in course.by_id.values():
    text = k.page_text(le, k.layers(le))
    # (a picture with no cell size: its words)
    src = re.sub(r"^```picture\n(.*?)\n```$", lambda m: k.Picture(m[1]).words, text, flags=re.M | re.S)
    src = re.sub(r"^```(?:\S*$|term |file )", " ", src, flags=re.M)
    src = re.sub(r"\[\[([^\]\s]+)\]\]", lambda m: " ".join(k.CAP_NAME.get(x.lower(), x) for x in m[1].split("+")), src)
    src = k.CHORD.sub(lambda m: " ".join(k.CAP_NAME.get(x.lower(), x) for x in m[1].split("+")), src)
    want = set(re.findall(r"[^\W_]+", src.lower()))
    for width in map(int, sys.argv[3:]):
        page = k.Page(text, {}, le["title"])
        page.hl = {}
        out = page.layout(width)
        got = set()
        for ln in out:
            s = re.sub("[\U000FF000-\U000FF07F\U00100000-\U00100FFF]", cap, k.plain(ln.runs))
            lines += 1
            raw = re.findall(r"\[\[[^\]\s]+\]\]", s)
            if raw:
                print(f"{le['id']} at {width}: raw key markup {raw[:3]}: {s[:60]}")
                bad += 1
            got.update(re.findall(r"[^\W_]+", s.lower()))
            if k.run_cols(ln.runs) > width:
                print(f"{le['id']} at {width}: a line of {k.run_cols(ln.runs)}: {s[:60]}")
                bad += 1
        # (a word longer than the line is cut across lines: compare what is left without spaces)
        joined = re.sub("[\U000FF000-\U000FF07F\U00100000-\U00100FFF]", lambda c: cap(c).strip(),
                        "".join(k.plain(ln.runs).lstrip("│↳ ") for ln in out)).lower()
        lost = [w for w in want - got if w not in joined]
        if lost:
            print(f"{le['id']} at {width}: lost {sorted(lost)[:8]}")
            bad += 1
print(f"{len(course.by_id)} lessons, {lines} lines read")
sys.exit(1 if bad else 0)

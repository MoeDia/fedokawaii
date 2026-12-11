#!/usr/bin/env python3
"""tools/rod-check.py — no lacquer rods (S232, S248): fails on a picture with a run of the lacquer ink.

    python3 -B tools/rod-check.py PNG…

The rods were dwl's thick Vandyke-red bars along a layer surface's top and bottom edge. Every surface is one
frame now (the hairline, design-system §4), and the lacquer (82241f, its shades) is only ever the ink of a few
words, never a line: a horizontal or vertical run of 24 px of it, in any of its shades, is a rod. Exit 0 none ·
1 a rod (named with its place) · 2 misuse."""
import sys
from PIL import Image

LACQUER = [(0x82, 0x24, 0x1F), (0x4E, 0x15, 0x12)]   # the lacquer and its shade: the rods' two inks
RUN = 24      # a run this long ...
THICK = 2     # ... on this many rows (or columns) together is a bar; a 1 px hairline is a frame
TOL = 6


def near(p):
    return any(abs(p[0] - c[0]) <= TOL and abs(p[1] - c[1]) <= TOL and abs(p[2] - c[2]) <= TOL for c in LACQUER)


def runs(im):
    """(kind, line, start, length) of every bar: RUN px of the lacquer, in THICK neighbouring lines."""
    w, h = im.size
    px = im.load()
    out = []
    for kind, outer, inner, at in (("row", h, w, lambda a, b: px[b, a]), ("column", w, h, lambda a, b: px[a, b])):
        mark = [[near(at(i, j)) for j in range(inner)] for i in range(outer)]
        for i in range(outer - THICK + 1):
            n = 0
            for j in range(inner + 1):
                if j < inner and all(mark[i + k][j] for k in range(THICK)):
                    n += 1
                else:
                    if n >= RUN:
                        out.append((kind, i, j - n, n))
                    n = 0
    return out


def main(argv):
    if not argv:
        print(__doc__)
        return 2
    bad = 0
    for f in argv:
        r = runs(Image.open(f).convert("RGB"))
        if r:
            bad = 1
            print(f"{f}: a rod — {len(r)} runs, first: {r[0][0]} {r[0][1]} from {r[0][2]} for {r[0][3]} px")
        else:
            print(f"{f}: no rod")
    return bad


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))

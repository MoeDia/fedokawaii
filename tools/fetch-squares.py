#!/usr/bin/env python3 -I
"""tools/fetch-squares.py PNG — measure fetch's row of colour squares in a capture of a foot window (S187):
the penguin's left edge is column 0, its top row 2, so the cell grid is known; the squares must start in
column 17, be 10 x 10, one every two cells (pitch 20), end level with the penguin's feet, the last on a whole
cell. Prints the numbers; exit 0 when all hold, 1 when not, 2 when no fetch is in the picture."""
import sys
from PIL import Image

im = Image.open(sys.argv[1]).convert("RGB")
W, H = im.size
px = im.load()
cx, cy = 400, min(H - 1, 600)
ground = px[cx, cy]                       # (inside the terminal, far from its text)
def off(x, y):
    return px[x, y] != ground
# the penguin: the leftmost run of non-ground pixels in the upper part of the window, its bbox
pts = [(x, y) for y in range(16, min(H, 700)) for x in range(16, 400) if off(x, y)
       and sum(abs(a - b) for a, b in zip(px[x, y], ground, strict=True)) > 60]
if not pts:
    sys.exit(2)
col0 = [p for p in pts if p[0] < 200]
top0 = min(p[1] for p in col0)
col0 = [p for p in col0 if p[1] < top0 + 160]   # (the penguin is 8 rows of 20; the prompt below is not it)
x0 = min(p[0] for p in col0)
top = min(p[1] for p in col0 if p[0] < x0 + 140)
feet = max(p[1] for p in col0 if p[0] < x0 + 140) + 1       # (the row after the feet)
cell_x, cell_y = 10, 20
oy = top - 2 * cell_y                                         # (the grid's top: the penguin starts in row 2)
# the squares: runs of one colour in the row just above the feet's bottom, from column 16 on
y = feet - 5
runs, x = [], x0 + 16 * cell_x
while x < min(W, x0 + 17 * cell_x + 12 * cell_x):
    if off(x, y) and px[x, y] != px[x - 1, y]:
        e = x
        while off(e, y) and px[e, y] == px[x, y]:
            e += 1
        runs.append((x, e))
        x = e
    else:
        x += 1
ok = True
def chk(what, got, want):
    global ok
    good = got == want
    ok &= good
    print(f"{'ok ' if good else 'BAD'} {what}: {got}" + ("" if good else f" (wanted {want})"))
chk("squares", len(runs), 6)
if runs:
    chk("first starts in column 17", (runs[0][0] - x0) / cell_x, 17.0)
    chk("widths", sorted({e - s for s, e in runs}), [10])
    chk("pitch", sorted({runs[i + 1][0] - runs[i][0] for i in range(len(runs) - 1)}), [20])
    chk("last ends on a whole cell", (runs[-1][1] - x0) % cell_x, 0)
    s0 = runs[0][0]
    ys = [yy for yy in range(oy, feet + 20) if off(s0 + 4, yy) and yy >= feet - 12]
    ytop, ybot = min(ys), max(ys) + 1
    chk("height", ybot - ytop, 10)
    chk("bottom level with the penguin's feet", ybot, feet)
    chk("bottom on a cell's edge", (ybot - oy) % cell_y, 0)
sys.exit(0 if ok else 1)

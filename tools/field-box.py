#!/usr/bin/env python3
"""field-box.py — every box you type in, measured against the lock's (S246.6, 11 Dec 2026: "make sure the search box
looks the same as the login box on the lockscreen … be precise").

    python3 tools/field-box.py [--term] LOCKBOX.png SHOT.png…

LOCKBOX is build-lock4.py's lock-box.png of the same mood (284 x 40: frame A round the desk, the stair a pixel in). In
each shot every box is found by its hairline (a run of the lock box's border ink at least 40 px long whose corner drops
40 px in the same ink and no further — a window's hairline runs on) and held to the lock's: 40 tall; the hairline whole in that ink; the stair's 4 x 10 pixels in
the stair's ink and the pixels round them not; no fill (the ring a pixel inside the hairline, the stair's left out, is
the ground just outside the box); a caret, if one stands in it, 2 wide and 16 tall from 12 px under the box's top,
in the hairline's ink. --term: a text screen's box (screen.sh screen_read, art/icons.txt U+FF082 on), whose stair takes
the hairline's ink (a terminal cell has one ink: RELEASES.md known limits). One line a box; exit 1 on any miss, 2 when a shot holds no box at all."""
import sys
from PIL import Image

STAIR = (4, 3, 2, 1)


def stair_px(x0, y0, w, h):
    out = set()
    for j, n in enumerate(STAIR):
        for i in range(n):
            out |= {(x0 + 2 + i, y0 + 2 + j), (x0 + w - 3 - i, y0 + 2 + j),
                    (x0 + 2 + i, y0 + h - 3 - j), (x0 + w - 3 - i, y0 + h - 3 - j)}
    return out


def reference(path):
    im = Image.open(path).convert("RGB")
    w, h = im.size
    border, stair = im.getpixel((0, 0)), im.getpixel((2, 2))
    misses = [p for p in stair_px(0, 0, w, h) if im.getpixel(p) != stair]
    if misses or h != 40:
        sys.exit(f"field-box: {path} is not the lock's box ({h} tall, {len(misses)} stair pixels off)")
    return border, stair, h


def boxes(im, border, h):
    px, (W, H) = im.load(), im.size
    found = []
    for y in range(H - h + 1):
        x = 0
        while x < W:
            if px[x, y] != border:
                x += 1
                continue
            e = x
            while e < W and px[e, y] == border:
                e += 1
            if e - x >= h and all(px[x, y + j] == border for j in range(h)) and (y == 0 or px[x, y - 1] != border) \
                    and (y + h == H or px[x, y + h] != border):     # (a window's hairline, the same ink, runs on: not a box)
                if not any(fx == x and fy <= y < fy + h for fx, fy, _ in found):
                    found.append((x, y, e - x))
            x = e
    return found


def check(im, x0, y0, w, h, border, stair, term=False):
    px = im.load()
    bad = []
    edge = {(x0 + i, y0) for i in range(w)} | {(x0 + i, y0 + h - 1) for i in range(w)} \
        | {(x0, y0 + j) for j in range(h)} | {(x0 + w - 1, y0 + j) for j in range(h)}
    if any(px[p] != border for p in edge):
        bad.append("hairline not whole")
    st = stair_px(x0, y0, w, h)
    if any(px[p] != (border if term else stair) for p in st):
        bad.append("stair")
    ring_st = {(x + dx, y + dy) for x, y in st for dx in (-1, 0, 1) for dy in (-1, 0, 1)} - st - edge
    if any(px[p] in (border, stair) for p in ring_st if x0 < p[0] < x0 + w - 1 and y0 < p[1] < y0 + h - 1):
        bad.append("ink round the stair")
    ground = px[x0 - 2, y0 + h // 2]
    ring = {(x0 + 1 + i, y0 + 1) for i in range(w - 2)} | {(x0 + 1 + i, y0 + h - 2) for i in range(w - 2)} \
        | {(x0 + 1, y0 + 1 + j) for j in range(h - 2)} | {(x0 + w - 2, y0 + 1 + j) for j in range(h - 2)}
    off = [p for p in ring - st if px[p] != ground]
    if off:
        bad.append(f"filled ({len(off)} px inside the hairline not the ground {'%02x%02x%02x' % ground})")
    caret = None
    for x in range(x0 + 2, x0 + w - 3):
        col = [y for y in range(y0 + 2, y0 + h - 2) if px[x, y] == border]
        nxt = [y for y in range(y0 + 2, y0 + h - 2) if px[x + 1, y] == border]
        if len(col) == 16 and col == nxt and col == list(range(col[0], col[0] + 16)) \
                and not any(px[x + 2, y] == border for y in col) and not any(px[x - 1, y] == border for y in col):
            caret = (x - x0, col[0] - y0)
            break
    if caret and caret[1] != 12:
        bad.append(f"caret at y +{caret[1]}, not +12")
    return bad, caret, ground


def main(argv):
    term = "--term" in argv
    argv = [a for a in argv if a != "--term"]
    if len(argv) < 3:
        sys.exit(__doc__)
    border, stair, h = reference(argv[1])
    fails = empty = 0
    for path in argv[2:]:
        im = Image.open(path).convert("RGB")
        found = boxes(im, border, h)
        if not found:
            print(f"{path}: no box")
            empty += 1
        for x, y, w in found:
            bad, caret, ground = check(im, x, y, w, h, border, stair, term)
            fails += bool(bad)
            print(f"{path}: box {x},{y} {w} x {h}, ground {'%02x%02x%02x' % ground}, "
                  f"caret {'at +%d,+%d 2 x 16' % caret if caret else 'none'}: {'; '.join(bad) or 'as the lock'}")
    sys.exit(1 if fails else 2 if empty else 0)


if __name__ == "__main__":
    main(sys.argv)

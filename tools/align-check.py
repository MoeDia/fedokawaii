#!/usr/bin/env python3
"""align-check.py — a surface's spacing and edges measured from its shot (S250, 11 Dec 2026: "refine alignment and spacing
overall more in the whole system" — by machine, not by eye; design-system §3 Spacing).

    python3 tools/align-check.py [--json] SHEETS_DIR…      (tools/sheets.sh's out: THEME/AREA/STATE.png beside _base.png)
    python3 tools/align-check.py [--json] BASE.png STATE.png…

A surface is what a state drew over its area's empty desktop (the bounding box of the difference), framed by its 1 px
hairline. Inside it, the ground is the commonest colour; ink is anything else but the stair in the four corners. Measured,
in pixels at 1x, as the eye sees them (ink, not layout boxes):
  pad      the air from the hairline's inside to the nearest ink, on each side — at least the scale's 16 on all four, the sides equal (a fail else)
  edges    every block's left and right edge — a block is a band (the cursor's, a well, a keycap's paper: a box of one ink
           other than the ground, at least 8 px each way) or a run of ink on its own rows outside a band; two distinct
           edges 1 to 3 px apart, each held by two blocks or more, meant to be one (a fail)
  gaps     the air between two boxes one above the other in the same columns (bands, wells, keycaps) — on the scale
           4, 8, 12, 16 or 24 (a fail else)
  columns  the icons' left edges (first 16 px of the ink), the words' (to 40) and the right edges (last 40): each one value,
           1 px (the words' 2: a letter's own bearing) of spread, more a fail (S251)
  centre   a band's words: the air over their capitals' tops and under their baseline, equal within 1 px (a fail else;
           words without a capital or a tall letter are not judged)
One line a surface with its numbers and every fail; --json: all of it also in ./align-check.json (for a sheet). Exit 0 all on the scale · 1 a fail · 2 misuse."""
import json
import os
import sys
from collections import Counter

from PIL import Image, ImageChops

SCALE = (4, 8, 12, 16, 24)
PAD = 16


def surface_box(base, im):
    d = ImageChops.difference(im.convert("RGB"), base.convert("RGB")).convert("L").point(lambda v: 255 if v > 6 else 0)
    d = d.crop((0, 40, im.width, im.height))       # (the bar's strip: its clock moves between two shots)
    b = d.getbbox()
    return (b[0], b[1] + 40, b[2], b[3] + 40) if b else None


def boxes_of(px, x0, y0, x1, y1, ground):
    """Rectangles of one ink, not the ground, at least 8 x 8, filled but for what stands on them: found by their top-left
    corner (the ink above and left of it different) and grown while the row and the column hold that ink at both ends."""
    found, seen = [], set()
    for y in range(y0, y1 - 8):
        for x in range(x0, x1 - 8):
            c = px[x, y]
            if c == ground or (x, y) in seen or px[x - 1, y] == c or px[x, y - 1] == c:
                continue
            e = x
            while e < x1 and px[e, y] == c:
                e += 1
            if e - x < 8:
                continue
            b = y
            while b < y1 and px[x, b] == c and px[e - 1, b] == c:
                b += 1
            if b - y < 8 or sum(px[i, b - 1] == c for i in range(x, e)) < (e - x) * 0.6:
                continue
            found.append((x, y, e, b, c))
            seen |= {(i, j) for i in (x,) for j in range(y, b)}
    return found


def measure(base_path, path):
    base, im = Image.open(base_path), Image.open(path).convert("RGB")
    box = surface_box(base, im)
    if not box:
        return {"shot": path, "none": True}
    X0, Y0, X1, Y1 = box
    px = im.load()
    hair = px[X0, Y0 + (Y1 - Y0) // 2]
    framed = all(px[X0, y] == hair and px[X1 - 1, y] == hair for y in range(Y0 + 6, Y1 - 6))
    ix0, iy0, ix1, iy1 = (X0 + 1, Y0 + 1, X1 - 1, Y1 - 1) if framed else box
    ground = Counter(px[x, y] for x in range(ix0, ix1, 2) for y in range(iy0, iy1, 2)).most_common(1)[0][0]
    corner = 7 if framed else 0

    def ink(x, y):
        if px[x, y] == ground:
            return False
        cx = min(x - ix0, ix1 - 1 - x)
        cy = min(y - iy0, iy1 - 1 - y)
        return not (cx < corner and cy < corner)
    cols = [x for x in range(ix0, ix1) if any(ink(x, y) for y in range(iy0, iy1))]
    rows = [y for y in range(iy0, iy1) if any(ink(x, y) for x in range(ix0, ix1))]
    out = {"shot": path, "box": box, "framed": framed}
    if not cols:
        out["empty"] = True
        return out
    pad = {"left": cols[0] - ix0, "right": ix1 - 1 - cols[-1], "top": rows[0] - iy0, "bottom": iy1 - 1 - rows[-1]}
    out["pad"] = pad
    fails = [f"pad {k} {v}" for k, v in pad.items() if v < PAD] if framed else []   # (a band stands 16 clear; words are further in)
    if framed and abs(pad["left"] - pad["right"]) > 1:
        fails.append(f"pad left {pad['left']} and right {pad['right']} differ")
    bands = boxes_of(px, ix0, iy0, ix1, iy1, ground)
    out["bands"] = [(x, y, e - x, b - y) for x, y, e, b, _ in bands]

    def inband(x, y):
        return any(bx <= x < be and by <= y < bb for bx, by, be, bb, _ in bands)
    # blocks outside the bands: runs of rows with ink, split where a whole row is clear
    lines, cur = [], None
    for y in range(iy0, iy1):
        xs = [x for x in range(ix0, ix1) if ink(x, y) and not inband(x, y)]
        if xs:
            cur = [y, y, min(xs), max(xs)] if cur is None else [cur[0], y, min(cur[2], min(xs)), max(cur[3], max(xs))]
        elif cur:
            lines.append(cur)
            cur = None
    if cur:
        lines.append(cur)
    lefts = Counter([ln[2] for ln in lines] + [b[0] for b in bands])
    rights = Counter([ln[3] for ln in lines] + [b[2] - 1 for b in bands])
    out["lefts"], out["rights"] = sorted(lefts.items()), sorted(rights.items())
    for side, cnt in (("left", lefts), ("right", rights)):
        es = sorted(e for e, n in cnt.items() if n >= 2)
        for a, b in zip(es, es[1:], strict=False):
            if 1 <= b - a <= 3:
                fails.append(f"{side} edges {a - ix0} and {b - ix0} ({b - a} px apart)")
    # columns (S251): the first ink of each row's runs (merged where under 8 px apart) in the surface's two left zones —
    # the icons' (the first 16 px) and the words' (to 40) — and the last ink in its right zone (40 px): one value each
    # (1 px for a letter's own bearing), a spread is a fail
    first, word, last = [], [], []
    for y0, y1, _, _ in lines:
        xs = sorted({x for x in range(ix0, ix1) if not inband(x, y0) and any(ink(x, y) and not inband(x, y) for y in range(y0, y1 + 1))})
        runs = []
        for x in xs:
            if runs and x - runs[-1][1] < 8:
                runs[-1][1] = x
            else:
                runs.append([x, x])
        if len(runs) > 4:                           # (a grid, a calendar's days: not rows)
            continue
        for a_, b_ in runs:
            if b_ - a_ < 4 or y1 - y0 < 4:        # (a bead of a rule, a hairline: not a column's ink)
                continue
            if a_ - cols[0] < 16:
                first.append(a_)
            elif a_ - cols[0] < 40:
                word.append(a_)
            if cols[-1] - b_ < 40 and b_ - a_ < 120:   # (a value, a keycap, a dot: not the end of a long line)
                last.append(b_)
    for name, vs in (("icon column", first), ("word column", word), ("right column", last)):
        if len(vs) >= 3 and max(vs) - min(vs) > (2 if name == "word column" else 1):   # (a letter's own bearing: up to 2 in the face)
            fails.append(f"{name}: {len(vs)} edges over {max(vs) - min(vs)} px ({min(vs) - ix0} to {max(vs) - ix0})")
    out["columns"] = {"icon": sorted(set(first)), "word": sorted(set(word)), "right": sorted(set(last))}
    gaps = []
    bs = sorted(bands, key=lambda b: b[1])
    for i, (x, y, e, b, _) in enumerate(bs):
        under = [o for o in bs[i + 1:] if o[1] >= b and min(e, o[2]) - max(x, o[0]) >= 8]
        if under:
            g = min(o[1] for o in under) - b
            if 0 < g <= 40:
                gaps.append(g)
                if g not in SCALE:
                    fails.append(f"gap {g} under the box at {x - ix0},{y - iy0}")
    out["gaps"] = sorted(Counter(gaps).items())
    off = []
    for x, y, e, b, c in bands:
        if b - y > 40:
            continue
        words = Counter(px[i, j] for i in range(x + 1, e - 1) for j in range(y, b) if px[i, j] != c).most_common(1)
        if not words:
            continue
        w = words[0][0]                     # (the words' ink: the commonest one on the band — a picture's colours aside)
        cs = [(i, [j for j in range(y, b) if px[i, j] == w]) for i in range(x + 1, e - 1)]
        cs = [(i, js) for i, js in cs if js and len(js) < (b - y) - 2]
        if not cs:
            continue
        tops = min(js[0] for _, js in cs)
        foot = Counter(js[-1] for _, js in cs).most_common(1)[0][0]
        if foot - tops < 8:                 # (no capital, no tall letter: not judged)
            continue
        above, below = tops - y, b - 1 - foot
        if abs(above - below) > 1:
            off.append((x - ix0, y - iy0, above, below))
            fails.append(f"words off their band's centre at {x - ix0},{y - iy0}: {above} over, {below} under")
    out["centre"] = off
    out["fails"] = fails
    return out


def shots(argv):
    if len(argv) >= 2 and argv[0].endswith(".png"):
        return [(argv[0], s) for s in argv[1:]]
    pairs = []
    for top in argv:
        for dp, _, fs in sorted(os.walk(top)):
            if "_base.png" in fs:
                pairs += [(os.path.join(dp, "_base.png"), os.path.join(dp, f)) for f in sorted(fs)
                          if f.endswith(".png") and f != "_base.png"]
    return pairs


def main(argv):
    js = "--json" in argv
    argv = [a for a in argv if a != "--json"]
    pairs = shots(argv)
    if not pairs:
        print(__doc__)
        return 2
    res, bad = [], 0
    for b, s in pairs:
        r = measure(b, s)
        res.append(r)
        if r.get("none") or r.get("empty"):
            print(f"{s}: nothing drawn")
            continue
        bad += bool(r["fails"])
        p = r["pad"]
        print(f"{s}: pad {p['top']}/{p['right']}/{p['bottom']}/{p['left']}, {len(r['bands'])} boxes, gaps "
              f"{','.join(f'{g}x{n}' for g, n in r['gaps']) or '-'}: {'; '.join(r['fails']) or 'on the scale'}")
    if js:
        json.dump(res, open("align-check.json", "w"), indent=1, default=str)
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))

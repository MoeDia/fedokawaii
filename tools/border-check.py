#!/usr/bin/env python3
"""tools/border-check.py — one border per surface (S91.5): fails on a double border in a picture.

    python3 -B tools/border-check.py PNG X Y W H     the frame's box (its hairline's outer edge)
    python3 -B tools/border-check.py PNG --find RRGGBB   the box found: the outermost lines of that ink
    python3 -B tools/border-check.py PNG --rods RRGGBB [--moving]   a scroll's frame (§11), found by its lacquer's ink

A frame passes when its four hairlines are one ink from end to end (the middle 60 % of each edge,
13 px clear of a corner at least: the corners keep their fittings) — a see-through hairline over a window's border turns a run of it
another ink (the orange of quick settings' right edge, S91) — and when no second line runs inside
it: none of the 4 rows or columns within each hairline is one ink, other than the ground, along
the whole span (an old border left drawn under the new one) — and when no tick leaves a corner
(S94.2): a line running on from a hairline past the frame's corner for fewer than 40 px, a
window's border cut off just outside (a crop's margin, a window ending under the corner). A line
that runs on 40 px or more, or off the picture, is the window the frame lies on, not a tick. Exit 0 single · 1 a
double or a tick · 2 misuse.

A scroll's frame (--rods: a menu, panel, dialog or notice dwl hangs on two turned rods, §11) has no
hairline above and under its paper: two rods there, 6 rows each (a lit row, 3 of lacquer, a dark row,
ink), a knob at each end, the 2 rows of the frame's shadow on the paper's side of each, 2 px of silk
(the rod's dark ink) beside the hairline on either side. It passes when both rods are alike, row by
row and from knob to knob, each row one ink; the shade rows one ink each and the same at the same
distance from either rod; each silk 2 px and one ink, the hairlines one ink and the same, the same
silk on both sides; no second line in the 4 rows past the shade rows or the 4 columns inside a
hairline; and no tick out of the knobs' box. --moving: a frame of an unroll or a roll-up — the lower
rod passes over what the paper shows (its shade over words, a rule of the picture beside it): the rods,
the knobs, the silk, the hairlines and the ticks judged, not the shade or the lines by the lower rod;
paper too short to judge (the rods closed or nearly) is no fault.
"""
import sys

from PIL import Image


KANAGU = 13   # the corner fittings: 12 px of brass on the hairline (§4), never part of the span checked


def spans(im, x, y, w, h):
    """Each edge's hairline and the 4 lines inside it, as pixel lists over the middle 60 %."""
    px = im.load()
    cx, cy = max(w // 5, KANAGU), max(h // 5, KANAGU)     # (a short edge: its fittings still left out)
    xs = range(x + cx, x + w - cx)
    ys = range(y + cy, y + h - cy)
    edges = {
        "top": [[px[i, y + d] for i in xs] for d in range(5)],
        "bottom": [[px[i, y + h - 1 - d] for i in xs] for d in range(5)],
        "left": [[px[x + d, j] for j in ys] for d in range(5)],
        "right": [[px[x + w - 1 - d, j] for j in ys] for d in range(5)],
    }
    return edges


def check(im, box):
    x, y, w, h = box
    edges = spans(im, x, y, w, h)
    ground = im.getpixel((x + w // 2, y + h // 2 if h < 8 else y + 6))
    bad, inks = [], set()
    for name, lines in edges.items():
        hair = set(lines[0])
        if len(hair) != 1:
            bad.append(f"{name}: the hairline is {len(hair)} inks along its span (another line shows through)")
        inks |= hair
        for d, line in enumerate(lines[1:], 1):
            if len(set(line)) == 1 and line[0] != ground:
                bad.append(f"{name}: a second line {d} px inside the hairline (#{'%02x%02x%02x' % line[0][:3]})")
    if len(inks) > 1:
        bad.append(f"the four hairlines are {len(inks)} inks, not one")
    for corner, way, n in ticks(im, x, y, w, h):
        bad.append(f"{corner}: a tick {n} px long runs {way} out of the corner")
    return bad


TICK = 40     # a line past a corner shorter than this is a tick; longer, a window's border the frame lies on
SHADOW = 2    # §4: the shadow under and right of a frame, 2 px: not a tick


def ticks(im, x, y, w, h):
    """Lines that leave a corner along a hairline's axis and stop short: (corner, direction, length)."""
    W, H = im.size
    px = im.load()
    x1, y1 = x + w - 1, y + h - 1
    out = []
    # each corner, the two ways out of it along its hairlines; the ground is the pixel 3 px out diagonally
    for name, cx, cy, sx, sy in (("top-left", x, y, -1, -1), ("top-right", x1, y, 1, -1),
                                 ("bottom-left", x, y1, -1, 1), ("bottom-right", x1, y1, 1, 1)):
        gx, gy = cx + 3 * sx, cy + 3 * sy
        if not (0 <= gx < W and 0 <= gy < H):
            continue
        ground = px[gx, gy]
        for dx, dy in ((sx, 0), (0, sy)):     # along the top or bottom hairline, then along the side
            n, i, j = 0, cx + dx, cy + dy
            while 0 <= i < W and 0 <= j < H and px[i, j] != ground and n < TICK:
                n, i, j = n + 1, i + dx, j + dy
            shade = SHADOW if dx > 0 or dy > 0 else 0     # right and down, the frame's own shadow first
            if shade < n < TICK and 0 <= i < W and 0 <= j < H:     # (run off the picture: it goes on)
                out.append((name, "left" if dx < 0 else "right" if dx > 0 else "up" if dy < 0 else "down", n))
    return out


def find(im, ink):
    """The box of the frame in ink: the outermost columns and rows that are mostly that ink."""
    W, H = im.size
    px = im.load()
    cols = [i for i in range(W) if sum(px[i, j] == ink for j in range(H)) > 40]
    if len(cols) < 2:
        return None
    x0, x1 = cols[0], cols[-1]     # (rows: half the box's width in the ink — not the bar's tiles beside it)
    rows = [j for j in range(H) if sum(px[i, j] == ink for i in range(x0, x1 + 1)) > (x1 - x0) // 2]
    if not rows:
        return None
    return x0, rows[0], x1 - x0 + 1, rows[-1] - rows[0] + 1


ROD_T = 6     # §11: a turned rod's rows — lit, lacquer x 3, dark, ink


def one(line):
    return len(set(line)) == 1


def hexof(c):
    return "#%02x%02x%02x" % c[:3]


def rods(im, lacquer, moving=False):
    """The scroll frame lacquer hangs: (bad, box), box the knobs' (x, y, w, h); None when no two rods."""
    W, H = im.size
    px = im.load()
    runs = {}     # each row with a run of lacquer 40 px or more: its longest run
    for j in range(H):
        best, start = None, None
        for i in range(W + 1):
            if i < W and px[i, j] == lacquer:
                start = i if start is None else start
            elif start is not None:
                if i - start >= 40 and (best is None or i - start > best[1] - best[0]):
                    best = (start, i - 1)
                start = None
        if best:
            runs[j] = best
    groups = []
    for j in sorted(runs):
        if groups and groups[-1][-1] == j - 1:
            groups[-1].append(j)
        else:
            groups.append([j])
    # a rod: 3 rows of lacquer on one run (a line of that red in what the paper shows is not one)
    groups = [g for g in groups if len(g) == 3 and len({runs[j] for j in g}) == 1]
    if len(groups) != 2:
        return None
    bad = []
    rod = []      # each rod: its first row, its lacquer's run, its knobs' outer columns
    for g in groups:
        y0, (a, b) = g[0] - 1, runs[g[1]]
        dark = px[(a + b) // 2, y0 + 4]
        kl, kr = a, b
        while kl > 0 and px[kl - 1, g[1]] == dark:
            kl -= 1
        while kr < W - 1 and px[kr + 1, g[1]] == dark:
            kr += 1
        rod.append((y0, a, b, kl, kr))
        for d in range(ROD_T):
            if not one([px[i, y0 + d] for i in range(a, b + 1)]):
                bad.append(f"the rod at {y0}: row {d} is not one ink from {a} to {b}")
    (t0, ta, tb, tl, tr), (b0, ba, bb, bl, br) = rod
    if (ta, tb, tl, tr) != (ba, bb, bl, br):
        bad.append(f"the rods are not alike: the top one's lacquer {ta}..{tb}, knobs {tl}..{tr}; "
                   f"the bottom one's {ba}..{bb}, {bl}..{br}")
    else:
        for d in range(ROD_T):
            for i in range(tl, tr + 1):
                if px[i, t0 + d] != px[i, b0 + d]:
                    bad.append(f"the rods are not alike: row {d} at {i} {hexof(px[i, t0 + d])} against {hexof(px[i, b0 + d])}")
                    break
    p0, p1 = t0 + ROD_T, b0 - 1       # the paper between the rods (with its shade rows)
    cy = max((p1 - p0) // 5, KANAGU)
    if p1 - p0 + 1 - 2 * cy < 4:      # (too little paper to judge its sides: the rods closed or nearly)
        if not moving:
            bad.append(f"the paper between the rods is {p1 - p0 + 1} rows: a scroll still moving")
        return bad, (tl, t0 - 1, tr - tl + 1, b0 + ROD_T + 2 - t0)
    # the sides, on the paper's middle row: ground, the silk, the hairline
    ym = (p0 + p1) // 2
    silk = px[(ta + tb) // 2, t0 + 4]
    sides = []
    for name, start, step in (("left", tl, 1), ("right", tr, -1)):
        i = start
        while px[i, ym] != silk and abs(i - start) < 12:
            i += step
        n = 0
        while px[i, ym] == silk:
            i, n = i + step, n + 1
        if n != 2:
            bad.append(f"{name}: the silk is {n} px, not 2")
        sides.append((name, i - step * n, i, step))     # its silk's first column, the hairline's
    ys = range(p0 + cy, p1 - cy + 1)
    hairs = set()
    for name, s0, hx, step in sides:
        for k in range(2):
            col = [px[s0 + step * k, j] for j in ys]
            if not one(col) or col[0] != silk:
                bad.append(f"{name}: the silk's column {s0 + step * k} is not one ink along the paper")
        col = [px[hx, j] for j in ys]
        if not one(col):
            bad.append(f"{name}: the hairline at {hx} is {len(set(col))} inks along the paper (another line shows through)")
        hairs.add(col[0])
    if len(hairs) > 1:
        bad.append(f"the two hairlines are {len(hairs)} inks, not one")
    hl, hr = sides[0][2], sides[1][2]
    cx = max((hr - hl) // 5, KANAGU)
    xs = range(hl + 1 + cx, hr - cx)
    rowstrips = [(where, d, [px[i, j] for i in xs]) for d in range(3, 7)
                 for where, j in (("under the top rod", p0 + d - 1),) + (() if moving else (("over the bottom rod", p1 - d + 1),))]
    colstrips = [(name, d, [px[hx + step * d, j] for j in ys]) for name, _, hx, step in sides for d in range(1, 5)]
    # the paper's ink: the most of what the strips judged show (a line is one strip of four; a band of what the
    # paper shows, a chosen row filling a short paper, is not the ground)
    seen = [c for _, _, line in rowstrips + colstrips for c in line]
    ground = max(set(seen), key=seen.count)
    # the shade rows: one ink each, alike at the same distance from either rod
    for d in () if moving else (1, 2):
        top, foot = [px[i, p0 + d - 1] for i in xs], [px[i, p1 - d + 1] for i in xs]
        if not one(top) or not one(foot) or top[0] != foot[0]:
            bad.append(f"the shade row {d} from the rods: not one ink, or not the same under the top rod and over the bottom one")
    for where, d, line in rowstrips:
        if one(line) and line[0] != ground:
            bad.append(f"a second line {where}, {d} rows from it ({hexof(line[0])})")
    for name, d, col in colstrips:
        if one(col) and col[0] != ground:
            bad.append(f"{name}: a second line {d} px inside the hairline ({hexof(col[0])})")
    box = (tl, t0 - 1, tr - tl + 1, b0 + ROD_T + 2 - t0)    # the knobs reach a row over and under each rod
    for corner, way, n in ticks(im, *box):
        bad.append(f"{corner}: a tick {n} px long runs {way} out of the knobs' corner")
    return bad, box


def main(argv):
    if len(argv) in (3, 4) and argv[1] == "--rods" and argv[3:] in ([], ["--moving"]):
        im = Image.open(argv[0]).convert("RGB")
        got = rods(im, tuple(bytes.fromhex(argv[2])), moving=argv[3:] == ["--moving"])
        if got is None:
            print(f"border-check: no two rods of #{argv[2]} lacquer", file=sys.stderr)
            return 2
        bad, box = got
        for b in bad:
            print(f"border-check: {argv[0]} rods {box}: {b}")
        if not bad:
            print(f"border-check: {argv[0]} rods {box}: one frame")
        return 1 if bad else 0
    if len(argv) == 3 and argv[1] == "--find":
        im = Image.open(argv[0]).convert("RGB")
        box = find(im, tuple(bytes.fromhex(argv[2])))
        if box is None:
            print(f"border-check: no frame in #{argv[2]}", file=sys.stderr)
            return 2
    elif len(argv) == 5:
        im = Image.open(argv[0]).convert("RGB")
        box = tuple(int(a) for a in argv[1:])
    else:
        print(__doc__.split("\n\n")[1], file=sys.stderr)
        return 2
    bad = check(im, box)
    for b in bad:
        print(f"border-check: {argv[0]} {box}: {b}")
    if not bad:
        print(f"border-check: {argv[0]} {box}: one border")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))

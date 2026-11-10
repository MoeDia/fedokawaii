#!/usr/bin/env python3
"""tools/border-check.py — one border per surface (S91.5): fails on a double border in a picture.

    python3 -B tools/border-check.py PNG X Y W H     the frame's box (its hairline's outer edge)
    python3 -B tools/border-check.py PNG --find RRGGBB   the box found: the outermost lines of that ink

A frame passes when its four hairlines are one ink from end to end (the middle 60 % of each edge,
13 px clear of a corner at least: the corners keep their fittings) — a see-through hairline over a window's border turns a run of it
another ink (the orange of quick settings' right edge, S91) — and when no second line runs inside
it: none of the 4 rows or columns within each hairline is one ink, other than the ground, along
the whole span (an old border left drawn under the new one) — and when no tick leaves a corner
(S94.2): a line running on from a hairline past the frame's corner for fewer than 40 px, a
window's border cut off just outside (a crop's margin, a window ending under the corner). A line
that runs on 40 px or more, or off the picture, is the window the frame lies on, not a tick. Exit 0 single · 1 a
double or a tick · 2 misuse.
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


def main(argv):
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

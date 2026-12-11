#!/usr/bin/env python3
"""tools/pips-check.py — every bar and meter in the system is one form (S247, design-system §4 Meter).

The form: a lit pip PIP_W × PIP_H (3 × 9), pips PIP_PITCH (5) apart, so a run of n pips is n * 5 - 2 px;
an unlit one a 1 × 1 `faint` dot at the pip's heart (x + 1, y + 4); nothing else is a bar.

  pips-check.py code                 the sources agree: the font's pip-on / pip-off glyphs (art/icons.txt),
                                     kawa-panel's constants and run lengths (every run a whole multiple of the pitch)
  pips-check.py sheet IMG [--scale N] [--min N]
                                     a screenshot (N = its pixels per design pixel: 1 live, 2 a 2x sheet): every
                                     lit pip must be 3 × 9, every dot 1 × 1, the pips of a row on one 5 px grid,
                                     the dots at +1 / +4 of a pip's slot; prints each run and every miss

Exit 0 whole · 1 a miss (named) · 2 misuse or an unreadable image.
"""
import argparse
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
PIP_W, PIP_H, PIP_PITCH = 3, 9, 5


def glyph(name):
    """The rows of an `@name` glyph in art/icons.txt as strings of '#' and '.'."""
    rows, on = [], False
    for line in open(os.path.join(ROOT, "art", "icons.txt"), encoding="utf-8"):
        line = line.rstrip("\n")
        if line.startswith("@"):
            if on:
                break
            on = line.split()[0] == "@" + name
            continue
        if on and re.fullmatch(r"[.#]+", line):
            rows.append(line)
    return rows


def code():
    bad = []
    on, off = glyph("pip-on"), glyph("pip-off")
    ys = [y for y, r in enumerate(on) if "#" in r]
    if not on or not ys or ys[-1] - ys[0] + 1 != PIP_H or any(r != on[ys[0]] for r in on[ys[0]:ys[-1] + 1]):
        bad.append(f"pip-on is not {PIP_H} equal rows")
    else:
        r = on[ys[0]]
        runs = [m.span() for m in re.finditer("#+", r)]
        if [b - a for a, b in runs] != [PIP_W, PIP_W] or runs[1][0] - runs[0][0] != PIP_PITCH:
            bad.append(f"pip-on row {r}: not two pips {PIP_W} wide {PIP_PITCH} apart")
        if len(r) != 2 * PIP_PITCH:
            bad.append(f"pip-on advance {len(r)}: not two pitches")
        mid = ys[0] + PIP_H // 2
    dots = [(y, m.start()) for y, r in enumerate(off) for m in re.finditer("#", r)]
    if len(dots) != 2 or dots[0][0] != dots[1][0] or dots[1][1] - dots[0][1] != PIP_PITCH:
        bad.append(f"pip-off: not two dots {PIP_PITCH} apart on one row: {dots}")
    elif ys and (dots[0][0] != mid or dots[0][1] != on[ys[0]].index("#") + 1):
        bad.append(f"pip-off dots {dots} are not at the pips' heart (row {mid}, x + 1)")
    src = open(os.path.join(ROOT, "bin", "kawa-panel"), encoding="utf-8").read()
    m = re.search(r"^PIPS, PIP_W, PIP_H, PIP_PITCH = (\d+), (\d+), (\d+), (\d+)", src, re.M)
    if not m or tuple(map(int, m.groups()))[1:] != (PIP_W, PIP_H, PIP_PITCH):
        bad.append(f"kawa-panel PIPS/PIP_W/PIP_H/PIP_PITCH {m and m.groups()} is not 3, 9, 5")
    else:
        pips = int(m.group(1))
        print(f"quick settings' level: {pips} pips = {pips * PIP_PITCH - 2} px")
    cell = re.search(r"^CELL, ROW = (\d+)", src, re.M)
    seg = re.search(r"^SEGS, SEG_W, SEG_H = (\d+), (\d+), (\d+)", src, re.M)
    big = re.search(r"^BIG_SEGS\s*=\s*(\d+)", src, re.M)
    if cell and seg and big:
        c, sw = int(cell.group(1)), int(seg.group(2))
        for name, n in (("meter", int(seg.group(1))), ("instrument", int(big.group(1)))):
            w = n * c - (c - sw)
            k = (w + PIP_PITCH - PIP_W) // PIP_PITCH
            ok = k * PIP_PITCH - (PIP_PITCH - PIP_W) == w
            print(f"{name}: {n} cells -> {w} px -> {k} pips" + ("" if ok else f"  (run {k * PIP_PITCH - 2} px: {w} is not a whole multiple)"))
            if not ok:
                bad.append(f"{name}: {w} px is not a whole number of pips at pitch {PIP_PITCH}")
    return bad


def sheet(path, scale, min_pips):
    import numpy as np
    from PIL import Image
    from scipy import ndimage
    im = np.asarray(Image.open(path).convert("RGB")).astype(int)
    H, W, _ = im.shape
    s = scale
    # the commonest colour of each row band is the ground; ink = differs from the pixel 1 px left and right
    # of a whole run. Simplest sound rule: components of a colour that is not the local ground.
    packed = (im[:, :, 0] << 16) | (im[:, :, 1] << 8) | im[:, :, 2]
    ground = np.zeros_like(im)
    for y in range(H):
        v, c = np.unique(packed[y], return_counts=True)
        g = int(v[c.argmax()])
        ground[y] = (g >> 16, g >> 8 & 255, g & 255)
    ink = (np.abs(im - ground).sum(axis=2) > 30)
    lab, n = ndimage.label(ink, structure=np.ones((3, 3)))
    objs = ndimage.find_objects(lab)
    pips, dots = [], []
    for i, sl in enumerate(objs, 1):
        h, w = sl[0].stop - sl[0].start, sl[1].stop - sl[1].start
        solid = (lab[sl] == i).all()
        if solid and (w, h) == (PIP_W * s, PIP_H * s):
            pips.append((sl[0].start, sl[1].start))
        elif solid and (w, h) == (s, s):
            dots.append((sl[0].start, sl[1].start))
    # runs: pips whose y is the same and whose x are a multiple of the pitch apart, within 3 pitches of a neighbour
    bad = []
    by_y = {}
    for y, x in pips:
        by_y.setdefault(y, []).append(x)
    runs = []
    for y, xs in sorted(by_y.items()):
        xs.sort()
        cur = [xs[0]]
        for x in xs[1:]:
            if x - cur[-1] <= 3 * PIP_PITCH * s:
                cur.append(x)
            else:
                runs.append((y, cur))
                cur = [x]
        runs.append((y, cur))
    for y, xs in runs:
        if len(xs) < min_pips:
            continue
        ds = sorted(x for dy, x in dots if dy == y + (PIP_H // 2) * s)
        x0 = xs[0]
        for a, b in zip(xs, xs[1:], strict=False):
            if (b - a) % (PIP_PITCH * s):
                bad.append(f"y {y // s} x {a // s}-{b // s}: pips {(b - a) / s:g} apart, not a multiple of {PIP_PITCH}")
        # the dots of this run: on the same grid, at +1
        near = [x for x in ds if x0 - 4 * PIP_PITCH * s <= x <= xs[-1] + 4 * PIP_PITCH * s]
        for x in near:
            if (x - x0 - s) % (PIP_PITCH * s):
                bad.append(f"y {y // s}: dot at x {x // s} is off the pips' grid (heart is +1)")
        span = (xs[-1] - x0 + PIP_W * s) // s
        print(f"run y {y // s:5d} x {x0 // s:5d}: {len(xs)} lit pips, {len(near)} dots, lit {span} px")
    # a near-miss: a 9-high box 2 or 4 wide, a 3-wide box 8 or 10 high, a 2 or 4 px dot, in a run's rows
    for sl in objs:
        h, w = sl[0].stop - sl[0].start, sl[1].stop - sl[1].start
        if any(abs(sl[0].start - y) <= 2 * s and xs[0] - 3 * PIP_PITCH * s <= sl[1].start <= xs[-1] + 3 * PIP_PITCH * s
               for y, xs in runs if len(xs) >= min_pips) and ((h == PIP_H * s and w != PIP_W * s and w <= 5 * s and w > s)
                                                                                      or (w == PIP_W * s and h != PIP_H * s and 6 * s <= h <= 12 * s)):
            bad.append(f"y {sl[0].start // s} x {sl[1].start // s}: a {w / s:g} × {h / s:g} box where a pip is {PIP_W} × {PIP_H}")
    if not runs:
        print("no pips found")
    return bad


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    sub.add_parser("code")
    p = sub.add_parser("sheet")
    p.add_argument("img")
    p.add_argument("--scale", type=int, default=1)
    p.add_argument("--min", type=int, default=3, dest="min_pips")
    a = ap.parse_args()
    try:
        bad = code() if a.cmd == "code" else sheet(a.img, a.scale, a.min_pips)
    except (OSError, ImportError) as e:
        print(f"pips-check: {e}", file=sys.stderr)
        return 2
    for b in bad:
        print("MISS", b)
    print("whole" if not bad else f"{len(bad)} miss(es)")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())

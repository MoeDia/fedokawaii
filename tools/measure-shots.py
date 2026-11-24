#!/usr/bin/env python3
"""tools/measure-shots.py DIR [ID…] — the surfaces of docs/surfaces.tsv measured on their shots (tools/surface-shots.sh's
DIR: ID-dark.png, ID-light.png, with desktop-THEME.png the empty desktop, the bar at rest): for each thing that floats over the desktop, its box, how far its
middle is from the screen's (a centred one: 0), and the air between its frame and its ink on the four sides (S131:
equal on opposite sides, on the scale of 4). One line a surface and theme; a line starting FAIL names what is off.
Exit 1 with any FAIL."""
import csv
import pathlib
import sys

from PIL import Image, ImageChops

ROOT = pathlib.Path(__file__).resolve().parent.parent
DIMS = {"power"}     # (lays a shade over the whole screen: its box is not readable from a difference)
ANCHORED = {"quick", "weather", "drives", "downloads", "record", "quick-sound", "calendar", "notice", "file", "shrink", "osd-volume", "osd-brightness"}   # (hung under the bar or at an edge: not centred)
TERM_PAD = 12        # (foot.ini pad=12x12; the first glyph's ink may sit a pixel inside its cell, so air counts from the box edge)
FRAME = 8            # the frame's own band inside the box (hairline, fittings): not ink
RODS = {"launcher", "quick", "quick-sound", "calendar", "help", "system", "config", "power", "weather", "drives", "downloads", "record"}
# a panel hangs between dwl's two rods: they stand 6 px past its hairline either side, and their silk and shadow end
# 12 rows in at the top and at the foot; the brass in its corners 12 px square
OVER, ROD, BRASS = 6, 12, 14
# words set from the left, nothing that reaches the right edge: what is right of them is their length, not padding
LEFT = {"notice", "books", "asobi", "system"}
# (their commonest ink is a fill, a rule or the faint words of an empty state, not words to be read)
FILLS = {"books", "notes", "osd-volume", "drives", "downloads", "quick-sound", "clip", "asobi"}


def box_of(im, base):
    d = ImageChops.difference(im, base).crop((0, 34, im.width, im.height)).point(lambda v: 255 if v > 40 else 0)
    b = d.getbbox()
    return None if not b else (b[0], b[1] + 34, b[2], b[3] + 34)


def rod_air(im, box):
    """the paper inside a panel's hairlines and rods, its corners apart: (left and right from the hairline, top and
    bottom from the rods) to the first ink — the cursor's band and a field's inset are paper"""
    x0, y0, x1, y1 = box[0] + OVER + 2, box[1] + ROD, box[2] - OVER - 2, box[3] - ROD
    inner = im.crop((x0, y0, x1, y1))
    ground = max(inner.getcolors(inner.width * inner.height), key=lambda c: c[0])[1]
    d = ImageChops.difference(inner, Image.new("RGB", inner.size, ground)).convert("L").point(lambda v: 255 if v > 24 else 0)
    for cx in (0, inner.width - BRASS):
        for cy in (0, inner.height - BRASS):
            d.paste(0, (cx, cy, cx + BRASS, cy + BRASS))
    ink = d.getbbox()
    return None if not ink else (ink[0] + 1, inner.width - ink[2] + 1, ink[1], inner.height - ink[3])


def air(im, box):
    """the ground inside the box (its commonest colour) and the first ink from each side, past the frame's band"""
    x0, y0, x1, y1 = box[0] + FRAME, box[1] + FRAME, box[2] - FRAME, box[3] - FRAME
    inner = im.crop((x0, y0, x1, y1))
    ground = max(inner.getcolors(inner.width * inner.height), key=lambda c: c[0])[1]
    ink = ImageChops.difference(inner, Image.new("RGB", inner.size, ground)).point(lambda v: 255 if v > 48 else 0).getbbox()
    if not ink:
        return None
    return ink[0] + FRAME, inner.width - ink[2] + FRAME, ink[1] + FRAME, inner.height - ink[3] + FRAME


def row_gap(im, box):
    """the smallest blank band between two inked rows inside the frame (S131): 2 px is two lines almost touching (1 px is a hairline between list rows)"""
    x0, y0, x1, y1 = box[0] + FRAME, box[1] + FRAME, box[2] - FRAME, box[3] - FRAME
    inner = im.crop((x0, y0, x1, y1))
    ground = max(inner.getcolors(inner.width * inner.height), key=lambda c: c[0])[1]
    d = ImageChops.difference(inner, Image.new("RGB", inner.size, ground)).point(lambda v: 255 if v > 48 else 0).convert("L")
    w, h = d.size
    px = d.load()
    inked = [any(px[x, y] for x in range(w)) for y in range(h)]
    gaps, run, seen = [], 0, False
    for v in inked:
        if v:
            if seen and run:
                gaps.append(run)
            seen, run = True, 0
        else:
            run += 1
    return min((g for g in gaps if g > 1), default=None)


def lum(c):
    def f(v):
        return v / 255 / 12.92 if v / 255 <= 0.03928 else ((v / 255 + 0.055) / 1.055) ** 2.4
    return 0.2126 * f(c[0]) + 0.7152 * f(c[1]) + 0.0722 * f(c[2])


def contrast(im, box):
    """the commonest ink colour inside the frame against the ground (S136: 3:1 is the floor for a mark)"""
    inner = im.crop((box[0] + FRAME, box[1] + FRAME, box[2] - FRAME, box[3] - FRAME))
    cols = sorted(inner.getcolors(inner.width * inner.height), reverse=True)
    ground = cols[0][1]
    ink = [c for n, c in cols[1:] if sum(abs(a - b) for a, b in zip(c, ground, strict=True)) > 96]
    if not ink:
        return None
    a, b = sorted((lum(ground), lum(ink[0])))
    return (b + 0.05) / (a + 0.05)


def text_contrast(im, box):
    """per text (S136): each ink colour (a colour of 15 px or more, under 3% of the box) against the background colour (3% or more) it reads best on; the lowest of them"""
    inner = im.crop((box[0] + FRAME, box[1] + FRAME, box[2] - FRAME, box[3] - FRAME))
    n = inner.width * inner.height
    cols = inner.getcolors(n)
    grounds = [c for k, c in cols if k >= n * 0.03]
    inks = [c for k, c in cols if 15 <= k < n * 0.03 and min(sum(abs(a - b) for a, b in zip(c, g, strict=True)) for g in grounds) > 96]
    worst = None
    for c in inks:
        best = max((max(lum(c), lum(g)) + 0.05) / (min(lum(c), lum(g)) + 0.05) for g in grounds)
        if worst is None or best < worst:
            worst = best
    return worst


def main():
    d = pathlib.Path(sys.argv[1])
    only = set(sys.argv[2:])
    bad = 0
    dark_box = {}      # (the same window in both themes: the light shot's shadow ring is not told from its frame by a picture difference, so light takes dark's box when they agree to 40 px)
    for th in ("dark", "light"):
        base = Image.open(d / f"desktop-{th}.png").convert("RGB")
        for r in csv.reader(open(ROOT / "docs/surfaces.tsv", encoding="utf-8"), delimiter="\t"):
            sid = r[0]
            f = d / f"{sid}-{th}.png"
            if sid in ("id", "desktop", "bar", "wallpaper") or sid in DIMS or r[3] == "-" or (only and sid not in only) or not f.exists():
                continue
            im = Image.open(f).convert("RGB")
            b = box_of(im, base)
            if not b:
                print(f"FAIL {sid} {th}: nothing on the shot")
                bad += 1
                continue
            if th == "dark":
                dark_box[sid] = b
            elif sid in dark_box and max(abs(x - y) for x, y in zip(b, dark_box[sid], strict=True)) <= 40:
                b = dark_box[sid]
            w, h = b[2] - b[0], b[3] - b[1]
            if w > im.width * 0.9:
                if sid.startswith("terminal"):
                    a = air(im, b)
                    if a and a[0] != TERM_PAD:
                        print(f"FAIL {sid} {th}: text starts {a[0]} px from the window's edge, foot's pad is {TERM_PAD}")
                        bad += 1
                    elif a:
                        print(f"{sid} {th}: {w}x{h} at {b[0]},{b[1]} text {a[0]} px from the left edge (pad {TERM_PAD}), {a[2]} from the top")
                continue                       # (a tiled window: only the terminal's padding)
            off = (b[0] + b[2]) / 2 - im.width / 2
            a = rod_air(im, b) if sid in RODS else air(im, b)
            notes = []
            if sid not in ANCHORED and abs(off) > 1:
                notes.append(f"its middle {off:+.1f} px from the screen's")
            if a and sid not in LEFT and abs(a[0] - a[1]) > 16:     # (16: the cursor band reaches a column out on the left, screen_row's value sits a column in)
                notes.append(f"air left {a[0]} against right {a[1]}")
            if a and abs(a[2] - a[3]) > 12 and sid != "clip":   # (clip's shot is the empty history: its bottom is no content)
                notes.append(f"air top {a[2]} against bottom {a[3]}")
            if sid not in ANCHORED | RODS and (w % 2 or h % 2):   # (a panel's box has a rod's shadow row in it)
                notes.append(f"size {w}x{h} is odd, its middle falls between pixels")
            g = row_gap(im, b)
            if g is not None and g < 3:
                notes.append(f"two inked rows {g} px apart")
            cr = None if sid in FILLS else contrast(im, b)
            if cr is not None and cr < 3:
                notes.append(f"contrast {cr:.1f}:1 under 3:1")
            tc = text_contrast(im, b)
            if tc is not None and tc < 3:
                print(f"LOOK {sid} {th}: the lowest ink colour reads {tc:.1f}:1 (a fill or a faint text: look at the shot)")
            line = f"{sid} {th}: {w}x{h} at {b[0]},{b[1]} middle {off:+.1f} air L{a[0]} R{a[1]} T{a[2]} B{a[3]}" if a else f"{sid} {th}: {w}x{h} at {b[0]},{b[1]}"
            if notes:
                bad += 1
                line = "FAIL " + line + " — " + "; ".join(notes)
            print(line)
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""field-box.py — every field you type in, measured as one of its two classes (S249, 11 Dec 2026, design-system §4
Fields: "make sure overall all the boxes are consistent and intentional in design").

    python3 tools/field-box.py [--term] LOCKBOX.png [lock:]SHOT.png…

LOCKBOX is build-lock4.py's lock-box.png of the shots' mood (284 x 40: frame A round the desk, the stair a pixel in); the
mood's inks (edge2, the accent, the band) are read from configs/home/.config/fedokawaii/themes/MOOD/panel.conf, MOOD the one
whose stair the lock box has. A shot named lock:SHOT is the lock's or the login's: its box is a surface's field, frame A,
held to LOCKBOX — 40 tall, the hairline whole in its ink, the stair's 4 x 10 pixels in the stair's ink and none round them,
no fill, a caret 2 x 16 at +12. Every other shot holds wells, a field inside a surface: a 1 px edge2 line, its corners
drawn, 32 tall, no stair, no fill (the ring a pixel inside the line is the ground just outside it), a caret, if one stands
in it, 2 x 16 in the accent at +8 (on the 20 px text row, 6 px under the line); the words' ink 10 or 11 px in (10 from the
line, a letter's own bearing); its two lines on the columns of the band under it, where one is shot; a frame A box there
is a miss (a frame inside a frame). fzf's own sharp input border (edge2, 41 tall: its lines in the middle of the cells) is
named and not failed: RELEASES.md known limits. --term: a text screen (screen.sh screen_read, U+FF082 on, foot's cells).
One line a field; exit 1 on any miss, 2 when a shot holds no field at all."""
import os
import sys
from PIL import Image

STAIR = (4, 3, 2, 1)
THEMES = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "configs/home/.config/fedokawaii/themes")
WELL_H, WELL_CARET, LOCK_CARET, FZF_H = 32, 8, 12, 41


def hexrgb(h):
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def inks(stair):
    for mood in ("dark", "light"):
        conf = dict(line.strip().split("=", 1) for line in open(os.path.join(THEMES, mood, "panel.conf"))
                    if "=" in line and not line.startswith("#"))
        if hexrgb(conf["stair"]) == stair:
            return mood, {k: hexrgb(v) for k, v in conf.items() if len(v) == 6}
    sys.exit(f"field-box: no mood has the stair {'%02x%02x%02x' % stair}")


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


def boxes(im, ink, h):
    """Every rectangle of INK exactly H tall (a run of it at least H long whose two ends drop H in it and no further —
    a window's hairline, the same ink, runs on: not a field)."""
    px, (W, H) = im.load(), im.size
    found = []
    for y in range(H - h + 1):
        x = 0
        while x < W:
            if px[x, y] != ink:
                x += 1
                continue
            e = x
            while e < W and px[e, y] == ink:
                e += 1
            if e - x >= h and all(px[x, y + j] == ink and px[e - 1, y + j] == ink for j in range(h)) \
                    and (y == 0 or px[x, y - 1] != ink) and (y + h == H or px[x, y + h] != ink) \
                    and all(px[x + i, y + h - 1] == ink for i in range(e - x)):
                if not any(fx == x and fy <= y < fy + h for fx, fy, _ in found):
                    found.append((x, y, e - x))
            x = e
    return found


def edge_of(x0, y0, w, h):
    return {(x0 + i, y0) for i in range(w)} | {(x0 + i, y0 + h - 1) for i in range(w)} \
        | {(x0, y0 + j) for j in range(h)} | {(x0 + w - 1, y0 + j) for j in range(h)}


def ring_of(x0, y0, w, h):
    return edge_of(x0 + 1, y0 + 1, w - 2, h - 2)


def caret_in(px, x0, y0, w, h, ink):
    for x in range(x0 + 2, x0 + w - 3):
        col = [y for y in range(y0 + 1, y0 + h - 1) if px[x, y] == ink]
        nxt = [y for y in range(y0 + 1, y0 + h - 1) if px[x + 1, y] == ink]
        if len(col) == 16 and col == nxt and col == list(range(col[0], col[0] + 16)) \
                and not any(px[x + 2, y] == ink for y in col) and not any(px[x - 1, y] == ink for y in col):
            return x - x0, col[0] - y0
    return None


def check_lock(im, x0, y0, w, h, border, stair, term):
    px = im.load()
    bad = []
    edge = edge_of(x0, y0, w, h)
    if any(px[p] != border for p in edge):
        bad.append("hairline not whole")
    st = stair_px(x0, y0, w, h)
    if any(px[p] != (border if term else stair) for p in st):
        bad.append("stair")
    ring_st = {(x + dx, y + dy) for x, y in st for dx in (-1, 0, 1) for dy in (-1, 0, 1)} - st - edge
    if any(px[p] in (border, stair) for p in ring_st if x0 < p[0] < x0 + w - 1 and y0 < p[1] < y0 + h - 1):
        bad.append("ink round the stair")
    ground = px[x0 - 2, y0 + h // 2]
    off = [p for p in ring_of(x0, y0, w, h) - st if px[p] != ground]
    if off:
        bad.append(f"filled ({len(off)} px inside the hairline not the ground {'%02x%02x%02x' % ground})")
    caret = caret_in(px, x0, y0, w, h, border)
    if caret and caret[1] != LOCK_CARET:
        bad.append(f"caret at y +{caret[1]}, not +{LOCK_CARET}")
    return bad, f"caret {'at +%d,+%d 2 x 16' % caret if caret else 'none'}"


def check_well(im, x0, y0, w, h, ink):
    px, (W, H) = im.load(), im.size
    bad = []
    if any(px[p] != ink["edge2"] for p in edge_of(x0, y0, w, h)):
        bad.append("line not whole")
    ground = px[x0 - 2, y0 + h // 2]
    off = [p for p in ring_of(x0, y0, w, h) if px[p] != ground]
    if off:
        bad.append(f"filled ({len(off)} px inside the line not the ground {'%02x%02x%02x' % ground})")
    if any(px[p] != ground for p in stair_px(x0, y0, w, h)):
        bad.append("a stair (frame A's: the lock's box alone)")
    caret = caret_in(px, x0, y0, w, h, ink["accent"])
    if caret and caret[1] != WELL_CARET:
        bad.append(f"caret at y +{caret[1]}, not +{WELL_CARET}")
    cx = x0 + caret[0] if caret else None
    words = next((x - x0 for x in range(x0 + 2, x0 + w - 2) if x != cx and x != (cx or 0) + 1
                  and any(px[x, y] != ground for y in range(y0 + 2, y0 + h - 2))), None)
    if words is not None and words not in (10, 11) and (caret is None or words < caret[0]):
        bad.append(f"words at +{words}, not 10 in")
    if caret and words is None and caret[0] not in (10, 11):
        bad.append(f"caret at x +{caret[0]} with nothing typed, not 10 in")
    band = None
    for y in range(y0 + h, min(H, y0 + h + 40)):
        xs = [x for x in range(max(0, x0 - 20), min(W, x0 + w + 20)) if px[x, y] == ink["band"]]
        if len(xs) > w // 2:
            band = (min(xs), max(xs))
            break
    if band and band != (x0, x0 + w - 1):
        bad.append(f"band under it on x {band[0]}-{band[1]}, its lines on {x0}-{x0 + w - 1}")
    air = next((y - (y0 + h) for y in range(y0 + h, min(H, y0 + h + 60))
                if any(px[x, y] != ground for x in range(x0 + 1, x0 + w - 1))), None)
    return bad, (f"caret {'at +%d,+%d 2 x 16' % caret if caret else 'none'}, words "
                 f"{'at +%d' % words if words is not None else 'none'}, band {'%d-%d' % band if band else 'none'}, "
                 f"air under {air if air is not None else '-'}")


def main(argv):
    term = "--term" in argv
    argv = [a for a in argv if a != "--term"]
    if len(argv) < 3:
        sys.exit(__doc__)
    border, stair, h = reference(argv[1])
    mood, ink = inks(stair)
    fails = empty = 0
    for arg in argv[2:]:
        lock = arg.startswith("lock:")
        path = arg[5:] if lock else arg
        im = Image.open(path).convert("RGB")
        found = [(x, y, w, "frame A") for x, y, w in boxes(im, border, h)]
        if not lock:
            found += [(x, y, w, "well") for x, y, w in boxes(im, ink["edge2"], WELL_H)]
            found += [(x, y, w, "fzf") for x, y, w in boxes(im, ink["edge2"], FZF_H)]
        if not found:
            print(f"{path}: no field")
            empty += 1
        for x, y, w, kind in found:
            if lock:
                bad, said = check_lock(im, x, y, w, h, border, stair, term)
            elif kind == "fzf":
                bad, said = [], "fzf's own sharp border, its lines mid-cell: RELEASES.md known limits"
            elif kind == "frame A":
                bad, said = ["frame A inside a surface: a field there is a well (S249)"], ""
            else:
                bad, said = check_well(im, x, y, w, WELL_H, ink)
            fails += bool(bad)
            print(f"{path}: {kind} {x},{y} {w} x {h if kind == 'frame A' else FZF_H if kind == 'fzf' else WELL_H}, {mood}, {said}: "
                  f"{'; '.join(bad) or ('as the lock' if lock else 'a limit' if kind == 'fzf' else 'a well')}")
    sys.exit(1 if fails else 2 if empty else 0)


if __name__ == "__main__":
    main(sys.argv)

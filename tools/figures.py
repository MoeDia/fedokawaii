#!/usr/bin/env python3
"""tools/figures.py — the handbook's pictures (docs/figures/NAME.png) put together from the kit's
shots (tools/kit.sh --out DIR/dark, DIR/light): a window cut out where it differs from the shot
under it, dark beside light, the bar's three parts at twice their size.
  python3 -B tools/figures.py KITDIR NAME…   (NAME: desktop-dark desktop-light bar launcher system menus)"""
import os
import sys

from PIL import Image, ImageChops

kit, names = sys.argv[1], sys.argv[2:]
out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "docs", "figures")
GAP = 16


def shot(theme, name):
    return Image.open(os.path.join(kit, theme, name + ".png")).convert("RGB")


def cut(theme, name, under, pad=12):
    """the part of NAME that differs from UNDER (the window that opened), PAD pixels around it"""
    a, b = shot(theme, name), shot(theme, under)
    d = ImageChops.difference(a, b).convert("L").point(lambda v: 255 if v else 0)
    d = d.crop((12, 58, d.width - 12, d.height - 12))    # (the bar's clock ticks; the frame under it greys)
    # the window: the rows and columns with a long run of change (a cursor's blink is a few pixels)
    w, h = d.size
    px = d.load()
    rows = [y for y in range(h) if sum(1 for x in range(0, w, 2) if px[x, y]) > 40]
    cols = [x for x in range(w) if sum(1 for y in range(0, h, 2) if px[x, y]) > 40]
    x0, y0, x1, y1 = cols[0] + 12, rows[0] + 58, cols[-1] + 13, rows[-1] + 59
    return a.crop((max(0, x0 - pad), max(46, y0 - pad), min(a.width, x1 + pad), min(a.height, y1 + pad)))


def pair(a, b, ground):
    im = Image.new("RGB", (a.width + GAP + b.width, max(a.height, b.height)), ground)
    im.paste(a, (0, 0))
    im.paste(b, (a.width + GAP, 0))
    return im


def stack(parts, ground):
    im = Image.new("RGB", (max(p.width for p in parts), sum(p.height for p in parts) + GAP * (len(parts) - 1)), ground)
    y = 0
    for p in parts:
        im.paste(p, (0, y))
        y += p.height + GAP
    return im


def ground(theme):
    return shot(theme, "full").getpixel((960, 1000))


for n in names:
    if n in ("desktop-dark", "desktop-light"):
        im = shot(n.split("-")[1], "desktop")
    elif n == "bar":
        blocks = []
        for t in ("dark", "light"):
            b = shot(t, "desktop").crop((0, 0, 1920, 42))    # (the bar, its 2 px under it: the frame below left out)
            w, h = b.size
            bits = [b.crop((0, 0, 460, h)), b.crop((w // 2 - 160, 0, w // 2 + 160, h)), b.crop((w - 290, 0, w, h))]
            bits = [p.resize((p.width * 2, p.height * 2), Image.NEAREST) for p in bits]
            blk = Image.new("RGB", (max(p.width for p in bits), sum(p.height for p in bits)), ground(t))
            y = 0
            for p in bits:
                blk.paste(p, (0, y))
                y += p.height
            blocks.append(blk)
        im = stack(blocks, ground("dark"))
    elif n in ("launcher", "system", "menus"):
        scene = {"launcher": "launcher", "system": "system", "menus": "quick"}[n]
        im = pair(cut("dark", scene, "full"), cut("light", scene, "full"), ground("dark"))
    else:
        sys.exit(f"figures: no recipe for {n}")
    im.save(os.path.join(out, n + ".png"), optimize=True)
    print(n, im.size, os.path.getsize(os.path.join(out, n + ".png")))

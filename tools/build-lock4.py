#!/usr/bin/env python3
"""build-lock4.py — the lock's pictures, design LOCK4 (inbox S185, design/lock/weave.py and LOCK4-*.png).

The ground is one even weave (each thread one to three steps from the theme's ground, 3 px a thread, seed 2);
the box 360 x 40 at y 520 is a window's: ground, the 1 px unfocused border, the 4 px gold corners; a typed key's
flower is 5 x 5 drawn 2x in the accent. Writes lock-ground.png (the weave alone), saver-wall.png + saver-scene.txt (the screensaver: the same), lock-box.png
(the box alone, 360 x 40), lock-flower.png, lock-caret.png (2 x 14 accent bar) into --out/<mood>/.
"""
import argparse
import pathlib
import random
from PIL import Image

W, H = 1920, 1080
BOX = (780, 520, 360, 40)
FLOWER = ("..#..", "#.#.#", ".###.", "#.#.#", "..#..")
INK = {
    "dark": {"base": (18, 16, 15), "k": 1, "fill": (28, 25, 22), "border": (96, 40, 30), "gold": (226, 181, 64), "accent": (235, 83, 36)},
    "light": {"base": (241, 235, 215), "k": -1, "fill": (238, 232, 210), "border": (176, 120, 100), "gold": (170, 120, 20), "accent": (200, 64, 28)},
}


def weave(ink, seed=2, w=640, h=360):
    rs = random.Random(seed)
    row = [rs.choice((0, 0, 1, 2, 3)) * ink["k"] for _ in range(h)]
    col = [rs.choice((0, 0, 1, 2, 3)) * ink["k"] for _ in range(w)]
    im = Image.new("RGB", (w, h))
    px = im.load()
    for y in range(h):
        for x in range(w):
            a = row[y] if (x + y) % 2 == 0 else col[x]
            px[x, y] = tuple(max(0, min(255, v + a)) for v in ink["base"])
    return im.resize((W, H), Image.NEAREST)


def box(im, ink):
    x0, y0, bw, bh = BOX
    px = im.load()
    for y in range(y0, y0 + bh):
        for x in range(x0, x0 + bw):
            edge = x in (x0, x0 + bw - 1) or y in (y0, y0 + bh - 1)
            px[x, y] = ink["border"] if edge else ink["fill"]
    for n in range(4):                       # the corners: 4, 3, 2, 1 gold pixels, one in from the border
        for i in range(4 - n):
            for cx, sx in ((x0 + 2, 1), (x0 + bw - 3, -1)):
                for cy, sy in ((y0 + 2, 1), (y0 + bh - 3, -1)):
                    px[cx + sx * i, cy + sy * n] = ink["gold"]


def build(d, mood):
    ink = INK[mood]
    ground = weave(ink)
    ground.save(d / "lock-ground.png", optimize=True)
    scene = ground.copy()
    box(scene, ink)
    bx, by, bw, bh = BOX                     # the box alone (shaken over the ground): a cut of the scene
    scene.crop((bx, by, bx + bw, by + bh)).save(d / "lock-box.png", optimize=True)
    fl = Image.new("RGBA", (10, 10))
    for y, r in enumerate(FLOWER):
        for x, c in enumerate(r):
            if c == "#":
                for dy in (0, 1):
                    for dx in (0, 1):
                        fl.putpixel((2 * x + dx, 2 * y + dy), ink["accent"] + (255,))
    fl.save(d / "lock-flower.png", optimize=True)
    Image.new("RGBA", (2, 14), ink["accent"] + (255,)).save(d / "lock-caret.png", optimize=True)
    ground.save(d / "saver-wall.png", optimize=True)   # the screensaver: the ground alone, a key brings the box
    (d / "saver-scene.txt").write_text(
        "# saver-scene.txt — for kawa-saver: tools/build-lock4.py wrote it (LOCK4: the ground alone); in the screen's pixels.\n"
        "size 1920 1080\nwall saver-wall.png   # the lock's ground\nplain   # nothing but it\n")


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description="the lock's pictures, LOCK4")
    ap.add_argument("--out", type=pathlib.Path, required=True)
    a = ap.parse_args()
    for m in INK:
        (a.out / m).mkdir(parents=True, exist_ok=True)
        build(a.out / m, m)

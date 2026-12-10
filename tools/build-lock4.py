#!/usr/bin/env python3
"""build-lock4.py — the lock's pictures, design LOCK4 (inbox S185, design/lock/LOCK4-*.png).

The ground is the desk's one solid colour (S206.1: DESK in tools/build-themes.py, the wallpaper's default too;
the weave it replaced went into the wallpaper pack, tools/kanji.py); the box 360 x 40 at y 520 is a window's, as the bar's: the theme's ground, the focused hairline (the accent) and the stair in `yellow` (S221); a typed key's
mark is a 10 x 10 square in the ink, the newest in the accent (S188). Writes lock-ground.png (the ground alone), saver-wall.png + saver-scene.txt (the screensaver: the same), lock-box.png
(the box alone, 360 x 40), lock-flower.png (the ink square), lock-flower-new.png (the accent one), lock-caret.png (2 x 14 accent bar) into --out/<mood>/.
"""
import argparse
import importlib.util
import pathlib
import re
import sys
from PIL import Image

sys.dont_write_bytecode = True
_spec = importlib.util.spec_from_file_location("themes", pathlib.Path(__file__).with_name("build-themes.py"))
_themes = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(_themes)

W, H = 1920, 1080
BOX = (780, 520, 360, 40)
THEMES = pathlib.Path(__file__).resolve().parent.parent / "configs/home/.config/fedokawaii/themes"


def inks(mood):
    """the theme's own tokens (waybar.css, what the bar's box is drawn with), never a number of its own; the box's hairline
    the accent: it holds the keys, as a focused window's (S232, 10 Dec 2026: one frame, one set of colours per state)"""
    css = (THEMES / mood / "waybar.css").read_text()
    tok = {k: tuple(bytes.fromhex(v)) for k, v in re.findall(r"@define-color (\w+) +#([0-9a-f]{6});", css)}
    return {"fill": tok["ground"], "border": tok["accent"], "stair": tok["yellow"], "accent": tok["accent"], "ink": tok["text"]}


def solid(mood):
    """the desk's colour, every pixel (S206.1)"""
    return Image.new("RGB", (W, H), tuple(bytes.fromhex(_themes.DESK[mood])))


def box(im, ink):
    x0, y0, bw, bh = BOX
    px = im.load()
    for y in range(y0, y0 + bh):
        for x in range(x0, x0 + bw):
            edge = x in (x0, x0 + bw - 1) or y in (y0, y0 + bh - 1)
            px[x, y] = ink["border"] if edge else ink["fill"]
    for n in range(4):                       # the corners: the stair, 4, 3, 2, 1 pixels in `yellow`, one in from the border (S221)
        for i in range(4 - n):
            for cx, sx in ((x0 + 2, 1), (x0 + bw - 3, -1)):
                for cy, sy in ((y0 + 2, 1), (y0 + bh - 3, -1)):
                    px[cx + sx * i, cy + sy * n] = ink["stair"]


def build(d, mood):
    ink = inks(mood)
    ground = solid(mood)
    ground.save(d / "lock-ground.png", optimize=True)
    scene = ground.copy()
    box(scene, ink)
    bx, by, bw, bh = BOX                     # the box alone (shaken over the ground): a cut of the scene
    scene.crop((bx, by, bx + bw, by + bh)).save(d / "lock-box.png", optimize=True)
    Image.new("RGBA", (10, 10), ink["ink"] + (255,)).save(d / "lock-flower.png", optimize=True)
    Image.new("RGBA", (10, 10), ink["accent"] + (255,)).save(d / "lock-flower-new.png", optimize=True)
    Image.new("RGBA", (2, 14), ink["accent"] + (255,)).save(d / "lock-caret.png", optimize=True)
    ground.save(d / "saver-wall.png", optimize=True)   # the screensaver: the ground alone, a key brings the box
    (d / "saver-scene.txt").write_text(
        "# saver-scene.txt — for kawa-saver: tools/build-lock4.py wrote it (LOCK4: the ground alone); in the screen's pixels.\n"
        "size 1920 1080\nwall saver-wall.png   # the lock's ground: the desk's solid colour (S206.1)\nplain   # nothing but it\n")


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description="the lock's pictures, LOCK4")
    ap.add_argument("--out", type=pathlib.Path, required=True)
    a = ap.parse_args()
    for m in _themes.DESK:
        (a.out / m).mkdir(parents=True, exist_ok=True)
        build(a.out / m, m)

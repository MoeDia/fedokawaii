#!/usr/bin/env python3
"""build-lock4.py — the lock's pictures (design LOCK4, then the owner's card: S238, S239, S241.1, 10 Dec 2026).

The ground is the desk's one solid colour (S206.1: DESK in tools/build-themes.py, the wallpaper's default too). On it his
card (tools/card/gem.py: configs/home/.local/share/fedokawaii/card/back.png and face.png, 71 and 70 x 101 art px), drawn
4 screen px per art px, centred, its top at y 230 — its own drawn border and rounded corners, no frame round it (the
design system's one exception, §9). The box 32 px under it, the back's width (284) and 40 high: frame A (S232) with no fill
of its own (S236: the desk shows through), its hairline the accent (it holds the keys), the stair in `yellow`. A typed
key's mark is an 8 px round dot in the accent, 16 px apart, the row centred, then the caret (2 x 16, the accent). Writes
lock-ground.png (the ground alone), saver-wall.png + saver-scene.txt (the screensaver: the same), lock-box.png (the box
alone, 284 x 40, the desk inside it), lock-dot.png, lock-caret.png, lock-card-back.png and lock-card-face.png (his art, as
it is), in light also lock-card-rim.png (1 x 1: the hairline the lock draws round the card, S245.1) into --out/<mood>/.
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
CARD_DIR = pathlib.Path(__file__).resolve().parent.parent / "configs/home/.local/share/fedokawaii/card"
CARD_S, CARD_TOP, CARD_H, BOX_GAP = 4, 230, 101 * 4, 32
BOX = ((W - 284) // 2, CARD_TOP + CARD_H + BOX_GAP, 284, 40)       # 818, 666: under the card, the back's width
DOT = ["..####..", ".######.", "########", "########", "########", "########", ".######.", "..####.."]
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
            if edge:
                px[x, y] = ink["border"]          # (inside: the desk, no fill of its own — S236)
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
    dot = Image.new("RGBA", (8, 8), (0, 0, 0, 0))
    for y, row in enumerate(DOT):
        for x, c in enumerate(row):
            if c == "#":
                dot.putpixel((x, y), ink["accent"] + (255,))
    dot.save(d / "lock-dot.png", optimize=True)
    Image.new("RGBA", (2, 16), ink["accent"] + (255,)).save(d / "lock-caret.png", optimize=True)
    for side in ("back", "face"):              # his card, as it is: the same in both moods
        Image.open(CARD_DIR / f"{side}.png").save(d / f"lock-card-{side}.png", optimize=True)
    rim = d / "lock-card-rim.png"            # light only: the card's cream rim is lost on the light desk (S245.1); its hairline is the windows' (RULE)
    rim.unlink(missing_ok=True)
    if mood == "light":
        Image.new("RGB", (1, 1), tuple(bytes.fromhex(_themes.RULE[mood]))).save(rim)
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

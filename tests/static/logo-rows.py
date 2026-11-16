#!/usr/bin/env python3
"""tests/static/logo-rows.py — every logo asset against the owner's rows (the chick penguin: S159.3, 16 Nov
2026, design v8's grid), pixel for pixel: art/logo.txt, the icon set (PNG + SVG, dark and light), the boot
splash (plymouth, plain and sealed), the boot menu's XPM and the installer crest. The rows are copied here by
hand on purpose: a wrong art/logo.txt must fail too. On the dark theme a keyline one cell wide goes round the
figure (the 8 cells about each of its own): worked out here again, not read from the builder. Prints one line
per asset; exit 1 on any difference."""
import importlib.util
import pathlib
import re
import sys

from PIL import Image

sys.dont_write_bytecode = True
ROOT = pathlib.Path(sys.argv[1])
FIGURE = [  # owner, S159.3 (16 Nov 2026): '#' body, 'e' eye, 'o' beak and feet, 'w' belly
    ".#####.",
    "#######",
    "#e###e#",
    "##ooo##",
    "#wwwww#",
    "#wwwww#",
    "#wwwww#",
    ".o...o.",
]
INK = {"dark": {"#": (17, 19, 20), "e": (231, 207, 161), "w": (231, 207, 161), "o": (235, 83, 36), "k": (231, 207, 161)},
       "light": {"#": (18, 38, 37), "e": (255, 251, 232), "w": (255, 251, 232), "o": (200, 64, 28)}}


def keylined(rows):
    g = ["." * (len(rows[0]) + 2)] + ["." + r + "." for r in rows] + ["." * (len(rows[0]) + 2)]
    out = []
    for y, r in enumerate(g):
        line = ""
        for x, c in enumerate(r):
            near = any(0 <= y + dy < len(g) and 0 <= x + dx < len(r) and g[y + dy][x + dx] != "."
                       for dy in (-1, 0, 1) for dx in (-1, 0, 1))
            line += "k" if c == "." and near else c
        out.append(line)
    return out


ROWS_OF = {"dark": keylined(FIGURE), "light": FIGURE}
bad = 0


def say(ok, name, why=""):
    global bad
    bad += not ok
    print(("ok  " if ok else "BAD ") + name + ("" if ok else ": " + why))


def check(name, im, want, rows):
    """im: RGBA; rows: the cells its ink's box must hold; want(c) -> the RGBA every pixel of a cell with c
    must have (None: transparent)."""
    im = im.convert("RGBA")
    box = im.getchannel("A").getbbox()
    if box is None:
        return say(False, name, "empty")
    cols = [x for r in rows for x, c in enumerate(r) if want(c) is not None]
    lines = [y for y, r in enumerate(rows) if any(want(c) is not None for c in r)]
    x0, x1, y0, y1 = min(cols), max(cols) + 1, min(lines), max(lines) + 1
    w, h = box[2] - box[0], box[3] - box[1]
    k = w // (x1 - x0)
    if k < 1 or w != k * (x1 - x0) or h != k * (y1 - y0):
        return say(False, name, f"ink {w}x{h} is not {x1 - x0}x{y1 - y0} at a whole scale")
    px = im.load()
    for r in range(y0, y1):
        for c in range(x0, x1):
            exp = want(rows[r][c])
            for y in range(box[1] + (r - y0) * k, box[1] + (r - y0 + 1) * k):
                for x in range(box[0] + (c - x0) * k, box[0] + (c - x0 + 1) * k):
                    got = px[x, y]
                    if (got[3] != 0) if exp is None else (got != exp + (255,)):
                        return say(False, name, f"cell {c},{r} '{rows[r][c]}' at x{x} y{y} is {got}")
    say(True, f"{name} (x{k})")


def inks(theme, seal=True):
    t = INK[theme]
    return lambda ch: None if ch == "." else t["w" if ch == "o" and not seal else ch]


file_rows = [ln for ln in (ROOT / "art/logo.txt").read_text().splitlines() if ln and not ln.startswith("# ")]
say(file_rows == FIGURE, "art/logo.txt", "differs from the S159.3 rows")
for t in ("dark", "light"):
    d = ROOT / f"configs/home/.local/share/fedokawaii/{t}/logo"
    for n in (16, 32, 48, 64, 128, 256):
        check(f"{t}/logo/fedokawaii-{n}.png", Image.open(d / f"fedokawaii-{n}.png"), inks(t), ROWS_OF[t])
    svg = Image.new("RGBA", (9, 10), (0, 0, 0, 0))
    for x, y, w, h, col in re.findall(r'<rect x="(\d+)" y="(\d+)" width="(\d+)" height="(\d+)" fill="#(\w{6})"/>',
                                      (d / "fedokawaii.svg").read_text()):
        rgb = tuple(int(col[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
        svg.paste(rgb, (int(x), int(y), int(x) + int(w), int(y) + int(h)))
    check(f"{t}/logo/fedokawaii.svg", svg, inks(t), ROWS_OF[t])
DARK = ROWS_OF["dark"]
ply = ROOT / "configs/setup/plymouth/sumi"
check("plymouth logo.png (the beak and feet not yet in the accent)", Image.open(ply / "logo.png"), inks("dark", seal=False), DARK)
check("plymouth logo-sealed.png", Image.open(ply / "logo-sealed.png"), inks("dark"), DARK)
strs = re.findall(r'"([^"]*)"', (ROOT / "art/grub/logo.xpm").read_text())
xw, xh, xn, _ = map(int, strs[0].split())
pal = {ln[0]: ln.split()[-1] for ln in strs[1:1 + xn]}
xpm = Image.new("RGBA", (xw, xh), (0, 0, 0, 0))
for y, ln in enumerate(strs[1 + xn:1 + xn + xh]):
    for x, ch in enumerate(ln):
        if pal[ch] != "None":
            xpm.putpixel((x, y), tuple(int(pal[ch][i:i + 2], 16) for i in (1, 3, 5)) + (255,))
check("art/grub/logo.xpm", xpm, inks("dark"), DARK)
# the installer crest: 1-bit tiles — the keyline, the eyes and the belly in one picture, the beak and the feet
# in another, the body the ground
spec = importlib.util.spec_from_file_location("isoart", ROOT / "tools/build-iso-art.py")
iso = importlib.util.module_from_spec(spec)
spec.loader.exec_module(iso)
ink, seal = iso.crest()
on = (255, 255, 255)
crest = Image.new("RGBA", ink.size, (0, 0, 0, 0))
crest.paste(on + (255,), mask=ink.convert("L"))
crest.paste((255, 0, 0, 255), mask=seal.convert("L"))
check("installer crest", crest, lambda ch: {"k": on, "e": on, "w": on, "o": (255, 0, 0)}.get(ch), DARK)
sys.exit(1 if bad else 0)

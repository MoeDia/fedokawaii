#!/usr/bin/env python3
"""tests/static/logo-rows.py — every logo asset against the owner's rows (S109.1, written out again in S110.1),
pixel for pixel: art/logo.txt, the icon set (PNG + SVG, dark and light), the boot splash (plymouth, plain and
sealed), the boot menu's XPM and the installer crest. The rows are copied here by hand on purpose: a wrong
art/logo.txt must fail too. Prints one line per asset; exit 1 on any difference."""
import importlib.util
import pathlib
import re
import sys

from PIL import Image

sys.dont_write_bytecode = True
ROOT = pathlib.Path(sys.argv[1])
ROWS = [  # owner, S109.1 (12 Nov 2026), the "polished" side of ref/logo-1-polished.png
    ".###########...",
    ".#..........#..",
    ".#.wwwwwwwww.#.",
    ".#.w##www##w.#.",
    ".#.w##www##w.#.",
    ".#.wwwwrwwww.#.",
    ".#.wwwwwwwww.#.",
    ".#...........#.",
    ".#.#########.#.",
    ".#.#.#.#.#.#.#.",
    ".#############.",
]
INK = {"dark": {"#": (231, 207, 161), "w": (44, 42, 38), "r": (235, 83, 36)},
       "light": {"#": (18, 38, 37), "w": (255, 251, 232), "r": (200, 64, 28)}}
X0, X1 = 1, 14            # the inked columns: the grid's outer columns are empty
bad = 0


def say(ok, name, why=""):
    global bad
    bad += not ok
    print(("ok  " if ok else "BAD ") + name + ("" if ok else ": " + why))


def check(name, im, want):
    """im: RGBA; want(c) -> the RGBA every pixel of a cell with c must have (None: transparent)."""
    im = im.convert("RGBA")
    box = im.getchannel("A").getbbox()
    if box is None:
        return say(False, name, "empty")
    w, h = box[2] - box[0], box[3] - box[1]
    k = w // (X1 - X0)
    if k < 1 or w != k * (X1 - X0) or h != k * len(ROWS):
        return say(False, name, f"ink {w}x{h} is not 13x11 at a whole scale")
    px = im.load()
    for r, row in enumerate(ROWS):
        for c in range(X0, X1):
            exp = want(row[c])
            for y in range(box[1] + r * k, box[1] + (r + 1) * k):
                for x in range(box[0] + (c - X0) * k, box[0] + (c - X0 + 1) * k):
                    got = px[x, y]
                    if (got[3] != 0) if exp is None else (got != exp + (255,)):
                        return say(False, name, f"cell {c},{r} '{row[c]}' at x{x} y{y} is {got}")
    say(True, f"{name} (x{k})")


def inks(theme, seal=True):
    t = INK[theme]
    return lambda ch: None if ch == "." else t["w" if ch == "r" and not seal else ch]


file_rows = [ln for ln in (ROOT / "art/logo.txt").read_text().splitlines() if ln and not ln.startswith("#")]
say(file_rows == ROWS, "art/logo.txt", "differs from the S109.1 rows")
for t in ("dark", "light"):
    d = ROOT / f"configs/home/.local/share/fedokawaii/{t}/logo"
    for n in (16, 32, 48, 64, 128, 256):
        check(f"{t}/logo/fedokawaii-{n}.png", Image.open(d / f"fedokawaii-{n}.png"), inks(t))
    svg = Image.new("RGBA", (15, 11), (0, 0, 0, 0))
    for x, y, w, h, col in re.findall(r'<rect x="(\d+)" y="(\d+)" width="(\d+)" height="(\d+)" fill="#(\w{6})"/>',
                                      (d / "fedokawaii.svg").read_text()):
        rgb = tuple(int(col[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
        svg.paste(rgb, (int(x), int(y), int(x) + int(w), int(y) + int(h)))
    check(f"{t}/logo/fedokawaii.svg", svg, inks(t))
ply = ROOT / "configs/setup/plymouth/sumi"
check("plymouth logo.png (seal not yet stamped)", Image.open(ply / "logo.png"), inks("dark", seal=False))
check("plymouth logo-sealed.png", Image.open(ply / "logo-sealed.png"), inks("dark"))
strs = re.findall(r'"([^"]*)"', (ROOT / "art/grub/logo.xpm").read_text())
xw, xh, xn, _ = map(int, strs[0].split())
pal = {ln[0]: ln.split()[-1] for ln in strs[1:1 + xn]}
xpm = Image.new("RGBA", (xw, xh), (0, 0, 0, 0))
for y, ln in enumerate(strs[1 + xn:1 + xn + xh]):
    for x, ch in enumerate(ln):
        if pal[ch] != "None":
            xpm.putpixel((x, y), tuple(int(pal[ch][i:i + 2], 16) for i in (1, 3, 5)) + (255,))
check("art/grub/logo.xpm", xpm, inks("dark"))
# the installer crest: 1-bit tiles, the frame in one picture, the seal in another, the label the ground
spec = importlib.util.spec_from_file_location("isoart", ROOT / "tools/build-iso-art.py")
iso = importlib.util.module_from_spec(spec)
spec.loader.exec_module(iso)
ink, seal = iso.crest()
on = (255, 255, 255)
crest = Image.new("RGBA", ink.size, (0, 0, 0, 0))
crest.paste(on + (255,), mask=ink.convert("L"))
crest.paste((255, 0, 0, 255), mask=seal.convert("L"))
check("installer crest", crest, lambda ch: {"#": on, "r": (255, 0, 0)}.get(ch))
sys.exit(1 if bad else 0)

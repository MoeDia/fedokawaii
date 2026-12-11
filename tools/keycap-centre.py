#!/usr/bin/env python3 -I
"""tools/keycap-centre.py — every keycap's ink centred in its frame, measured (S246.2).

  python3 -I tools/keycap-centre.py --corpus          the tiles the writers make for every key the desktop names, drawn
                                                      from the keycap cells of tools/build-icons.py, measured
  python3 -I tools/keycap-centre.py PNG [PNG …]       every keycap found in a screenshot (1x), measured
  python3 -I tools/keycap-centre.py --self            the finder on a tile drawn here (so a miss would be seen)

A keycap is a frame of 16 rows (§4 Keycap: its top row, 14 rows of wall with the corner pixels out, its bottom row) with a lip
row under it, one ink; its sign is the ink inside. Left and right of that ink are equal, or the right has one more
pixel; above and below the same, the spare below: the ink up and to the left in every keycap. Anything else is a miss
and the exit status is 1."""
import importlib.util
import pathlib
import subprocess
import sys

from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parent.parent


def load(name, rel):
    spec = importlib.util.spec_from_file_location(name, ROOT / rel)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def measure(px, w, h, ink):
    """every keycap of ink `ink` in the picture (px[x, y] == ink): (x, y, width, left, right, top, bottom)"""
    found = []
    seen = set()
    for y in range(h - 16):
        x = 0
        while x < w:
            if px[x, y] != ink:
                x += 1
                continue
            x1 = x
            while x1 + 1 < w and px[x1 + 1, y] == ink:
                x1 += 1
            run = x1 - x + 1
            if run >= 8:
                x0, wd = x - 1, run + 2                       # (the corner pixels are out: the walls stand a column beyond)
                top = y
                if x0 >= 0 and x0 + wd <= w and (x0, top) not in seen \
                   and all(px[i, top + 15] == ink and px[i, top + 16] == ink for i in range(x, x1 + 1)) \
                   and px[x0, top] != ink and px[x0 + wd - 1, top] != ink and px[x0, top + 15] != ink \
                   and px[x0 + wd - 1, top + 15] != ink \
                   and all(px[x0, j] == ink and px[x0 + wd - 1, j] == ink for j in range(top + 1, top + 15)) \
                   and (top == 0 or px[x, top - 1] != ink):
                    seen.add((x0, top))
                    pts = [(i, j) for j in range(top + 1, top + 15) for i in range(x0 + 1, x0 + wd - 1) if px[i, j] == ink]
                    if pts:
                        xs, ys = [p[0] for p in pts], [p[1] for p in pts]
                        found.append((x0, top, wd, min(xs) - (x0 + 1), (x0 + wd - 2) - max(xs),
                                      min(ys) - (top + 1), (top + 14) - max(ys)))
            x = x1 + 1
    return found


def ok(m):
    _, _, _, left, right, top, bottom = m
    return right - left in (0, 1) and bottom - top in (0, 1)


def inks(img):
    """the colours a keycap could be drawn in: those of at least 8 px runs (every colour used by ≥ 40 pixels, rough and quick)"""
    return [c for n, c in img.getcolors(1 << 20) if n >= 40]


def check_png(path):
    img = Image.open(path).convert("RGB")
    px, (w, h) = img.load(), img.size
    bad = total = 0
    for ink in inks(img):
        for m in measure(px, w, h, ink):
            total += 1
            if not ok(m):
                bad += 1
                print(f"MISS {path} at {m[0]},{m[1]} (width {m[2]}): air left {m[3]} right {m[4]}, above {m[5]} below {m[6]}")
    return total, bad


def tile_image(string, cells):
    """a tile's string of cells as 1x pixels (ink 1), from the icon cells' own rows"""
    by_code = {c["code"]: c["rows"] for c in cells}
    img = Image.new("1", (10 * len(string), 22), 0)
    for k, ch in enumerate(string):
        for y, row in enumerate(by_code[ord(ch)]):
            for x, v in enumerate(row):
                if v == "#":
                    img.putpixel((k * 10 + x, y), 1)
    return img


LABELS = ("enter esc tab space print backspace delete home end up down left right ctrl alt super shift fn mute volume play "
          "pgup pgdn ins caps ctrl+c ctrl+q ctrl+l ctrl+z ctrl+alt+r ctrl+shift+tab alt+left alt+1 shift+tab shift+enter "
          "super+q super+n super+/ super+shift+n super+shift+print super+shift+return super+ctrl+shift+q super+space "
          "super+escape super+w super+u super+tab f1 f5 f11 a b c d e f g h i j k l m n o p q r s t u v w x y z 0 1 2 9 / . , - = [ ] "
          "` ; ' \\\\ + ? ! # $ % ^ & * ( ) _ ~ < > : \" | { } @").split()


def corpus():
    bi = load("bi", "tools/build-icons.py")
    cells = bi.key_cells() + [{"code": ic["cp"], "rows": ic["rows"]} for ic in bi.parse(bi.SRC.read_text())
                              if ic["name"] in ("key-left", "key-right")]     # (the plain ends, U+FF001 and U+FF002: icons.txt's own)
    kt = load("keytile", "configs/home/.local/lib/fedokawaii/keytile.py")
    table = kt.load(ROOT / "configs/home/.config/fedokawaii/keytile.tsv")
    bad = total = 0
    for label in LABELS:
        if label == "\\\\":
            label = "\\"
        parts = label.split("+") if label != "+" else ["+"]
        cells_of = []
        for n, k in enumerate(parts):
            if n:
                cells_of.append(ord("+"))
            cells_of += [27] if k == "super" and len(parts) > 1 else [28] if k == "shift" and len(parts) > 1 else [ord(c) for c in k]
        s = kt.tile(cells_of, table)
        img = tile_image(s, cells)
        px = img.load()
        found = measure(px, img.width, img.height, 1)
        total += 1
        if len(found) != 1 or not ok(found[0]):
            bad += 1
            print(f"MISS {label!r}: {found}")
        # (the bash writer, screen.sh's screen_tile, makes the same string)
        out = subprocess.run(["bash", "-c", f'. "{ROOT}/configs/home/.config/fedokawaii/screen.sh"; INK_MUTED= INK_OFF= '
                              f'KAWA_KEYTILE="{ROOT}/configs/home/.config/fedokawaii/keytile.tsv" screen_tile "$1"', "x",
                              "+".join(parts)], capture_output=True, text=True)
        if out.returncode == 0 and "super" not in label and "shift" not in label and out.stdout != s:
            bad += 1
            print(f"MISS {label!r}: screen.sh and keytile.py differ: {out.stdout!r} {s!r}")
        elif out.returncode != 0:
            bad += 1
            print(f"MISS {label!r}: screen_tile failed: {out.stderr.strip()[:200]}")
    return total, bad


def main():
    args = sys.argv[1:]
    if not args:
        sys.exit(__doc__)
    if args == ["--corpus"]:
        total, bad = corpus()
    elif args == ["--self"]:
        img = Image.new("1", (40, 22), 0)
        for x in range(1, 39):
            for y in (2, 17, 18):
                img.putpixel((x, y), 1)
        for y in range(3, 17):
            img.putpixel((0, y), 1)
            img.putpixel((39, y), 1)
        for x in range(10, 16):
            for y in range(6, 14):
                img.putpixel((x, y), 1)
        found = measure(img.load(), 40, 22, 1)
        print(found)
        total, bad = 1, 0 if found and not ok(found[0]) else 1       # (drawn off centre: the finder must see it as a miss)
    else:
        total = bad = 0
        for p in args:
            t, b = check_png(p)
            total, bad = total + t, bad + b
    print(f"keycap-centre: {total} keycaps, {bad} miss(es)")
    sys.exit(1 if bad else 0)


main()

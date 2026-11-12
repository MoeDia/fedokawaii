#!/usr/bin/env python3
"""tools/build-logo.py — the fedokawaii logo (art/logo.txt) as an icon set, both themes.

    python3 tools/build-logo.py [OUTROOT]      default: configs/home/.local/share/fedokawaii

Writes OUTROOT/{dark,light}/logo/fedokawaii-{16,32,48,64,128,256}.png and fedokawaii.svg, and
art/grub/logo.xpm (the boot menu's, always ink-dark: dark inks, cut to the ink; theme.sh enlarges it).
Whole-number scale, nearest-neighbour, transparent ground (owner, S109.1). In an N px square the
ink (13 × 11 cells: the grid's outer columns are empty) takes the largest scale that leaves at least
an eighth of N free; an odd pixel left over goes left (the notch lightens the top right) and below
(the teeth weigh the bottom). The SVG is one rect per run of cells, crispEdges, on the 15 × 11 grid.
Needs: Pillow. Nothing reads the clock: the same grid gives the same bytes.
"""
import pathlib
import sys

from PIL import Image

sys.dont_write_bytecode = True
ROOT = pathlib.Path(__file__).resolve().parent.parent
SIZES = (16, 32, 48, 64, 128, 256)
# owner, S109.1: '#' the theme's ink, 'w' the label, 'r' red
INK = {
    "dark": {"#": "e7cfa1", "w": "2c2a26", "r": "eb5324"},
    "light": {"#": "122625", "w": "fffbe8", "r": "c8401c"},
}


def grid():
    rows = [ln for ln in (ROOT / "art/logo.txt").read_text().splitlines() if ln and not ln.startswith("#")]
    assert len(rows) == 11 and all(len(r) == 15 for r in rows), "art/logo.txt: 15 × 11"
    assert set("".join(rows)) <= set(".#wr"), "art/logo.txt: only . # w r"
    return rows


def bbox(rows):
    cells = [(x, y) for y, r in enumerate(rows) for x, c in enumerate(r) if c != "."]
    xs, ys = [x for x, _ in cells], [y for _, y in cells]
    return min(xs), min(ys), max(xs) + 1, max(ys) + 1


def png(rows, theme, n):
    x0, y0, x1, y1 = bbox(rows)
    w, h = x1 - x0, y1 - y0
    s = max(1, (n - n // 8) // max(w, h))
    ox, oy = (n - w * s + 1) // 2, (n - h * s) // 2
    im = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    for y in range(y0, y1):
        for x in range(x0, x1):
            c = rows[y][x]
            if c == ".":
                continue
            rgb = tuple(int(INK[theme][c][i:i + 2], 16) for i in (0, 2, 4))
            px, py = ox + (x - x0) * s, oy + (y - y0) * s
            im.paste(rgb + (255,), (px, py, px + s, py + s))
    return im


def svg(rows, theme):
    out = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 15 11" width="150" height="110" '
           'shape-rendering="crispEdges">']
    for y, r in enumerate(rows):
        x = 0
        while x < 15:
            c = r[x]
            e = x
            while e < 15 and r[e] == c:
                e += 1
            if c != ".":
                out.append(f'<rect x="{x}" y="{y}" width="{e - x}" height="1" fill="#{INK[theme][c]}"/>')
            x = e
    return "\n".join(out + ["</svg>", ""])


def xpm(rows):
    x0, y0, x1, y1 = bbox(rows)
    keys = {".": ".", "#": "k", "w": "w", "r": "r"}
    out = ["/* XPM */", "/* the fedokawaii logo above the boot menu: tools/build-logo.py from art/logo.txt, dark inks.",
           "   theme.sh enlarges it by a whole number into /boot/grub2/themes/sumi/logo.png */",
           "static char *logo[] = {", f'"{x1 - x0} {y1 - y0} 4 1",', '". c None",']
    out += [f'"{keys[c]} c #{INK["dark"][c]}",' for c in "#wr"]
    out += [f'"{"".join(keys[c] for c in r[x0:x1])}",' for r in rows[y0:y1]]
    out[-1] = out[-1].rstrip(",")
    return "\n".join(out + ["};", ""])


def main():
    root = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "configs/home/.local/share/fedokawaii"
    rows = grid()
    for theme in INK:
        d = root / theme / "logo"
        d.mkdir(parents=True, exist_ok=True)
        for n in SIZES:
            png(rows, theme, n).save(d / f"fedokawaii-{n}.png", optimize=True)
        (d / "fedokawaii.svg").write_text(svg(rows, theme))
        print(d)
    if len(sys.argv) <= 1:
        (ROOT / "art/grub/logo.xpm").write_text(xpm(rows))
    else:
        (root / "logo.xpm").write_text(xpm(rows))


if __name__ == "__main__":
    main()

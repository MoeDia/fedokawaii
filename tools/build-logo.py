#!/usr/bin/env python3
"""tools/build-logo.py — the fedokawaii logo (art/logo.txt: the chick penguin) as an icon set, both themes.

    python3 tools/build-logo.py [OUTROOT]      default: configs/home/.local/share/fedokawaii

Writes OUTROOT/{dark,light}/logo/fedokawaii-{16,32,48,64,128,256}.png and fedokawaii.svg, and
art/grub/logo.xpm (the boot menu's, always ink-dark: dark inks; theme.sh enlarges it).
Whole-number scale, nearest-neighbour, transparent ground. The figure is 7 × 8 cells; on the dark theme a
keyline of the light, one cell wide, goes round it (9 × 10), and both themes are laid out on those 9 × 10
so the figure stands in the same place in each. In an N px square it takes the largest scale that leaves
at least an eighth of N free; an odd pixel left over goes left and below. The SVG is one rect per run of
cells, crispEdges, on the 9 × 10 grid.
Needs: Pillow. Nothing reads the clock: the same grid gives the same bytes.
"""
import pathlib
import sys

from PIL import Image

sys.dont_write_bytecode = True
ROOT = pathlib.Path(__file__).resolve().parent.parent
SIZES = (16, 32, 48, 64, 128, 256)
W, H = 7, 8
# owner, S159.3: '#' the body, 'e' the eye, 'w' the belly, 'o' the beak and feet; 'k' the keyline (dark only)
INK = {
    "dark": {"#": "111314", "e": "e7cfa1", "w": "e7cfa1", "o": "eb5324", "k": "e7cfa1"},
    "light": {"#": "122625", "e": "fffbe8", "w": "fffbe8", "o": "c8401c"},
}


def grid(theme="light"):
    """art/logo.txt's rows with a cell of air all round (9 × 10); on the dark theme that air's cells beside
    the figure (its 8 neighbours) are the keyline"""
    rows = [ln for ln in (ROOT / "art/logo.txt").read_text().splitlines() if ln and not ln.startswith("# ")]   # (a comment: "# …")
    assert len(rows) == H and all(len(r) == W for r in rows), f"art/logo.txt: {W} × {H}"
    assert set("".join(rows)) <= set(".#ewo"), "art/logo.txt: only . # e w o"
    g = [list("." * (W + 2))] + [list("." + r + ".") for r in rows] + [list("." * (W + 2))]
    if "k" in INK[theme]:
        ink = {(x, y) for y, r in enumerate(g) for x, c in enumerate(r) if c != "."}
        for y, r in enumerate(g):
            for x in range(len(r)):
                if (x, y) not in ink and any((x + dx, y + dy) in ink for dx in (-1, 0, 1) for dy in (-1, 0, 1)):
                    r[x] = "k"
    return ["".join(r) for r in g]


def png(rows, theme, n):
    x0, y0, x1, y1 = 0, 0, W + 2, H + 2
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
    out = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W + 2} {H + 2}" width="{(W + 2) * 10}" height="{(H + 2) * 10}" '
           'shape-rendering="crispEdges">']
    for y, r in enumerate(rows):
        x = 0
        while x < len(r):
            c = r[x]
            e = x
            while e < len(r) and r[e] == c:
                e += 1
            if c != ".":
                out.append(f'<rect x="{x}" y="{y}" width="{e - x}" height="1" fill="#{INK[theme][c]}"/>')
            x = e
    return "\n".join(out + ["</svg>", ""])


def xpm(rows):
    keys = {".": ".", "#": "b", "e": "e", "w": "w", "o": "o", "k": "k"}
    out = ["/* XPM */", "/* the fedokawaii logo above the boot menu: tools/build-logo.py from art/logo.txt, dark inks.",
           "   theme.sh enlarges it by a whole number into /boot/grub2/themes/sumi/logo.png */",
           "static char *logo[] = {", f'"{len(rows[0])} {len(rows)} 6 1",', '". c None",']
    out += [f'"{keys[c]} c #{INK["dark"][c]}",' for c in "#ewok"]
    out += [f'"{"".join(keys[c] for c in r)}",' for r in rows]
    out[-1] = out[-1].rstrip(",")
    return "\n".join(out + ["};", ""])


def main():
    root = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "configs/home/.local/share/fedokawaii"
    for theme in INK:
        rows = grid(theme)
        d = root / theme / "logo"
        d.mkdir(parents=True, exist_ok=True)
        for n in SIZES:
            png(rows, theme, n).save(d / f"fedokawaii-{n}.png", optimize=True)
        (d / "fedokawaii.svg").write_text(svg(rows, theme))
        print(d)
    if len(sys.argv) <= 1:
        (ROOT / "art/grub/logo.xpm").write_text(xpm(grid("dark")))
    else:
        (root / "logo.xpm").write_text(xpm(grid("dark")))


if __name__ == "__main__":
    main()

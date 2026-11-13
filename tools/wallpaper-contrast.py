#!/usr/bin/env python3
"""tools/wallpaper-contrast.py PNG THEME X Y [W H] — a picture of the bar that sits on the wallpaper
(its first W x H at screen X, Y), held against every wallpaper of THEME drawn at the screen's size
(~/.cache/fedokawaii/wallpaper-screens): at each outermost pixel, the better WCAG contrast of that pixel
and of the ink it runs along with the wallpaper pixel just outside. Prints the share of the edge under
3:1 over all wallpapers, and the worst ones (S123.2: the lantern and the scroll were measured with it)."""
import glob
import os
import sys

from PIL import Image

SIDES = ((1, 0), (-1, 0), (0, 1), (0, -1))


def lum(c):
    def lin(v):
        v /= 255
        return v / 12.92 if v <= 0.03928 else ((v + 0.055) / 1.055) ** 2.4
    return 0.2126 * lin(c[0]) + 0.7152 * lin(c[1]) + 0.0722 * lin(c[2])


def cr(a, b):
    la, lb = lum(a), lum(b)
    return (max(la, lb) + 0.05) / (min(la, lb) + 0.05)


def main():
    if len(sys.argv) not in (5, 7):
        sys.exit(__doc__)
    png, th, x0, y0 = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4])
    home = os.path.expanduser("~")
    im = Image.open(png).convert("RGBA")
    w, h = (int(sys.argv[5]), int(sys.argv[6])) if len(sys.argv) == 7 else im.size
    with open(f"{home}/.local/share/fedokawaii/wallpapers.list") as f:
        names = {ln.split()[1] for ln in f if ln.split()[:1] == [th]}

    def at(x, y):
        return im.getpixel((x, y)) if 0 <= x < w and 0 <= y < h else (0, 0, 0, 0)

    pairs = []   # (the edge pixel's colour, the inks beside it, the screen pixel outside)
    for y in range(h):
        for x in range(w):
            c = at(x, y)
            if not c[3]:
                continue
            for dx, dy in SIDES:
                out = (x0 + x + dx, y0 + y + dy)
                if at(x + dx, y + dy)[3] or not (0 <= out[0] < 1920 and 0 <= out[1] < 1080):
                    continue
                inks = [q[:3] for q in (at(x + ex, y + ey) for ex, ey in SIDES) if q[3] and q[:3] != c[:3]]
                pairs.append((c[:3], inks, out))
    res = []
    for p in glob.glob(f"{home}/.cache/fedokawaii/wallpaper-screens/1920x1080/*.png"):
        n = os.path.basename(p).split(".")[0]
        if n not in names:
            continue
        wall = Image.open(p).convert("RGB").load()
        cs = [max([cr(c, wall[b])] + [cr(i, wall[b]) for i in inks]) for c, inks, b in pairs]
        res.append((sum(v < 3 for v in cs) / len(cs), min(cs), n))
    if not res:
        sys.exit("wallpaper-contrast: no wallpapers drawn for this screen (kawa-wallpaper --pack)")
    res.sort(reverse=True)
    print(f"{os.path.basename(png)} {th}: {len(res)} wallpapers, {len(pairs)} edge pairs; under 3:1, "
          f"mean {sum(r[0] for r in res) / len(res):.1%}; wallpapers with over a quarter under 3:1: "
          f"{sum(r[0] > .25 for r in res)}; with any: {sum(r[0] > 0 for r in res)}; lowest {min(r[1] for r in res):.2f}")
    print("  worst: " + "; ".join(f"{n} {s:.0%} (min {m:.2f})" for s, m, n in res[:4]))


if __name__ == "__main__":
    main()

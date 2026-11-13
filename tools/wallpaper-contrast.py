#!/usr/bin/env python3
"""tools/wallpaper-contrast.py PNG THEME X Y [W H] — a picture of the bar that sits on the wallpaper (its first W x H at screen X, Y),
held against every wallpaper of THEME drawn at the screen's size: at each outermost pixel, the better WCAG contrast of
that pixel and of the ink it runs along with the wallpaper pixel just outside. Prints the share of edge under 3:1."""
import glob, os, sys
from PIL import Image
png, th, X, Y = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4])
H = os.path.expanduser("~")
im = Image.open(png).convert("RGBA"); W, Hh = (int(sys.argv[5]), int(sys.argv[6])) if len(sys.argv) > 6 else im.size
names = {l.split()[1] for l in open(f"{H}/.local/share/fedokawaii/wallpapers.list") if l.split()[:1] == [th]}
def lum(c):
    f = lambda v: (v / 255 / 12.92) if v / 255 <= 0.03928 else ((v / 255 + 0.055) / 1.055) ** 2.4
    return 0.2126 * f(c[0]) + 0.7152 * f(c[1]) + 0.0722 * f(c[2])
def cr(a, b):
    la, lb = lum(a), lum(b); return (max(la, lb) + 0.05) / (min(la, lb) + 0.05)
def at(x, y): return im.getpixel((x, y)) if 0 <= x < W and 0 <= y < Hh else (0, 0, 0, 0)
pairs = []   # (edge colour, the inks beside it, the screen pixel outside)
for y in range(Hh):
    for x in range(W):
        c = at(x, y)
        if not c[3]: continue
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            if at(x + dx, y + dy)[3] or not (0 <= Y + y + dy < 1080 and 0 <= X + x + dx < 1920): continue
            inks = [q[:3] for q in (at(x + ex, y + ey) for ex, ey in ((1, 0), (-1, 0), (0, 1), (0, -1))) if q[3] and q[:3] != c[:3]]
            pairs.append((c[:3], inks, (X + x + dx, Y + y + dy)))
res = []
for p in glob.glob(f"{H}/.cache/fedokawaii/wallpaper-screens/1920x1080/*.png"):
    n = os.path.basename(p).split(".")[0]
    if n not in names: continue
    w = Image.open(p).convert("RGB").load()
    cs = [max([cr(c, w[b])] + [cr(i, w[b]) for i in inks]) for c, inks, b in pairs]
    res.append((sum(v < 3 for v in cs) / len(cs), min(cs), n))
res.sort(reverse=True)
print(f"{os.path.basename(png)} {th}: {len(res)} wallpapers, {len(pairs)} edge pairs; under 3:1, mean {sum(r[0] for r in res) / len(res):.1%}; "
      f"wallpapers with over a quarter under 3:1: {sum(r[0] > .25 for r in res)}; with any: {sum(r[0] > 0 for r in res)}; lowest {min(r[1] for r in res):.2f}")
print("  worst: " + "; ".join(f"{n} {s:.0%} (min {m:.2f})" for s, m, n in res[:4]))

#!/usr/bin/env python3
"""The boot menu's wallpaper scene: a night sky, a vermilion moon and three dithered ridges,
in the dark theme's own inks, on the pixel grid (theme.sh enlarges it by GS).
usage: grub-scene.py OUT.png GRID_W GRID_H GROUND SURFACE EDGE EDGE2 ACCENT   (colours as RRGGBB)
Same arguments give the same bytes."""
import math
import random
import sys

from PIL import Image

out, gw, gh = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
ground, surface, edge, edge2, accent = (tuple(bytes.fromhex(c)) for c in sys.argv[4:9])
BAYER = ((0, 8, 2, 10), (12, 4, 14, 6), (3, 11, 1, 9), (15, 7, 13, 5))
img = Image.new("RGB", (gw, gh), ground)
px = img.load()
rng = random.Random(45)


def mix(a, b, t):
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))


def dither(x, y, t):   # t in 0..1 -> True where the second ink shows
    return t * 16 > BAYER[y % 4][x % 4] + 0.5


# stars: single pixels in the upper sky, thinner toward the horizon
for _ in range(gw * gh // 900):
    x, y = rng.randrange(gw), rng.randrange(int(gh * 0.5))
    px[x, y] = edge2 if rng.random() < 0.6 else edge
# the moon: a vermilion disc with a dithered halo, left of centre and high, clear of the menu
mx, my, mr = int(gw * 0.78), int(gh * 0.2), max(7, gh // 40)
for y in range(my - 4 * mr, my + 4 * mr):
    for x in range(mx - 4 * mr, mx + 4 * mr):
        if not (0 <= x < gw and 0 <= y < gh):
            continue
        d = math.hypot(x - mx, y - my)
        if d <= mr:
            px[x, y] = accent
        elif d < 3.5 * mr and dither(x, y, 0.55 * (1 - (d - mr) / (2.5 * mr))):
            px[x, y] = surface
# three ridges, far to near, each a sum of sines; the far ones fade to the sky by dither
ridges = ((0.62, 0.05, surface, 0.45), (0.74, 0.07, edge, 0.0), (0.86, 0.06, edge2, 0.0))
for k, (base, amp, ink, fade) in enumerate(ridges):
    ph = [rng.random() * 6.28 for _ in range(3)]
    for x in range(gw):
        h = base + amp * (math.sin(x / gw * 5 + ph[0]) * 0.6 + math.sin(x / gw * 13 + ph[1]) * 0.3
                          + math.sin(x / gw * 29 + ph[2]) * 0.1)
        top = int(h * gh)
        for y in range(top, gh):
            below = (y - top) / (gh - top + 1)
            if fade and not dither(x, y, 1 - fade * (1 - below) * 0.0 - below * 0.6):
                continue
            px[x, y] = ink if k < 2 or below < 0.7 else mix(ink, ground, 0.35)
        # nearest ridge sinks into the ground below, so the hem and the menu sit on quiet ink
img.save(out, optimize=False)

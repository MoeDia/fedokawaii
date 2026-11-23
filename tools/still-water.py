#!/usr/bin/env python3
"""tools/still-water.py — the still-water pair (S179.1a, his design/wallpapers/still-water.py of 18 Nov 2026, drawn the
same pixel for pixel): one disc over still water with its mirror, nothing else; by night a few stars. In the pack, never
the default (S180.3: the default is the desk's solid colour, S206.1). 320 x 180 art pixels, shown 6x at 1080p, never
smoothed (kawa-wallpaper: whole multiples, nearest neighbour).
  python3 tools/still-water.py [OUTDIR]   → OUTDIR/still-water-{night,day}.png (default art/masters/out)
"""

import random
import sys
from pathlib import Path

from PIL import Image

W, H = 320, 180
HOR = 116  # the waterline
CX, CY, R = 160, 70, 26  # the disc
PAL = dict(
    day=dict(
        sky=(241, 235, 215),
        disc=(206, 72, 30),
        water=(18, 38, 37),
        refl=(206, 72, 30),
        star=None,
    ),
    night=dict(
        sky=(12, 18, 24),
        disc=(231, 207, 161),
        water=(6, 9, 12),
        refl=(231, 207, 161),
        star=(74, 96, 100),
    ),
)


def make(kind):
    P = PAL[kind]
    im = Image.new("RGB", (W, H), P["sky"])
    px = im.load()
    rs = random.Random(5)
    if P["star"]:  # sixteen stars, none near the disc (seed 5)
        n = 0
        while n < 16:
            x, y = rs.randrange(6, W - 6), rs.randrange(8, HOR - 14)
            if (x - CX) ** 2 + (y - CY) ** 2 < (R + 12) ** 2:
                continue
            px[x, y] = P["star"]
            n += 1
    for y in range(CY - R, CY + R + 1):
        for x in range(CX - R, CX + R + 1):
            if (x - CX) ** 2 + (y - CY) ** 2 <= R * R + R * 0.8:
                px[x, y] = P["disc"]
    for y in range(HOR, H):
        for x in range(W):
            px[x, y] = P["water"]
    # the disc's mirror: whole strokes that shorten and thin out with distance
    d, rows = 2, []
    for on, off in (
        (3, 1),
        (3, 1),
        (2, 1),
        (2, 2),
        (2, 2),
        (1, 2),
        (1, 3),
        (1, 3),
        (1, 4),
        (1, 5),
        (1, 6),
        (1, 7),
    ):
        rows += range(d, d + on)
        d += on + off
    for q in rows:
        y = HOR + q
        if y >= H:
            break
        half = round(R * (1 - q / 74))
        off = ((q * 7) % 5) - 2
        for x in range(CX - half + off, CX + half + off + 1):
            px[x, y] = P["refl"]
    return im


if __name__ == "__main__":
    out = (
        sys.argv[1]
        if len(sys.argv) > 1
        else str(Path(__file__).resolve().parent.parent / "art/masters/out")
    )
    for k in ("day", "night"):
        make(k).save(f"{out}/still-water-{k}.png", optimize=True)

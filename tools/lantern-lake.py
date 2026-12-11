"""Two wallpapers, one view: the lantern's lake by day and by night. 320 x 180 art pixels, shown 6x (1920 x 1080)."""

import math
import random
import sys
from PIL import Image

W, H, S = 320, 180, 6
LN = [
    "......###......",
    ".....#####.....",
    "...#########...",
    "###############",
    ".#############.",
    "...#########...",
    "...##.....##...",
    "...##.....##...",
    "...##.....##...",
    "...##.....##...",
    "..###########..",
    "....#######....",
    "......###......",
    "......###......",
    "......###......",
    "......###......",
    "....#######....",
    "...#########...",
]
HOR = 118
DISC = (224, 62, 19)   # cx 224: its right edge (art col 243, screen x 1463) under the wallpaper picker, whose border stands at x 1470 (S245.2)


def ridge(points):
    """a height line through control points, straight between them, whole pixels"""
    h = [H] * W
    for (x0, y0), (x1, y1) in zip(points, points[1:], strict=False):
        for x in range(max(0, x0), min(W, x1 + 1)):
            t = (x - x0) / max(1, x1 - x0)
            h[x] = round(y0 + (y1 - y0) * t)
    return h


def fuji(px, py, wl, wr, base):
    h = [H] * W
    for x in range(W):
        d = x - px
        if -4 <= d <= 4:
            h[x] = py + (1 if abs(d) <= 1 else 0) + (1 if abs(d) == 4 else 0)
            continue
        w = wl if d < 0 else wr
        t = min(1.0, (abs(d) - 4) / w)
        h[x] = round(py + 1 + (base - py - 1) * t**0.74) if t < 1 else H
    return h


def pine(hh):
    """a pine as rows of half-widths from the top"""
    rows = []
    w = 0
    while len(rows) < hh - 3:
        for k in range(4):
            rows.append(w + k)
            if len(rows) >= hh - 3:
                break
        w += 2
    return rows


PAL = dict(
    day=dict(
        sky=[(241, 235, 215), (240, 228, 200), (238, 216, 180)],
        disc=(206, 72, 30),
        disc2=None,
        far=(182, 194, 180),
        far2=(168, 182, 170),
        mt=(96, 134, 128),
        mt2=(70, 104, 102),
        snow=(252, 248, 234),
        snow2=(226, 226, 212),
        lake=(200, 214, 204),
        lake2=(178, 198, 190),
        glint=(244, 240, 224),
        refl=(206, 72, 30),
        fg=(18, 38, 37),
        fg2=(30, 54, 52),
        lamp=(241, 235, 215),
        flame=None,
        bird=(18, 38, 37),
        star=None,
        star2=None,
    ),
    night=dict(
        sky=[(12, 18, 24), (16, 29, 36), (25, 48, 54)],
        disc=(231, 207, 161),
        disc2=(205, 180, 134),
        far=(32, 60, 64),
        far2=(28, 53, 58),
        mt=(22, 41, 47),
        mt2=(13, 25, 31),
        snow=(132, 152, 146),
        snow2=(86, 108, 108),
        lake=(19, 36, 43),
        lake2=(13, 25, 31),
        glint=(48, 82, 86),
        refl=(231, 207, 161),
        fg=(8, 9, 10),
        fg2=(12, 15, 16),
        lamp=(235, 83, 36),
        flame=(244, 190, 80),
        bird=None,
        star=(70, 92, 96),
        star2=(214, 200, 170),
    ),
)


def make(kind):
    P = PAL[kind]
    im = Image.new("RGB", (W, H), P["sky"][0])
    px = im.load()
    rs = random.Random(7)
    # sky: three flat bands, one checkered row where they meet
    for y in range(HOR):
        for x in range(W):
            b = 0 if y < 78 else (1 if y < 100 else 2)
            if y in (77, 99) and (x + y) % 2 == 0:
                b += 1
            if y in (76, 98) and (x % 4 == 0 and y % 2 == 0):
                b += 1
            px[x, y] = P["sky"][min(b, 2)]
    # stars or birds
    if P["star"]:
        n = 0
        while n < 34:
            x, y = rs.randrange(4, W - 4), rs.randrange(8, 92)
            if math.hypot(x - DISC[0], y - DISC[1]) < DISC[2] + 10:
                continue
            px[x, y] = P["star2"] if n % 6 == 0 else P["star"]
            n += 1
    if P["bird"]:
        for bx, by in ((150, 40), (164, 47), (141, 50)):
            for dx, dy in ((-2, -1), (-1, 0), (0, 1), (1, 0), (2, -1)):
                px[bx + dx, by + dy] = P["bird"]
    # the disc: the sun by day, the moon by night, in the same place
    cx, cy, r = DISC
    for y in range(cy - r, cy + r + 1):
        for x in range(cx - r, cx + r + 1):
            if (x - cx) ** 2 + (y - cy) ** 2 <= r * r + r * 0.8:
                px[x, y] = P["disc"]
    if P["disc2"]:
        for mx, my, mr in (
            (cx - 6, cy - 5, 3),
            (cx + 5, cy + 4, 4),
            (cx - 3, cy + 9, 2),
            (cx + 8, cy - 8, 2),
        ):
            for y in range(my - mr, my + mr + 1):
                for x in range(mx - mr, mx + mr + 1):
                    if (x - mx) ** 2 + (y - my) ** 2 <= mr * mr and (x - cx) ** 2 + (
                        y - cy
                    ) ** 2 <= r * r:
                        px[x, y] = P["disc2"]
    # the far range
    far = ridge(
        [
            (0, 106),
            (26, 100),
            (48, 108),
            (70, 110),
            (150, 112),
            (176, 104),
            (204, 96),
            (232, 106),
            (256, 101),
            (282, 109),
            (319, 103),
        ]
    )
    for x in range(W):
        for y in range(far[x], HOR):
            px[x, y] = P["far"] if (y - far[x]) < 3 or x % 2 else P["far"]
    for x in range(W):
        for y in range(far[x] + 4, HOR):
            if (x + y) % 2 == 0 and y > far[x] + 8:
                px[x, y] = P["far2"]
    # the mountain, its shaded side, its snow
    mt = fuji(108, 46, 74, 84, HOR)
    for x in range(W):
        for y in range(min(mt[x], HOR), HOR):
            ridge_x = 108 + (y - 46) * 0.22
            px[x, y] = P["mt2"] if x > ridge_x else P["mt"]
    for x in range(W):
        for y in range(min(mt[x], HOR), HOR):
            edge = (
                64 + ((x * 5) % 7) // 2 + (3 if (x // 3) % 2 else 0) + abs(x - 108) // 6
            )
            if y < edge:
                ridge_x = 108 + (y - 46) * 0.22
                px[x, y] = P["snow2"] if x > ridge_x else P["snow"]
    # the lake: calm, with the mountain and the disc mirrored in short strokes
    for y in range(HOR, H):
        for x in range(W):
            px[x, y] = P["lake"]
    rows = []
    d = 1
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
    ):
        rows += list(range(d, d + on))
        d += on + off
    for d in rows:
        y = HOR + d
        j = ((d * 3) % 3) - 1
        if y >= H:
            continue
        for x in range(W):
            xs = min(W - 1, max(0, x - j))
            my = HOR - d * 1.2
            if my >= mt[xs]:
                px[x, y] = P["lake2"]
    for y in range(HOR, HOR + 1):
        for x in range(W):
            px[x, y] = P["lake2"]
    for d in range(2, 58):
        y = HOR + d
        half = round(r * (1 - d / 70)) - (d % 4) * 2 - (3 if d % 3 == 0 else 0)
        if d % 5 == 4 or half < 1:
            continue
        off = ((d * 7) % 5) - 2
        for x in range(cx - half + off, cx + half + off + 1):
            if 0 <= x < W:
                px[x, y] = P["refl"]
    sh = ridge(
        [
            (0, 146),
            (14, 141),
            (34, 137),
            (52, 136),
            (70, 137),
            (90, 142),
            (112, 150),
            (134, 160),
            (156, 172),
            (170, 180),
        ]
    )
    for _ in range(46):
        x, y = rs.randrange(0, W - 8), rs.randrange(HOR + 4, H - 2)
        ln = rs.choice((2, 3, 3, 4, 6))
        if abs(x - cx) < r + 6 or any(y >= sh[x + k] - 4 for k in range(ln)):
            continue
        for k in range(ln):
            px[x + k, y] = P["glint"]
    # the near shore: a low mound on the left, two pines, the stone lantern
    sh = ridge(
        [
            (0, 146),
            (14, 141),
            (34, 137),
            (52, 136),
            (70, 137),
            (90, 142),
            (112, 150),
            (134, 160),
            (156, 172),
            (170, 180),
        ]
    )
    for x in range(W):
        for y in range(sh[x], H):
            px[x, y] = P["fg"]
    for x in range(W):
        if sh[x] < H:
            for y in range(sh[x] + 10 + (x % 5), H):
                if (x + y) % 2 == 0:
                    px[x, y] = P["fg2"]

    def tree(tx, hh):
        base = sh[tx]
        rows = pine(hh)
        top = base - hh
        for j, w in enumerate(rows):
            for x in range(max(0, tx - w), min(W, tx + w + 1)):
                px[x, top + j] = P["fg"]
        for y in range(top + len(rows), base + 1):
            px[tx, y] = P["fg"]
            px[tx + 1, y] = P["fg"]

    tree(20, 52)
    tree(36, 34)
    tree(88, 26)
    lx = 52
    ly = sh[lx + 7] - 18
    for j, rw in enumerate(LN):
        for i, c in enumerate(rw):
            if c == "#":
                px[lx + i, ly + j] = P["fg"]
    for yy in range(ly + 6, ly + 10):
        for xx in range(lx + 5, lx + 10):
            px[xx, yy] = P["lamp"]
    if P["flame"]:
        px[lx + 7, ly + 7] = P["flame"]
        px[lx + 7, ly + 6] = P["flame"]
        gy = sh[lx + 7]
        for y in range(gy, gy + 9):
            for x in range(lx - 6, lx + 21):
                dd = math.hypot((x - lx - 7) / 2.2, (y - gy - 1) / 1.0)
                if (
                    y >= sh[x]
                    and (x + y) % 2 == 0
                    and (dd < 3.2 or (dd < 5.2 and (x + 3 * y) % 4 == 0))
                ):
                    px[x, y] = (58, 28, 16)
    return im


if __name__ == "__main__":
    # the masters, 320 x 180: art/masters/out/lantern-lake-{night,day}.png (shown 6x at 1080p, never smoothed)
    out = (
        sys.argv[1]
        if len(sys.argv) > 1
        else str(
            __import__("pathlib").Path(__file__).resolve().parent.parent
            / "art/masters/out"
        )
    )
    for k in ("day", "night"):
        make(k).save(f"{out}/lantern-lake-{k}.png", optimize=True)

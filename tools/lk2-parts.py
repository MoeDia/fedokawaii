#!/usr/bin/env python3
"""tools/lk2-parts.py — the drawing parts of the lock LK-2 "dmg" (the Game Boy screen, the tanuki, the sprites and their
helpers): the module tools/build-lk2.py draws from. What was the option sheet (r28 lk01, S30: the
tamago and matsuri concepts, its video and picker) went with the picks (S57.3). Not run on its own."""
import functools
import math
import pathlib

import numpy as np
from PIL import Image, ImageDraw, ImageFont

W, H, FPS = 1920, 1080, 30
FONT = "/usr/local/share/fonts/fedokawaii/SumiUI.ttf"
WALL = {"dark": "balcony-night.src", "light": "akahito-coast.src"}
CLOCK, DATE = "02:30", "Sun 8 Nov"

# the timeline, shared by all four: key times, deletes, Enter, Caps Lock
KEYS1 = [2.0 + 0.32 * i for i in range(8)] + [5.8, 6.12]
DELS = [4.9, 5.3]
WRONG = 6.7
CAPS = (1.4, 8.3)
KEYS2 = [8.8 + 0.3 * i for i in range(8)]
RIGHT = 11.4
OPEN = RIGHT + 1.25          # the lock starts to give way to the desktop
END = 14.4
STILL = 6.2                  # the fullest frame: eight marks, Caps Lock on, a key just landed


def state(t):
    """n marks, the newest event (kind, its time), caps, phase: idle|typing|wrong|right"""
    ev = [(k, "key") for k in KEYS1 + KEYS2] + [(d, "del") for d in DELS] + [(WRONG, "wrong"), (RIGHT, "right")]
    ev.sort()
    n, last = 0, (None, -9.0)
    for at, kind in ev:
        if at > t:
            break
        n = n + 1 if kind == "key" else max(n - 1, 0) if kind == "del" else 0
        last = (kind, at)
    if last[0] == "right":
        n = len(KEYS2)
    return n, last, CAPS[0] <= t < CAPS[1]


def keytimes(t):
    """the times of the keys behind the n marks now (for each mark the moment it came)"""
    stack = []
    for at, kind in sorted([(k, "key") for k in KEYS1 + KEYS2] + [(d, "del") for d in DELS] + [(WRONG, "wrong")]):
        if at > t:
            break
        if kind == "key":
            stack.append(at)
        elif kind == "del":
            stack and stack.pop()
        else:
            stack = []
    return stack


# ---- pixels -------------------------------------------------------------------------------------------
def rgb(h):
    return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], np.uint8)


B4 = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16 + 1 / 32


def bayer(h, w):
    return np.tile(B4, (h // 4 + 1, w // 4 + 1))[:h, :w]


def shift(m, dx, dy):
    o = np.zeros_like(m)
    h, w = m.shape
    o[max(dy, 0):h + min(dy, 0), max(dx, 0):w + min(dx, 0)] = m[max(-dy, 0):h - max(dy, 0), max(-dx, 0):w - max(dx, 0)]
    return o


def edge(m):
    return m & ~(shift(m, 1, 0) & shift(m, -1, 0) & shift(m, 0, 1) & shift(m, 0, -1))


def ellipse(w, h):
    yy, xx = np.mgrid[0:h, 0:w]
    return ((xx + .5 - w / 2) / (w / 2)) ** 2 + ((yy + .5 - h / 2) / (h / 2)) ** 2 <= 1


def rrect(w, h, r):
    m = np.ones((h, w), bool)
    c = ellipse(2 * r, 2 * r)
    m[:r, :r] &= c[:r, :r]
    m[:r, w - r:] &= c[:r, r:]
    m[h - r:, :r] &= c[r:, :r]
    m[h - r:, w - r:] &= c[r:, r:]
    return m


def put(a, m, x, y, c):
    """paint mask m at (x, y) of a in colour c (clipped)"""
    h, w = m.shape
    x0, y0, x1, y1 = max(x, 0), max(y, 0), min(x + w, a.shape[1]), min(y + h, a.shape[0])
    if x0 < x1 and y0 < y1:
        sub = a[y0:y1, x0:x1]
        sub[m[y0 - y:y1 - y, x0 - x:x1 - x]] = c


def sprite(rows):
    return {ch: np.array([[c == ch for c in r] for r in rows]) for ch in set("".join(rows)) - {"."}}


def blit(a, spr, x, y, pal):
    for ch, m in spr.items():
        if ch in pal:
            put(a, m, x, y, pal[ch])


def up(base, s):
    return np.repeat(np.repeat(base, s, 0), s, 1)


def font(px):
    return ImageFont.truetype(FONT, px)


def text(img, s, x, y, c, scale=1, anchor="l"):
    """Sumi UI 14 px, never smoothed, at a whole scale; x by anchor l|m|r, y the top of the 14-row em"""
    f = font(14)
    r = f.getbbox(s)[2]
    m = Image.new("1", (r + 2, 16))
    d = ImageDraw.Draw(m)
    d.fontmode = "1"
    d.text((0, 0), s, font=f, fill=1)
    mask = np.array(m, bool)
    if scale > 1:
        mask = up(mask, scale)
    w = mask.shape[1]
    x = x - (w // 2 if anchor == "m" else w if anchor == "r" else 0)
    put(img, mask, x, y, c)
    return w


def desktop(mood):
    p = pathlib.Path.home() / ".local/share/fedokawaii/wallpapers" / mood / WALL[mood]
    im = Image.open(p).convert("RGB")
    k = max(W / im.width, H / im.height)
    im = im.resize((round(im.width * k), round(im.height * k)), Image.LANCZOS)
    x, y = (im.width - W) // 2, (im.height - H) // 2
    return np.asarray(im.crop((x, y, x + W, y + H))).copy()


def ease(u):
    u = min(max(u, 0.0), 1.0)
    return u * u * (3 - 2 * u)


# ---- LK-1 tamago: a virtual-pet toy, the kitten Tama on its LCD eats a grain of rice per key ------------
TAIL = [sprite(["..X", ".X.", ".X.", "X..", "X.."]), sprite([".X.", ".X.", "X..", "X..", "X.."])]
CAPSICON = sprite(["..X..", ".XXX.", "XXXXX", ".XXX.", ".XXX."])
HEART5 = sprite([".X.X.", "XXXXX", "XXXXX", ".XXX.", "..X.."])
HEART7 = sprite([".XX.XX.", "XOOXOOX", "XOOOOOX", "XOOOOOX", ".XOOOX.", "..XOX..", "...X..."])
ICONS = [sprite(["X.X", "XXX", ".X."]), sprite([".X.", "XXX", ".X."]), sprite(["XX.", "X.X", "XX."]), sprite(["X..", "XXX", "X.."]),
         sprite(["XXX", ".X.", ".X."]), sprite(["X.X", ".X.", "X.X"]), sprite([".XX", "X..", ".XX"]), sprite(["XXX", "X.X", "XXX"])]
TANUKI = [
    ".........33.........",
    ".......331133.......",
    ".....3311111133.....",
    "...33111111111133...",
    ".333333333333333333.",
    "...32222222222223...",
    "..3222222222222223..",
    "..3233322222233323..",
    "..3230322222230323..",
    "..3223300330033223..",
    "...32200000000223...",
    "....332000000233....",
    ".....3333333333.....",
    "...31111111111113...",
    "..3111110000111113..",
    "..3111000000001113..",
    ".311100000000001113.",
    ".311000000000000113.",
    ".311000000000000113.",
    ".311000000000000113.",
    "..3110000000000113..",
    "..3111000000001113..",
    "...31110000001113...",
    "....331111111133....",
    "....3223....3223....",
    "....3333....3333....",
]
TTAIL = [sprite(["..33..", ".3223.", "322223", "333333", "322223", "333333", ".3223.", "..33.."]),
         sprite([".33...", "3223..", "322223", "333333", "322223", "333333", ".3223.", "..33.."])]
TORO = sprite(["...333...", "..32223..", ".3222223.", "333333333", "..30003..", "..30003..", "..33333..",
               ".3222223.", "...323...", "...323...", "...323...", "..32223..", ".3333333."])
HEARTG = sprite([".33.33.", "3203223", "3222223", "3222223", ".32223.", "..323..", "...3..."])
HEARTS = sprite(["3.3", "333", ".3."])
HEARTB = sprite([".33..33.", "3203.223", "3222.223", ".322.23.", "..32.3..", "...3...."])
PAL2 = {
    "dark": dict(s=("cdd0ee", "8a8fc8", "464b8a", "14173a"), case="111119", bezel="23233a", label="5d6098",
                 clock="a3a7dc", date="5d6098", ledoff="3a2430", ledon="ff5a78", trim=1),
    "light": dict(s=("d2d9b2", "98a47c", "57634a", "1e281e"), case="d9d6ce", bezel="5f6072", label="a9aabb",
                  clock="4b4c5e", date="85869a", ledoff="4a3b44", ledon="ff3b5c", trim=2),
}
SAYS = ("Who goes there?", "...not quite.", "Welcome home!")


class Dmg:
    @functools.cached_property
    def desk(self):
        """the desktop behind the option sheet, read only when a sheet shows it (build-lk2.py never does)"""
        return desktop(self.mood)

    S = 4
    GB = (160, 51)                 # the Game Boy screen's top-left on the 480 × 270 canvas

    def __init__(self, mood):
        self.mood = mood
        q = PAL2[mood]
        self.pal = np.array([rgb(c) for c in q["s"]])
        self.p = {k: rgb(v) for k, v in q.items() if isinstance(v, str)}
        self.trim = q["trim"]
        self.scene = self.backdrop()
        gx, gy = self.GB
        fr = np.zeros((H // 4, W // 4, 3), np.uint8)
        fr[:] = self.p["case"]
        bez = rrect(200, 176, 3)
        bez[-14:, -14:] &= ellipse(28, 28)[14:, 14:]
        put(fr, bez, gx - 20, gy - 16, self.p["bezel"])
        self.frame0 = fr

    def backdrop(self):
        dark = self.mood == "dark"
        a = np.zeros((144, 160), np.uint8)
        yy, xx = np.mgrid[0:144, 0:160]
        b = bayer(144, 160)
        if dark:
            a[:] = np.where((yy - 8) / 46 > b, 2, 3)
            rng = np.random.default_rng(3)
            self.stars = [(int(rng.integers(0, 160)), int(rng.integers(2, 36))) for _ in range(22)]
            put(a, ellipse(11, 11), 20, 8, 0)
            put(a, ellipse(3, 3), 23, 11, 1)
            put(a, ellipse(2, 2), 27, 15, 1)
        else:
            a[:] = 0
            self.stars = []
        hill = 50 + (np.sin(xx[0] / 9) * 4 + np.sin(xx[0] / 4.3 + 1) * 2).astype(int)
        a[yy >= hill[None, :].repeat(144, 0)] = 3 if dark else 1
        a[yy >= 62] = 2 if dark else 0
        tuft = (b < .18) & (yy >= 62) & ((xx * 7 + yy * 3) % 11 < 2)
        a[tuft] = 3 if dark else 1
        for y in range(92, 100):
            w = 20 + (y - 92)
            a[y, 80 - w:80 + w] = 1
            if y % 3 == 0:
                a[y, 80 - w:80 + w:6] = 2
        for x in (2, 150):                      # pines at the edges
            for w, y in ((3, 30), (6, 40), (9, 52), (12, 66)):
                for r in range(12):
                    put(a, np.ones((1, max(1, 2 * (w * r // 12) + 1)), bool), x + 4 - w * r // 12, y + r, 3)
                put(a, np.ones((1, 3), bool), x + 3, y + 3, 2)
            put(a, np.ones((14, 3), bool), x + 3, 78, 3)
        blit(a, TORO, 14, 79, {"0": 0 if dark else 1, "2": 2, "3": 3})
        blit(a, TORO, 137, 79, {"0": 0 if dark else 1, "2": 2, "3": 3})
        return a

    def gate(self, a, open_px):
        c = self.trim
        beyond = np.zeros((50, 40), np.uint8)
        for y in range(50):
            beyond[y] = 0 if (y % 6) else 1
        beyond[:, :3] = 1
        beyond[:, -3:] = 1
        a[42:92, 60:100] = beyond
        for side in (-1, 1):
            panel = np.full((50, 20), 2, np.uint8)
            panel[:, ::4] = 3
            panel[0] = panel[-1] = 3
            panel[18:20] = 3
            x0 = 60 if side < 0 else 80
            x0 += side * open_px
            for x in range(20):
                if 60 <= x0 + x < 100:
                    a[42:92, x0 + x] = panel[:, x]
        a[34:92, 54:60] = 3
        a[34:92, 101:107] = 3
        a[34:88, 55] = c
        a[34:88, 102] = c
        a[86:92, 52:62] = 3
        a[86:92, 99:109] = 3
        a[34:42, 52:109] = 3                    # the beam under the roof, its lit edge
        a[38, 53:108] = c
        for y in range(21, 33):                 # the roof: tiles, its eaves curving up at the ends
            hw = 17 + round(21 * ((y - 21) / 11) ** 1.7)
            a[y, 80 - hw:80 + hw + 1] = 3
            if 23 <= y <= 30:
                a[y, 80 - hw + 2:80 + hw - 1:3] = 2
        a[19:21, 60:101] = 3                    # the ridge
        a[18, 58:61] = 3
        a[18, 100:103] = 3
        a[31, 42:119] = c                       # the eave's lit edge
        a[30:32, 38:42] = 3
        a[30:32, 119:123] = 3
        a[29, 37:39] = 3
        a[29, 122:124] = 3
        was = 16
        for y in range(21, 31):                 # its lit edges against the sky, unbroken
            hw = 17 + round(21 * ((y - 21) / 11) ** 1.7)
            a[y, 80 - hw:80 - was] = c
            a[y, 81 + was:81 + hw] = c
            a[y, 80 - hw] = a[y, 80 + hw] = c
            was = hw
        a[19, 60:101] = c
        a[18, 58:61] = a[18, 100:103] = c
        a[29, 37:39] = a[29, 122:124] = c

    def gbscreen(self, t):
        a = self.scene.copy()
        n, (kind, at), caps = state(t)
        dt = t - at
        dark = self.mood == "dark"
        for i, (x, y) in enumerate(self.stars):
            if a[y, x] >= 2 and math.sin(t * 2 + i) > -.3:
                a[y, x] = 0 if i % 3 else 1
        if not dark:
            for cx, cy, sp in ((30, 14, 2.0), (104, 24, 3.1)):
                x = int(cx + t * 1.5 / sp * 4) % 190 - 30
                cl = np.zeros((14, 26), bool)
                put(cl, ellipse(24, 8), 1, 5, True)
                put(cl, ellipse(12, 10), 5, 1, True)
                put(cl, ellipse(9, 8), 13, 3, True)
                put(a, cl, x, cy - 5, 0)
                put(a, edge(cl) & ~shift(cl, 0, 2) | edge(cl) & (np.arange(14)[:, None] > 8), x, cy - 5, 1)
        opened = 0
        if kind == "right":
            opened = min(max(int((dt - .3) / .03), 0), 20)
        self.gate(a, opened)
        # the guard
        tx, ty = 112, 66
        bow = kind == "right" and .1 <= dt < 1.3
        shake = (1, -1)[int(dt / .08) % 2] if kind == "wrong" and .3 <= dt < .9 else 0
        perk = -1 if kind == "key" and dt < .1 else 0
        spr = TANUKI
        body = sprite(spr[12:])
        head = sprite(spr[:12])
        pal = {"0": 0, "1": 1, "2": 2, "3": 3}
        blit(a, TTAIL[int(t / .5) % 2], tx - 5, ty + 15 + perk, pal)
        blit(a, body, tx, ty + 12 + perk, pal)
        for y in range(ty - 6, ty + 26):        # the staff in his paw
            a[y + perk, tx + 19] = 3
        a[ty - 7 + perk, tx + 18:tx + 21] = 3
        hy = ty + perk + (3 if bow else 0)
        blit(a, head, tx + shake, hy, pal)
        if bow:
            a[hy + 8, tx + 5 + shake] = 3
            a[hy + 8, tx + 14 + shake] = 3
        if kind == "wrong" and .3 <= dt < 1.9:
            a[hy + 7:hy + 9, tx + 4:tx + 7] = 3
            a[hy + 7:hy + 9, tx + 13:tx + 16] = 3
            a[hy + 8, tx + 5] = 2
            a[hy + 8, tx + 14] = 2
        # the scroll through the gate
        if kind == "right" and dt >= 1.0:
            k = int(ease((dt - 1.0) / .6) * 130)
            a[k:] = a[:144 - k].copy()
            a[:k] = 0
            a[:k][(np.arange(k)[:, None] - k) % 6 == 0 & np.ones((1, 160), bool)] = 1
            a[:k, 50:53] = 1
            a[:k, 107:110] = 1
            return a
        # the box: his words and one heart a key
        a[100:142, 3:157] = 3
        a[101:141, 4:156] = 0
        a[102:140, 5:155] = 3
        a[103:139, 6:154] = 0
        say = SAYS[1] if kind == "wrong" and .3 <= dt < 1.9 else SAYS[2] if kind == "right" and dt >= .1 else SAYS[0]
        text(a, say, 11, 106, 3)
        shown = n
        if kind == "wrong" and dt < .5:
            shown = len(keytimes(WRONG - .01))
        times = keytimes(t)
        for i in range(min(shown, 17)):
            x, y = 11 + i * 8, 124
            if kind == "wrong" and .3 <= dt < .5 or kind == "del" and dt < .15 and i == shown - 1:
                blit(a, HEARTB, x, y, pal)
            elif i < len(times) and t - times[i] < .06:
                blit(a, HEARTS, x + 2, y + 2, pal)
            elif kind == "right" and dt < .3 and int(dt / .06) % 2:
                blit(a, HEARTG, x, y, {"3": 3, "2": 0, "0": 0})
            else:
                blit(a, HEARTG, x, y, pal)
        if kind == "del" and dt < .15 and n < 17:
            blit(a, HEARTB, 11 + n * 8, 124, pal)
        if int(t / .5) % 2 and not (kind in ("wrong", "right") and dt < 1.9):
            a[133, 146:151] = 3
            a[134, 147:150] = 3
            a[135, 148] = 3
        return a

    def frame(self, t):
        p = self.p
        base = self.frame0.copy()
        gx, gy = self.GB
        n, (kind, at), caps = state(t)
        base[gy:gy + 144, gx:gx + 160] = self.pal[self.gbscreen(t)]
        put(base, ellipse(4, 4), gx - 12, gy + 52, p["ledon"] if caps else p["ledoff"])
        img = up(base, self.S)
        text(img, "CAPS", (gx - 10) * 4, (gy + 58) * 4, p["label"], 1, "m")
        y = (gy + 160 + 8) * 4
        text(img, CLOCK, 240 * 4, y, p["clock"], 2, "m")
        text(img, DATE, 240 * 4, y + 36, p["date"], 1, "m")
        if kind == "right" and t - at >= 1.6:
            u = min((t - at - 1.6) / .4, 1)
            step = int(u * 4) / 4 if u < 1 else 1.01
            m = up(bayer(H // 4, W // 4) < step, 4)
            img[m] = self.desk[m]
        return img


# ---- LK-3 matsuri: a festival street, a lantern lit per key, a maneki-neko on a shop step -----------------

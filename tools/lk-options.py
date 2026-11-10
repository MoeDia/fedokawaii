#!/usr/bin/env python3
"""tools/lk-options.py — set LK (r28 lk01, S30): cute locks for the owner's pick (LK-4 koi gone, S85), drawn frame by frame
from the lock's own timeline: idle, Caps Lock on, a try typed (one mark per key, never the word), two
deletes, Enter: wrong; Caps Lock off, the right try, Enter: right, the unlock onto the desktop.
Options good enough to judge: the picked one becomes the real lock (sa31, kawa-lockmod).
    lk-options.py CONCEPT MOOD OUT.mp4 OUT.png    CONCEPT tamago|dmg|matsuri, MOOD dark|light
    lk-options.py CONCEPT MOOD - OUT.png T...      only stills at the times T (seconds), OUT.png's stem + -T
    lk-options.py picker HI                        HI/picker.json: set LK where L and L2 were, their files gone
Pixels: each concept on its own small canvas at a whole multiple (S), clock and date in Sumi UI at 1×/2×."""
import functools
import json
import math
import pathlib
import subprocess
import sys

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
TAMA = sprite([
    ".X...........X.",
    ".XX.........XX.",
    ".X.XXXXXXXXX.X.",
    "X.............X",
    "X.............X",
    "X...E.....E...X",
    "X...E.....E...X",
    "X......N......X",
    "X....M.M.M....X",
    "X.....M.M.....X",
    ".X...........X.",
    "..XXXXXXXXXXX..",
])
TAIL = [sprite(["..X", ".X.", ".X.", "X..", "X.."]), sprite([".X.", ".X.", "X..", "X..", "X.."])]
CAPSICON = sprite(["..X..", ".XXX.", "XXXXX", ".XXX.", ".XXX."])
HEART5 = sprite([".X.X.", "XXXXX", "XXXXX", ".XXX.", "..X.."])
HEART7 = sprite([".XX.XX.", "XOOXOOX", "XOOOOOX", "XOOOOOX", ".XOOOX.", "..XOX..", "...X..."])
ICONS = [sprite(["X.X", "XXX", ".X."]), sprite([".X.", "XXX", ".X."]), sprite(["XX.", "X.X", "XX."]), sprite(["X..", "XXX", "X.."]),
         sprite(["XXX", ".X.", ".X."]), sprite(["X.X", ".X.", "X.X"]), sprite([".XX", "X..", ".XX"]), sprite(["XXX", "X.X", "XXX"])]
PAL1 = {
    "dark": dict(bg0="15122a", bg1="1c1838", star="5a51b0", out="0c0a1c", shade="29235c", base="3b3382", hi="574ead", spec="8c84d8",
                 plate="1c1739", rim="4a4296", icon="6a61bf", lcd="9cb0d8", ink="1c2046", btn="a99ae6", btnhi="dcd4ff",
                 clock="c0b8ef", date="8078c4", heart="ff8fb8", heart2="ffd0e2"),
    "light": dict(bg0="f7ede7", bg1="f1dfdb", star="e7c3cb", out="7a3a52", shade="df88a4", base="f3b0c4", hi="fad0dc", spec="fff4f6",
                  plate="fff3ea", rim="e7a2b6", icon="e08aa6", lcd="c4d0ac", ink="2e392b", btn="ffd977", btnhi="fff3c4",
                  clock="7a3a52", date="b06680", heart="e8507a", heart2="ff9fbc"),
}


class Tamago:
    S = 4
    EGG = (240, 90, 58, 68)        # centre x, top, width, height (base px)
    LCD = (222, 116, 36, 24)

    def __init__(self, mood):
        self.p = {k: rgb(v) for k, v in PAL1[mood].items()}
        p, s = self.p, self.S
        bw, bh = W // s, H // s
        yy, xx = np.mgrid[0:bh, 0:bw]
        ramp = 1 - np.hypot((xx - bw / 2) / bw, (yy - bh / 2) / bh) * 2.2
        self.bg = np.where((ramp > bayer(bh, bw))[..., None], p["bg1"], p["bg0"]).astype(np.uint8)
        rng = np.random.default_rng(7)
        self.stars = [(int(rng.integers(8, bw - 8)), int(rng.integers(8, bh - 8)), rng.random() * 3) for _ in range(14)]
        self.stars = [(x, y, ph) for x, y, ph in self.stars if abs(x - bw / 2) > 50 or abs(y - bh / 2) > 60]
        self.toy = self.drawtoy()
        self.desk = desktop(mood)

    def drawtoy(self):
        p = self.p
        cx, top, w, h = self.EGG
        t = np.zeros((h + 12, w + 2, 3), np.uint8)
        a = np.zeros(t.shape[:2], bool)              # what the toy covers
        yy, xx = np.mgrid[0:h, 0:w]
        v = (yy + .5) / h * 2 - 1
        f = np.sqrt(np.clip(1 - v * v, 0, 1)) * (1 + .16 * v)
        egg = np.abs(xx + .5 - w / 2) <= w / 2 * f / f.max()
        ox, oy = 1, 8
        put(t, ellipse(9, 9), ox + w // 2 - 4, 0, p["out"])
        put(a, ellipse(9, 9), ox + w // 2 - 4, 0, True)
        put(t, ellipse(5, 5), ox + w // 2 - 2, 2, np.zeros(3, np.uint8))
        put(a, ellipse(5, 5), ox + w // 2 - 2, 2, False)
        put(t, egg, ox, oy, p["base"])
        put(a, egg, ox, oy, True)
        put(t, egg & ~shift(egg, 3, 3), ox, oy, p["hi"])
        put(t, egg & ~shift(egg, -4, -4), ox, oy, p["shade"])
        put(t, edge(egg), ox, oy, p["out"])
        put(t, ellipse(7, 4), ox + 10, oy + 9, p["spec"])
        lx, ly, lw, lh = self.LCD
        px, py = lx - (cx - w // 2) + ox - 5, ly - top + oy - 7
        plate = rrect(lw + 10, lh + 11, 5)
        put(t, plate, px, py, p["rim"])
        put(t, shift(plate, 0, 1) & plate & shift(plate, 1, 0) & shift(plate, -1, 0) & shift(plate, 0, -1), px, py, p["plate"])
        put(t, edge(plate), px, py, p["out"])
        for i, ic in enumerate(ICONS[:4]):
            blit(t, ic, px + 9 + i * 9, py + 2, {"X": p["icon"]})
        put(t, np.ones((lh + 2, lw + 2), bool), px + 4, py + 6, p["out"])
        for i, bx in enumerate((-12, 0, 12)):
            b, by = ellipse(7, 7), oy + h - 13 + (2 if i != 1 else 0)
            put(t, b, ox + w // 2 - 3 + bx, by, p["btn"])
            put(t, edge(b), ox + w // 2 - 3 + bx, by, p["out"])
            put(t, np.ones((1, 2), bool), ox + w // 2 - 2 + bx, by + 1, p["btnhi"])
        self.toyat = (cx - w // 2 - ox, top - oy)
        self.btnat = (ox + w // 2 - 3, oy + h - 13)
        return t, a

    def lcd(self, t):
        """the 2-tone LCD: True where its ink is"""
        lw, lh = self.LCD[2:]
        ink = np.zeros((lh, lw), bool)
        n, (kind, at), caps = state(t)
        dt = t - at
        x0, y0 = 10, 7
        eyes, mouth, dy, dx = "open", "w", 0, 0
        if kind in (None, "key", "del") or (kind == "wrong" and dt > 1.7):
            if kind is None or t - max([k for k in KEYS1 + KEYS2 + DELS if k <= t] + [-9]) > 1.2:
                dx = [0, 1, 2, 1, 0, -1, -2, -1][int(t / .5) % 8]
            if (t % 3.1) < .14:
                eyes = "shut"
        tail = TAIL[int(t / .4) % 2]
        for k in KEYS1 + KEYS2:              # each key a grain falling into the mouth, eaten
            if k <= t < k + .36:
                u = t - k
                if u < .18:
                    mouth = "open"
                    gy = int(1 + u / .06) * 3
                    put(ink, np.ones((1, 2), bool), x0 + 6 + dx, min(gy, y0 + 6), True)
                else:
                    mouth = "chew" if int((u - .18) / .06) % 2 == 0 else "w"
        if kind == "del" and dt < .42:
            mouth = "open"
            u = dt / .42
            gx, gy = x0 + 6 - int(u * 12), y0 + 8 - int(math.sin(u * math.pi) * 7)
            put(ink, np.ones((1, 2), bool), gx, gy, True)
        if kind == "wrong" and .25 <= dt < 1.7:
            eyes, mouth, dy = "x", "flat", 1
            for i in range(3):
                ang = (t * 6 + i * 2.1)
                put(ink, np.ones((1, 1), bool), x0 + 7 + int(round(math.cos(ang) * 5)), y0 - 3 + int(round(math.sin(ang) * 1.5)), True)
        if kind == "right":
            mouth = "open" if dt < 1.1 else "w"
            eyes = "happy"
            dy = -[0, 2, 4, 5, 4, 2, 0, 0, 2, 4, 5, 4, 2, 0, 0, 0][min(int(dt / .07), 15)]
            for i, (hx, hy) in enumerate(((2, 3), (27, 2), (4, 13), (28, 12))):
                if dt > .12 + i * .14:
                    rise = int((dt - .12 - i * .14) / .12)
                    blit(ink, HEART5, hx, hy - min(rise, 2), {"X": True})
        blit(ink, TAMA, x0 + dx, y0 + dy, {"X": True, "N": True})
        ex = (x0 + dx + 4, x0 + dx + 10)
        if eyes == "open":
            for e in ex:
                put(ink, np.ones((2, 1), bool), e, y0 + dy + 5, True)
        elif eyes == "shut":
            for e in ex:
                put(ink, np.ones((1, 2), bool), e - (e == ex[0]), y0 + dy + 6, True)
        elif eyes == "happy":
            for e in ex:
                put(ink, np.array([[0, 1, 0], [1, 0, 1]], bool), e - 1, y0 + dy + 5, True)
        else:
            for e in ex:
                put(ink, np.array([[1, 0, 1], [0, 1, 0], [1, 0, 1]], bool), e - 1, y0 + dy + 4, True)
        mx, my = x0 + dx + 5, y0 + dy + 8
        if mouth == "w":
            put(ink, np.array([[1, 0, 1, 0, 1], [0, 1, 0, 1, 0]], bool), mx, my, True)
        elif mouth == "chew":
            put(ink, np.array([[0, 1, 1, 1, 0]], bool), mx, my, True)
        elif mouth == "open":
            put(ink, np.array([[0, 1, 1, 1, 0], [0, 1, 1, 1, 0]], bool), mx, my, True)
        else:
            put(ink, np.array([[1, 1, 1, 1, 1]], bool), mx, my + 1, True)
        blit(ink, tail, x0 + dx + 15, y0 + dy + 5, {"X": True})
        # the tally: one grain a key (the newest 11), emptying on a wrong try
        show = n
        if kind == "wrong" and dt < .6:
            show = max(len(KEYS1) - len(DELS) - int(dt / .05), 0)
        for i in range(min(show, 11)):
            put(ink, np.ones((1, 2), bool), 3 + 3 * i, lh - 3 - i % 2, True)
        if caps:
            blit(ink, CAPSICON, lw - 7, 1, {"X": True})
        return ink

    def frame(self, t):
        p, s = self.p, self.S
        base = self.bg.copy()
        for x, y, ph in self.stars:
            if math.sin(t * 1.3 + ph * 2) > .2:
                base[y, x] = p["star"]
        toy, cover = self.toy
        tx, ty = self.toyat
        n, (kind, at), caps = state(t)
        if kind == "wrong" and .25 <= t - at < .7:
            tx += (1, -1)[int((t - at) / .05) % 2]
        sub = base[ty:ty + toy.shape[0], tx:tx + toy.shape[1]]
        sub[cover] = toy[cover]
        lx, ly, lw, lh = self.LCD
        lx += tx - self.toyat[0]
        ink = self.lcd(t)
        base[ly:ly + lh, lx:lx + lw] = np.where(ink[..., None], p["ink"], p["lcd"])
        # the A button goes down with every key
        if any(k <= t < k + .1 for k in KEYS1 + KEYS2):
            bx, by = self.btnat
            put(base, ellipse(7, 7) & ~edge(ellipse(7, 7)), tx + bx - 12, ty + by + 2, p["shade"])
        if kind == "right":
            dt = t - at
            for i, (hx, rate) in enumerate(((-34, 1.0), (30, 1.3), (-20, 1.6), (22, .9), (0, 1.2))):
                u = dt - .2 - i * .12
                if 0 < u < 1.2:
                    hy = self.EGG[1] - 6 - int(u * 26 * rate)
                    blit(base, HEART7, self.EGG[0] + hx - 3, hy, {"X": p["heart"], "O": p["heart2"]})
        img = up(base, s)
        cx, top, w, h = self.EGG
        y = (top + h + 9) * s
        text(img, CLOCK, cx * s, y, p["clock"], 2, "m")
        text(img, DATE, cx * s, y + 36, p["date"], 1, "m")
        if t >= OPEN:
            u = ease((t - OPEN) / .62)
            u = int(u * 10) / 10 if u < 1 else 1
            x0, y0, x1, y1 = lx * s, ly * s, (lx + lw) * s, (ly + lh) * s
            X0, Y0 = int(x0 * (1 - u)), int(y0 * (1 - u))
            X1, Y1 = int(x1 + (W - x1) * u), int(y1 + (H - y1) * u)
            img[Y0:Y1, X0:X1] = self.desk[Y0:Y1, X0:X1]
            if u < 1:
                for (a0, a1, b0, b1) in ((Y0, Y0 + s, X0, X1), (Y1 - s, Y1, X0, X1), (Y0, Y1, X0, X0 + s), (Y0, Y1, X1 - s, X1)):
                    img[a0:a1, b0:b1] = p["out"]
        return img


# ---- LK-2 dmg: a Game Boy screen, 160 × 144 at exactly 4×, a tanuki guarding a torii gate ---------------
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
                 clock="a3a7dc", date="5d6098", ledoff="3a2430", ledon="ff5a78", torii=1),
    "light": dict(s=("d2d9b2", "98a47c", "57634a", "1e281e"), case="d9d6ce", bezel="5f6072", label="a9aabb",
                  clock="4b4c5e", date="85869a", ledoff="4a3b44", ledon="ff3b5c", torii=2),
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
        self.torii = q["torii"]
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
        c = self.torii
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
        a[30:92, 54:60] = 3
        a[30:92, 101:107] = 3
        a[30:88, 55] = c
        a[30:88, 102] = c
        a[86:92, 52:62] = 3
        a[86:92, 99:109] = 3
        a[38:42, 49:112] = 3
        a[39, 50:111] = c
        a[30:32, 47:114] = 3
        a[25:30, 44:117] = 3
        a[26:28, 45:116] = c
        a[23:25, 41:45] = 3
        a[23:25, 116:120] = 3
        a[25, 42:44] = c
        a[25, 117:119] = c
        a[31:38, 76:85] = 3
        a[32:37, 77:84] = 1 if c == 2 else 0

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
CHOCHIN = sprite(["..kkkkk..", ".ppppppp.", "pppphpppp", "rrrrrrrrr", "pppphpppp", "ppphhhppp", "rrrrrrrrr",
                  "pppphpppp", "ppppppppp", ".rrrrrrr.", "..kkkkk..", "...krk..."])
PAL3 = {
    "dark": dict(sky0="0b0e28", sky1="1b2050", star="8a92cc", moon="f2e6b8", wire="07060c", roof="1b1c2b", roofhi="34374f",
                 wall="2a2238", wall2="211a2d", wood="23172a", wooddk="150e1b", win="f0a850", win2="9a5a2a", crest="e8dcc0",
                 inside="f2b25e", step="3a3446", st0="1c1727", st1="262035", k="120c10", up="4a1c24", ur="2c1016",
                 lp="ff8c3a", lr="d2462c", lh="ffe39a", halo="331a2a", o="2a1c22", w="f2ece2", c="e88a3a", b="2a2228",
                 r="d23a3a", y="f2c84a", e="1a1418", pk="f0a0a0", cush="7a2a4a", cushhi="a84a6a", hood="3a56a8",
                 rain="7d92c8", board="2a1a14", rim="0e0806", btext="f2c27a", dtext="b88a52", tag="e8e0d0", ttext="3a2a2a",
                 noren=("2b3f8a", "a8323a", "3a6a5a", "6a3a8a", "2b3f8a"),
                 fw=(("ffe08a", "ff6a4a", "c04a8a"), ("bff0ff", "6ab0ff", "4a5ad8"), ("fff4c0", "ffb04a", "e05a2a"))),
    "light": dict(sky0="58aeea", sky1="a8dcf6", star="ffffff", moon="ffffff", wire="3a2a2a", roof="4a5468", roofhi="6c7a92",
                  wall="f1e6cc", wall2="e0d1b0", wood="8a5634", wooddk="6a3e24", win="4e2c18", win2="6e4a30", crest="f6efe0",
                  inside="3a2618", step="b8b0a0", st0="e2d2b0", st1="d4c19a", k="2a2020", up="f3ebdc", ur="c84a3c",
                  lp="ffd27a", lr="e0583a", lh="fff6cc", halo=None, o="4a3030", w="fbf6ee", c="e88a3a", b="2a2228",
                  r="d23a3a", y="f2c84a", e="2a1c1c", pk="f0a0a0", cush="8a2a4a", cushhi="b84a6a", hood="3a56a8",
                  rain="7a96c4", board="7a4a2c", rim="3a2214", btext="fbeccc", dtext="f0d2a0", tag="fffaf0", ttext="3a2a2a",
                  noren=("24408a", "c8323a", "2f6a52", "6a3a8a", "24408a"),
                  fw=(("ff6a5a", "ffb84a", "ffffff"), ("5ab0ff", "a0e0ff", "ffffff"), ("ff7ac0", "ffd0e8", "ffffff"))),
}


class Matsuri:
    S = 4
    N = 16
    CAT = (150, 202)
    BOARD = (318, 166, 38, 23)

    def __init__(self, mood):
        self.mood = mood
        q = PAL3[mood]
        self.p = {k: (rgb(v) if isinstance(v, str) else v) for k, v in q.items()}
        self.lx = [15 + 30 * i for i in range(self.N)]
        self.ly = [int(24 + 18 * math.sin(math.pi * x / 480)) + 3 for x in self.lx]
        self.bg = self.street()
        self.desk = desktop(mood)

    def street(self):
        p, dark = self.p, self.mood == "dark"
        a = np.zeros((270, 480, 3), np.uint8)
        yy, xx = np.mgrid[0:270, 0:480]
        a[:] = np.where(((yy / 150) > bayer(270, 480))[..., None], p["sky1"], p["sky0"])
        if dark:
            rng = np.random.default_rng(5)
            for _ in range(60):
                a[int(rng.integers(0, 90)), int(rng.integers(0, 480))] = p["star"]
            moon = ellipse(16, 16) & ~shift(ellipse(16, 16), -5, -2)
            put(a, moon, 60, 52, p["moon"])
        else:
            cl = np.zeros((110, 190), bool)
            for cx, cy, w, h in ((95, 70, 170, 50), (70, 45, 70, 50), (115, 30, 70, 50), (95, 12, 50, 36), (140, 55, 60, 40), (40, 62, 60, 34)):
                put(cl, ellipse(w, h), cx - w // 2, cy - h // 2, True)
            sh = cl & ~shift(cl, -6, -8)
            put(a, cl, 280, 10, p["star"])
            put(a, sh & (bayer(110, 190) < .5), 280, 10, rgb("d6e8f4"))
            put(a, cl & ~shift(cl, -3, -12) & (yy[:110, :190] > 60), 280, 10, rgb("c2d6e6"))
        # five machiya
        for i in range(5):
            x0, top = i * 96, 92 + (0, 8, -4, 6, 2)[i]
            a[top:top + 4, x0:x0 + 96] = p["roofhi"]
            a[top + 4:top + 14, x0:x0 + 96] = p["roof"]
            a[top + 4:top + 14, x0 + 1:x0 + 96:4] = p["roofhi"]
            a[top + 14:150, x0:x0 + 96] = p["wall"]
            a[top + 14:top + 16, x0:x0 + 96] = p["wall2"]
            a[top + 14:150, x0:x0 + 2] = p["wooddk"]
            a[top + 14:150, x0 + 94:x0 + 96] = p["wooddk"]
            wx = x0 + 22 + (i % 2) * 14
            a[top + 20:top + 32, wx:wx + 44] = p["win"]
            a[top + 20:top + 32, wx:wx + 44:3] = p["wooddk"]
            a[top + 20, wx:wx + 44] = p["wooddk"]
            a[top + 31, wx:wx + 44] = p["wooddk"]
            a[150:152, x0:x0 + 96] = p["roofhi"]
            a[152:160, x0:x0 + 96] = p["roof"]
            a[152:160, x0 + 2:x0 + 96:4] = p["roofhi"]
            a[160:226, x0:x0 + 96] = p["wood"]
            a[160:226, x0 + 50:x0 + 96:2] = p["lattice"] if "lattice" in p else p["wooddk"]
            a[160:226, x0:x0 + 2] = p["wooddk"]
            a[160:226, x0 + 48:x0 + 50] = p["wooddk"]
            a[164:226, x0 + 8:x0 + 44] = p["inside"]
            nc = rgb(p["noren"][i])
            for j in range(3):
                a[164:192, x0 + 8 + j * 12:x0 + 19 + j * 12] = nc
            put(a, ellipse(8, 8) & ~ellipse(8, 8)[::-1] | edge(ellipse(8, 8)), x0 + 22, 172, p["crest"])
            a[164, x0 + 6:x0 + 46] = p["wooddk"]
            a[226:230, x0:x0 + 96] = p["step"]
            a[229, x0:x0 + 96] = p["wooddk"]
        a[230:270] = np.where((bayer(40, 480) < .5 + (yy[230:270] - 230) / 120)[..., None], p["st1"], p["st0"])
        # the lanterns' wire
        for x in range(480):
            a[int(24 + 18 * math.sin(math.pi * x / 480)), x] = p["wire"]
        # the cat's cushion
        cx, cy = self.CAT
        put(a, rrect(24, 5, 2), cx - 3, cy + 22, p["cush"])
        a[cy + 22, cx - 1:cx + 19] = p["cushhi"]
        # the board for the time
        bx, by, bw, bh = self.BOARD
        a[158:by, bx + 5] = p["wooddk"]
        a[158:by, bx + bw - 6] = p["wooddk"]
        a[by:by + bh, bx:bx + bw] = p["rim"]
        a[by + 1:by + bh - 1, bx + 1:bx + bw - 1] = p["board"]
        return a

    def cat(self, a, t, kind, dt, caps):
        p = self.p
        x0, y0 = self.CAT
        n_up = 2 if kind == "right" and dt < 1.6 else 1
        paw = 0
        if kind in (None, "key", "del") and int(t / .6) % 2:
            paw = 2
        if any(k <= t < k + .1 for k in KEYS1 + KEYS2):
            paw = 3
        m = np.zeros((32, 26), bool)
        ox, oy = 3, 4
        put(m, ellipse(16, 14), ox + 1, oy + 12, True)
        put(m, ellipse(16, 13), ox, oy + 2, True)
        ear = np.array([[1, 0, 0, 0], [1, 1, 0, 0], [1, 1, 1, 0], [1, 1, 1, 1]], bool)
        hooded = kind == "wrong" and .35 <= dt < 2.0
        if not hooded:
            put(m, ear, ox + 2, oy - 1, True)
            put(m, ear[:, ::-1], ox + 10, oy - 1, True)
        paws = [(ox + 15, oy + 4 + paw)] + ([(ox - 5, oy + 4)] if n_up == 2 else [])
        for px, py in paws:
            put(m, ellipse(6, 6), px, py, True)
            put(m, np.ones((6, 3), bool), px + (1 if px > ox else 2), py + 4, True)
        if n_up == 1:
            put(m, ellipse(5, 4), ox + 2, oy + 19, True)
        c = np.zeros((32, 26, 3), np.uint8)
        c[m] = p["w"]
        put(c, ellipse(7, 5) & m[oy + 2:oy + 7, ox + 1:ox + 8], ox + 1, oy + 2, p["c"])
        put(c, ellipse(5, 5) & m[oy + 14:oy + 19, ox + 10:ox + 15], ox + 10, oy + 14, p["b"])
        c[oy + 13:oy + 15, ox + 2:ox + 15][m[oy + 13:oy + 15, ox + 2:ox + 15]] = p["r"]
        put(c, ellipse(3, 3), ox + 7, oy + 15, p["y"])
        happy = kind == "right" and dt < 1.6
        for ex in (ox + 4, ox + 10):
            if happy:
                c[oy + 7, ex] = p["e"]
                c[oy + 6, ex + 1] = p["e"]
                c[oy + 7, ex + 2] = p["e"]
            elif hooded:
                c[oy + 8, ex:ex + 2] = p["e"]
            else:
                c[oy + 6:oy + 8, ex:ex + 2] = p["e"]
        c[oy + 9, ox + 7:ox + 9] = p["pk"]
        c[oy + 10, ox + 6] = p["e"]
        c[oy + 10, ox + 9] = p["e"]
        c[oy + 11, ox + 7:ox + 9] = p["e"]
        c[oy + 8, ox + 2] = p["pk"]
        c[oy + 8, ox + 13] = p["pk"]
        if not hooded:
            c[oy + 1, ox + 3] = p["pk"]
            c[oy + 1, ox + 12] = p["pk"]
        if hooded:
            hood = np.zeros((32, 26), bool)
            put(hood, ellipse(20, 16), ox - 2, oy - 1, True)
            hood[oy + 6:] = False
            face = np.zeros((32, 26), bool)
            put(face, ellipse(12, 10), ox + 2, oy + 4, True)
            hood &= ~face
            put(hood, np.ones((3, 2), bool), ox - 1, oy + 6, True)
            put(hood, np.ones((3, 2), bool), ox + 15, oy + 6, True)
            c[hood] = p["hood"]
            m |= hood
        c[edge(m)] = p["o"]
        if hooded:
            c[edge(hood) & ~edge(m)] = p["o"]
        sub = a[y0 - oy:y0 - oy + 32, x0 - ox:x0 - ox + 26]
        sub[m] = c[m]

    def frame(self, t):
        p = self.p
        a = self.bg.copy()
        n, (kind, at), caps = state(t)
        dt = t - at
        times = keytimes(t)
        lit = n
        if kind == "right":
            lit = min(self.N, n + int(dt / .03))
        if kind == "wrong":
            was = len(keytimes(WRONG - .01))
            lit = was if dt < .3 or (dt < .75 and int(dt / .075) % 2) else 0
        for i, (x, y) in enumerate(zip(self.lx, self.ly, strict=True)):
            on = i < lit
            flare = on and i < len(times) and t - times[i] < .08 and kind == "key"
            if on and p["halo"] is not None:
                g = ellipse(23, 23) & (bayer(23, 23) < (.75 if flare else .5))
                sub = a[y - 5:y + 18, x - 11:x + 12]
                hm = g[:sub.shape[0], :sub.shape[1]] & (sub.sum(axis=2) < 180)
                sub[hm] = p["halo"]
            a[y - 3:y, x] = p["wire"]
            pal = {"k": p["k"], "p": p["lp"] if on else p["up"], "r": p["lr"] if on else p["ur"],
                   "h": (p["lh"] if on else p["up"])}
            if flare:
                pal["p"] = p["lh"]
            blit(a, CHOCHIN, x - 4, y, pal)
        if kind == "del" and dt < .35:
            x, y = self.lx[n], self.ly[n]
            for j in range(2):
                yy = y - 2 - int(dt / .06) - j * 2
                a[yy, x - 1 + j * 2] = rgb("8a8a96")
        self.cat(a, t, kind, dt, caps)
        if kind == "wrong" and .15 <= dt < 1.9:
            rng = np.random.default_rng(11)
            for _ in range(220):
                x, y, sp = rng.integers(0, 480), rng.integers(0, 270), 220 + rng.integers(0, 80)
                yy = int(y + dt * sp) % 270
                xx = int(x - dt * sp * .25) % 480
                for k in range(3):
                    if 0 <= yy - k * 2 < 270:
                        a[yy - k * 2, (xx + k) % 480] = p["rain"]
        if kind == "right":
            for j, (x, t0, top) in enumerate(((120, .15, 46), (340, .45, 36), (232, .75, 58))):
                u = dt - t0
                if 0 <= u < .35:
                    yy = int(226 - (226 - top) * ease(u / .35))
                    a[yy:yy + 3, x] = rgb(p["fw"][j][0])
                elif .35 <= u < 1.15:
                    v = (u - .35) / .8
                    r = 2 + 18 * ease(v * 1.4)
                    col = rgb(p["fw"][j][min(int(v * 3), 2)])
                    for k in range(16):
                        ang = k * math.pi / 8 + j
                        px, py = int(x + math.cos(ang) * r), int(top + math.sin(ang) * r + v * 6)
                        if 0 <= px < 480 and 0 <= py < 270:
                            a[py, px] = col
                            if v < .6:
                                qx, qy = int(x + math.cos(ang) * r * .7), int(top + math.sin(ang) * r * .7 + v * 6)
                                a[qy, qx] = rgb(p["fw"][j][1])
        img = up(a, self.S)
        bx, by, bw, bh = self.BOARD
        cx = (bx + bw / 2) * 4
        text(img, CLOCK, int(cx), by * 4 + 14, p["btext"], 2, "m")
        text(img, DATE, int(cx), by * 4 + 52, p["dtext"], 1, "m")
        if caps:
            tx, ty = int(cx) - 30, (by + bh) * 4 + 8
            img[(by + bh) * 4:ty, int(cx) - 1:int(cx) + 1] = p["rim"]
            img[ty:ty + 26, tx:tx + 60] = p["tag"]
            text(img, "CAPS", int(cx), ty + 6, p["ttext"], 1, "m")
        if kind == "right" and dt >= 1.5:
            for i in range(8):
                d = abs(i - 3.5) * .06
                u = ease((dt - 1.5 - d) / .45)
                cut = int(H * (1 - u)) // 4 * 4
                img[cut:, i * 240:(i + 1) * 240] = self.desk[cut:, i * 240:(i + 1) * 240]
                if 0 < cut < H:
                    img[max(cut - 8, 0):cut, i * 240:(i + 1) * 240] = rgb(p["noren"][i % 5])
        return img


CONCEPTS = {"tamago": Tamago, "dmg": Dmg, "matsuri": Matsuri}


LK = (("tamago", "a virtual-pet toy: the kitten Tama eats a grain of rice per key, faints at a wrong word, jumps and the screen opens"),
      ("dmg", "a Game Boy screen at 4x: a tanuki guard at a torii, a heart per key, he bows, the gate slides open"),
      ("matsuri", "a festival street: a lantern lit per key, a sun shower or rain and the cat's hood, fireworks"))
NOTE = ("Drawn frame by frame from the lock's own timeline by tools/lk-options.py (options, not yet in gtklock): idle, Caps Lock on, a try "
        "typed, two deletes, Enter: wrong; Caps Lock off, the right one, the unlock onto the desktop. 1920 by 1080, 14.4 s; the png at 6.2 s, "
        "the fullest frame. The pick becomes the real lock (sa31); reduced motion keeps every state, without the idle loops.")


def picker(hi):
    hi = pathlib.Path(hi)
    path = hi / "picker.json"
    entries = json.loads(path.read_text())
    at = min([i for i, e in enumerate(entries) if e["set"] in ("L", "L2", "LK")] + [len(entries)])
    for e in entries:
        if e["set"] in ("L", "L2"):
            for o in e["options"]:
                for f in o["files"]:
                    (hi / f).unlink(missing_ok=True)
    entries = [e for e in entries if e["set"] not in ("L", "L2", "LK")]
    entries.insert(at, {"set": "LK", "title": "The lock: four cute ones", "kind": "motion", "provisional": 3, "moods": ["dark", "light"],
                        "options": [{"n": n, "name": name, "text": text,
                                     "files": [f"LK-{n}-{m}.{x}" for m in ("dark", "light") for x in ("mp4", "png")]}
                                    for n, (name, text) in enumerate(LK, 1)], "note": NOTE})
    path.write_text(json.dumps(entries, ensure_ascii=False, indent=1) + "\n")


def main():
    if sys.argv[1] == "picker":
        return picker(sys.argv[2])
    concept, mood, mp4, png = sys.argv[1:5]
    c = CONCEPTS[concept](mood)
    if mp4 == "-":
        stem = pathlib.Path(png)
        for tt in sys.argv[5:]:
            Image.fromarray(c.frame(float(tt))).save(stem.with_name(f"{stem.stem}-{tt}.png"))
        return
    ff = subprocess.Popen(["ffmpeg", "-nostdin", "-loglevel", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}",
                           "-r", str(FPS), "-i", "-", "-c:v", "libx264", "-preset", "slow", "-crf", "18", "-tune", "animation",
                           "-pix_fmt", "yuv420p", "-movflags", "+faststart", mp4], stdin=subprocess.PIPE)
    for i in range(int(END * FPS)):
        ff.stdin.write(c.frame(i / FPS).tobytes())
    ff.stdin.close()
    ff.wait()
    if hasattr(c, "reset"):
        c.reset()
    Image.fromarray(c.frame(STILL)).save(png, optimize=True)


if __name__ == "__main__":
    main()

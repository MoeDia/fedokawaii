#!/usr/bin/env python3
"""tools/build-lock.py — the lock's pictures, per mood, from art/lock.txt (the design he approved, S166, refined
S171: v9-spec 6): the dark one a night sky with one stone lantern alone in its middle, the light one a day sky
with one sun. No clock, no words, no frame. In the screen's own pixels (1920 × 1080, drawn 1:1).

  lock-scene.png    the ground (the sky's stars are the lock's own: lock-scene.txt's `sky`); light: the sun on it
  lock-lantern.png  dark: the lantern's strip — its four flames, 6 a second, on its two heights 6 px apart
                    (it rises and falls slowly): 24 frames 90 × 114
  lock-opens.png     dark: the right password's — the flame filling the light box, five frames 42 × 24
  lock-typed.png    what a typed key lights: dark, the star and its flash (two frames 14 × 14); light, the
                    bird's two wing beats (18 × 8)
  lock-scene.txt    where each goes, for kawa-lockmod
  saver-wall.png    the same scene asleep, for kawa-saver: the night's stars still (kawa-lockmod's sky_make: the
                    same numbers), the lantern dimmed and sunk, its light out but for an ember; light: the sun a ring
  saver-ember.png   dark: the ember, one of the lantern's pixels, four steps of its slow pulse
  saver-scene.txt   where each goes, for kawa-saver (a `plain` scene: src/kawa-saver/world.h)

    python3 tools/build-lock.py [--art DIR]     DIR: the folder of dark/ and light/ (default the repository's)
Needs python3-pillow. Nothing reads the clock: the same grids give the same bytes."""
import argparse
import pathlib

from PIL import Image, ImageDraw

ROOT = pathlib.Path(__file__).resolve().parent.parent
W, H = 1920, 1080
K = 6                                      # the lantern's pixel on the screen
BOB = 6                                    # how far it rises and falls: one of its pixels
FLAME_MS, BOB_FRAMES = 167, 12             # a flame's frame; frames at each height (2 s)
BOX = (4, 6, 7, 4)                         # the light box in the lantern's cells: x, y, w, h
# design v9's colours (v9-spec 2 and 6; the stills' own pixels)
INK = {
    "dark": {"ground": "100e0d", "lit": "8c7c60", "shade": "685c46", "edge": "e7cfa1", "box": "482414",
             "flame": "eb5324", "tip": "e2b540", "star": "423b32", "star_hi": "685e4e", "typed": "fff4d6", "caps": "eb5324"},
    "light": {"ground": "f0ead6", "sun": "ce481e", "bird": "343e3c", "caps": "ce481e"},
}
STARS, CLEAR = 54, 230                     # the night's stars; none this near the middle
TYPED_MIN, TYPED_APART, FLASH_MS = 210, 150, 300   # a typed star: from the middle, from the others; its flash
GATHER_MS, FILL_MS = 500, 40               # the right one: the stars travel in; a frame of the flame filling the box
SHAKE, SHAKE_MS = 6, 80                    # the wrong one: the middle one lantern's pixel left, then right, each this long
SUN_R = 78
ASLEEP = {"lit": "564c3c", "shade": "40382c", "edge": "786a54"}   # the lantern's stone with its light out
EMBER, EMBER_MS = ("eb5324", "b5421e", "7f3118", "b5421e"), 900   # its ember's pulse: steps, never a fade
EMBER_AT = (7, 9)                          # …in the lantern's cells: the box's floor, its middle
RING = 12                                  # the sun asleep: a ring this thick


def rgb(h):
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def grids():
    out, cur = {}, None
    for line in (ROOT / "art/lock.txt").read_text(encoding="utf-8").splitlines():
        if line.startswith("@"):
            cur = out.setdefault(line[1:], [])
        elif cur is not None and line and set(line) <= set("#."):
            cur.append(line)
    return out


def lantern(g, ink, flame, dy):
    """one frame: the lantern dy px down in its 90 × (108 + BOB) cell, its light box dark, flame N in it"""
    rows = g["lantern"]
    im = Image.new("RGBA", (len(rows[0]) * K, len(rows) * K + BOB), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    bx, by, bw, bh = BOX
    d.rectangle((bx * K, by * K + dy, (bx + bw) * K - 1, (by + bh) * K - 1 + dy), fill=rgb(ink["box"]) + (255,))
    for y, row in enumerate(rows):
        for x, c in enumerate(row):
            if c == "#":
                col = ink["edge"] if y == 3 and x < 9 else ink["lit"] if x < 9 else ink["shade"]
                d.rectangle((x * K, y * K + dy, x * K + K - 1, y * K + K - 1 + dy), fill=rgb(col) + (255,))
    if flame is None:                      # (asleep: no flame)
        return im
    f = g[f"flame-{flame + 1}"]
    fx, fy = bx + (bw - 3) // 2, by + bh - 3          # (the flame on the box's floor, in its middle)
    for y, row in enumerate(f):
        for x, c in enumerate(row):
            if c == "#":
                col = ink["tip"] if y == 0 else ink["flame"]
                d.rectangle(((fx + x) * K, (fy + y) * K + dy, (fx + x) * K + K - 1, (fy + y) * K + K - 1 + dy), fill=rgb(col) + (255,))
    return im


def sky(n, clear):
    """the night's stars as kawa-lockmod places them (sky_make): x, y, size, the brighter ones"""
    r, out, tries = 0x9E3779B9, [], 0

    def step(r):
        r ^= (r << 13) & 0xFFFFFFFF
        r ^= r >> 17
        r ^= (r << 5) & 0xFFFFFFFF
        return r
    while len(out) < n and tries < 4000:
        tries += 1
        r = step(r)
        x = r % (W - 3)
        r = step(r)
        y = r % (H - 3)
        r = step(r)
        if (x - W // 2) ** 2 + (y - H // 2) ** 2 < clear * clear:
            continue
        out.append((x, y, 2 + r % 2, len(out) % 10 == 4))
    return out


def strip(frames):
    w, h = frames[0].size
    im = Image.new("RGBA", (w * len(frames), h), (0, 0, 0, 0))
    for i, f in enumerate(frames):
        im.paste(f, (i * w, 0))
    return im


def fill(ink):
    """the right password's: the flame growing to fill the light box — five frames: a cell wider either side
    twice, then the box's top row too, the top row of what is lit gold"""
    _, _, bw, bh = BOX
    out = []
    for k in range(5):
        im = Image.new("RGBA", (bw * K, bh * K), rgb(ink["box"]) + (255,))
        d = ImageDraw.Draw(im)
        x0, x1 = max(0, 2 - k), min(bw - 1, 4 + k)
        y0 = 1 if k < 3 else 0
        for y in range(y0, bh):
            for x in range(x0, x1 + 1):
                d.rectangle((x * K, y * K, x * K + K - 1, y * K + K - 1), fill=rgb(ink["tip"] if y == y0 else ink["flame"]) + (255,))
        out.append(im)
    return strip(out)


def cut(rows, col, size=None):
    w, h = size or (len(rows[0]), len(rows))
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    ox, oy = (w - len(rows[0])) // 2, (h - len(rows)) // 2
    for y, row in enumerate(rows):
        for x, c in enumerate(row):
            if c == "#":
                im.putpixel((ox + x, oy + y), rgb(col) + (255,))
    return im


def build(d, mood, g):
    ink = INK[mood]
    scene = Image.new("RGB", (W, H), rgb(ink["ground"]))
    out = [f"size {W} {H}", f"ground {ink['ground']}", "words 1000 1040   # (what the system says on the way: one line, low)",
           f"shake {SHAKE} {SHAKE_MS}   # the wrong one: the middle left, then right, once",
           f"caps {ink['caps']}   # a key's mark while Caps Lock is on: the accent"]
    if mood == "dark":
        frames = [lantern(g, ink, i % 4, BOB if i < BOB_FRAMES else 0) for i in range(2 * BOB_FRAMES)]
        lw, lh = frames[0].size
        lx, ly = (W - lw) // 2, (H - (lh - BOB)) // 2 - BOB // 2
        strip(frames).save(d / "lock-lantern.png", optimize=True)
        fill(ink).save(d / "lock-opens.png", optimize=True)
        fw, fh = len(g["star-flash"][0]), len(g["star-flash"])
        strip([cut(g["star-typed"], ink["typed"], (fw, fh)), cut(g["star-flash"], ink["typed"])]).save(d / "lock-typed.png", optimize=True)
        bx, by, bw, bh = BOX
        out += [f"sky {STARS} {CLEAR} {ink['star']} {ink['star_hi']}   # the night's stars: how many, none this near the middle, their ink, a brighter one's",
                f"anim lantern {lx} {ly} {lw} {lh} {len(frames)} {FLAME_MS}   # lock-lantern.png: the lantern alone, its flame, rising and falling",
                f"typed {fw} {fh} 2 {TYPED_MIN} {TYPED_APART} {FLASH_MS}   # lock-typed.png: a key's star and its flash; from the middle, from the others, the flash's ms",
                f"gather {W // 2} {ly + BOB + (by + bh - 2) * K} {GATHER_MS}   # the right one: the stars travel into the flame",
                f"opens {lx + bx * K} {ly + BOB + by * K} {bw * K} {bh * K} 5 {FILL_MS} {GATHER_MS}   # lock-opens.png: then the flame fills the light box"]
    else:
        ImageDraw.Draw(scene).ellipse((W // 2 - SUN_R, H // 2 - SUN_R, W // 2 + SUN_R - 1, H // 2 + SUN_R - 1), fill=rgb(ink["sun"]))
        bw, bh = len(g["bird-up"][0]), len(g["bird-up"])
        strip([cut(g["bird-up"], ink["bird"]), cut(g["bird-down"], ink["bird"], (bw, bh))]).save(d / "lock-typed.png", optimize=True)
        out += [f"typed {bw} {bh} 2 {TYPED_MIN} {TYPED_APART} 0 400   # lock-typed.png: a key's bird, its two wing beats (400 ms a beat); from the middle, from the others",
                f"gather {W // 2} {H // 2} {GATHER_MS}   # the right one: the birds fly into the sun",
                f"plate {W // 2} {H // 2} {SUN_R + SHAKE}   # what shakes: the sun's disc"]
    scene.save(d / "lock-scene.png", optimize=True)
    # asleep (kawa-saver)
    wall = Image.new("RGB", (W, H), rgb(ink["ground"]))
    dw = ImageDraw.Draw(wall)
    zz = [f"size {W} {H}", "wall saver-wall.png   # the lock's scene asleep", "plain   # nothing but it and its strips; it comes as the lock's scroll"]
    if mood == "dark":
        for x, y, size, hi in sky(STARS, CLEAR):
            dw.rectangle((x, y, x + size - 1, y + size - 1), fill=rgb(ink["star_hi" if hi else "star"]))
        wall.paste(lantern(g, dict(ink, **ASLEEP), None, BOB), (lx, ly), lantern(g, ink, None, BOB))
        ex, ey = lx + EMBER_AT[0] * K, ly + BOB + EMBER_AT[1] * K
        dw.rectangle((ex, ey, ex + K - 1, ey + K - 1), fill=rgb(EMBER[0]))
        strip([Image.new("RGBA", (K, K), rgb(c) + (255,)) for c in EMBER]).save(d / "saver-ember.png", optimize=True)
        zz.append(f"anim saver-ember.png {ex} {ey} {K} {K} {len(EMBER)} {EMBER_MS}   # the ember's slow pulse")
    else:
        dw.ellipse((W // 2 - SUN_R, H // 2 - SUN_R, W // 2 + SUN_R - 1, H // 2 + SUN_R - 1), fill=rgb(ink["sun"]))
        dw.ellipse((W // 2 - SUN_R + RING, H // 2 - SUN_R + RING, W // 2 + SUN_R - 1 - RING, H // 2 + SUN_R - 1 - RING), fill=rgb(ink["ground"]))
    wall.save(d / "saver-wall.png", optimize=True)
    (d / "saver-scene.txt").write_text(
        "# saver-scene.txt — for kawa-saver: tools/build-lock.py wrote it (design v9: the lock asleep); in the screen's pixels.\n"
        + "\n".join(zz) + "\n", encoding="utf-8")
    (d / "lock-scene.txt").write_text(
        "# lock-scene.txt — for kawa-lockmod: tools/build-lock.py wrote it (design v9: v9-spec 6); in the screen's pixels.\n"
        + "\n".join(out) + "\n", encoding="utf-8")
    print(f"{mood}: {len(out)} lines")


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description="the lock's pictures, from art/lock.txt")
    ap.add_argument("--art", type=pathlib.Path, default=ROOT / "configs/home/.local/share/fedokawaii")
    args = ap.parse_args()
    for m in ("dark", "light"):
        (args.art / m).mkdir(parents=True, exist_ok=True)
        build(args.art / m, m, grids())

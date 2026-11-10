#!/usr/bin/env bash
# tools/regress/lock-geometry.sh — never again (r28 s82a: the lock's polish pass; the box under his line had 2 px
# of air below it and 3 at its sides): the lock (LK-2) and the greeter, both moods, measured from the shipped
# scene (lock-scene.png / greet-scene.png, the scene's own pixels, 4× on 1080p) and its lock-scene.txt —
#   · the Game Boy screen centred on the scene within half a pixel; the bezel too, its margins (rim to the
#     recess's lip) the same left and right, top and bottom
#   · the box: the same air left, right and below; inside, the same air left of the hearts, over the words,
#     between the words and the hearts and under the hearts; the words' ink from the hearts' left (or a pixel in)
#   · the lamp centred in the left margin within half a pixel, its centre 30 % down the scene
#   · the layout's label from the screen's left edge, centred in the bottom margin within a pixel
#   · the greeter's scene the lock's, but for its words
#   bash tools/regress/lock-geometry.sh
# Exit 0 held · 1 broken (said)
set -u
here=$(cd "$(dirname "$0")" && pwd)
python3 -I -B - "$here/../../configs" <<'PYEOF'
import sys
import numpy as np
from PIL import Image
cf = sys.argv[1]
bad = []
def chk(ok, what):
    if not ok: bad.append(what)
def load(d, pre):
    t = {}
    for ln in open(f"{d}/{pre}-scene.txt"):
        w = ln.split("#")[0].split()
        if w: t[w[0]] = w[1:]
    return np.array(Image.open(f"{d}/{pre}-scene.png").convert("RGB")).astype(int), t
def ink(a, bg):                      # the box of what is not bg, inclusive (x0, y0, x1, y1)
    ys, xs = np.nonzero(np.any(a != bg, -1))
    return xs.min(), ys.min(), xs.max(), ys.max()
for mood in ("dark", "light"):
    lk = f"{cf}/home/.local/share/fedokawaii/{mood}"
    for d, pre in ((lk, "lock"), (f"{cf}/setup/greeter/{mood}", "greet")):
        s, t = load(d, pre)
        n = f"{pre} {mood}"
        SW, SH = map(int, t["size"])
        gx, gy, gw, gh = map(int, t["glass"])
        chk(abs(gx + (gw - 1) / 2 - (SW - 1) / 2) <= .5 and abs(gy + (gh - 1) / 2 - (SH - 1) / 2) <= .5,
            f"{n}: the screen {gx},{gy} {gw}×{gh} off the scene's middle")
        body = s[gy + 40, gx - 5]                        # the lacquer, in the left margin
        ys, xs = np.nonzero(np.all(s == body, -1))
        bx0, by0, bx1, by1 = xs.min() - 1, ys.min() - 1, xs.max() + 1, ys.max() + 1   # with the rims
        L, R, T, B = gx - 1 - bx0, bx1 - (gx + gw), gy - 1 - by0, by1 - (gy + gh)
        chk(L == R and T == B, f"{n}: the bezel's margins left {L} right {R} top {T} bottom {B}")
        chk(abs((bx0 + bx1) / 2 - (SW - 1) / 2) <= .5 and abs((by0 + by1) / 2 - (SH - 1) / 2) <= .5,
            f"{n}: the bezel {bx0}–{bx1} × {by0}–{by1} off the middle")
        mark = np.array([int(t["caret"][0][i:i + 2], 16) for i in (0, 2, 4)])
        scr = s[gy:gy + gh, gx:gx + gw]
        dark = np.all(scr == mark, -1)
        rows = [y for y in range(gh // 2, gh) if dark[y, 3:gw - 3].all()]   # (the night sky is dark too)
        top, bot = rows[0], rows[-1]
        cols = [x for x in range(gw) if dark[top:bot + 1, x].all()]
        lft, rgt = cols[0], cols[-1]
        chk(lft == gw - 1 - rgt == gh - 1 - bot, f"{n}: the box's air left {lft} right {gw - 1 - rgt} below {gh - 1 - bot}")
        paper = scr[top + 3, lft + 3]                    # inside its two lines
        sx, sy, sw, sh, sn = map(int, t["says"])
        strip = np.array(Image.open(f"{d}/{pre}-says.png").convert("RGB")).astype(int)
        boxes = [ink(strip[:, i * sw:(i + 1) * sw], paper) for i in range(sn)]
        x0 = min(b[0] for b in boxes) + sx - gx          # (a glyph's own bearing: W's ink a pixel in)
        y0, y1 = min(b[1] for b in boxes) + sy - gy, max(b[3] for b in boxes) + sy - gy
        mx, my, _, _ = (int(v) for v in t["row"])
        mw, mh = map(int, t["marks"][:2])
        hb = ink(np.array(Image.open(f"{d}/{pre}-marks.png").convert("RGBA"))[..., 3:], 0)
        hx0, hy0, hy1 = mx - mw // 2 + hb[0] - gx, my - mh // 2 + hb[1] - gy, my - mh // 2 + hb[3] - gy
        airs = (hx0 - (lft + 3), y0 - (top + 3), hy0 - y1 - 1, (bot - 3) - hy1)
        chk(len(set(airs)) == 1, f"{n}: inside the box: left of the hearts {airs[0]}, over the words {airs[1]}, "
            f"between them and the hearts {airs[2]}, under the hearts {airs[3]}")
        chk(x0 - hx0 in (0, 1), f"{n}: the words' ink from {x0}, the hearts' from {hx0}")
        lx, ly, lw, lh = map(int, t["lamp"])
        chk(abs(lx + lw // 2 - (bx0 + gx - 1) / 2) <= .5, f"{n}: the lamp's centre {lx + lw // 2}, the margin's {(bx0 + gx - 1) / 2}")
        chk(ly + lh // 2 == SH * 3 // 10, f"{n}: the lamp's centre row {ly + lh // 2}, not 30 % down")
        ax, ay, aw, ah = map(int, t["layout"])
        above, below = ay - (gy + gh + 1), by1 - 1 - (ay + ah - 1)
        chk(ax == gx and abs(above - below) <= 1, f"{n}: the label at {ax} (the screen {gx}), {above} rows over it, {below} under")
        if pre == "lock":
            lock = s
        else:
            diff = np.any(s != lock, -1)
            diff[gy + top + 3:gy + bot - 2, gx + lft + 3:gx + rgt - 2] = False
            chk(not diff.any(), f"{n}: differs from the lock's outside its words ({diff.sum()} px)")
for b in bad: print("lock-geometry:", b)
print(f"lock-geometry: {'broken' if bad else 'held'} (lock and greeter, dark and light)")
sys.exit(1 if bad else 0)
PYEOF

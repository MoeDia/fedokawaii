"""The woven ground (S188), a pair of the wallpaper pack: nothing on it. 640 x 360 art pixels shown 3x (1920 x 1080).

One even weave: each thread one to three steps from the theme's ground, 3 px a thread, seed 2 - the default wallpaper,
the lock's and the screensaver's ground until S206.1 put the desk's solid colour there (DESK, tools/build-themes.py);
the weave stays in the pack. The names stay kanji-night / kanji-day (the key a saved choice is kept under).
Call: python3 tools/kanji.py OUTDIR  (writes kanji-night.png and kanji-day.png)"""
import random
import sys
from PIL import Image
# the grounds: night the lock's warm black, day the paper; k: which way a thread leaves the ground
PAL = dict(night=((18, 16, 15), 1), day=((241, 235, 215), -1))
def make(kind, seed=2, w=640, h=360):
    base, k = PAL[kind]
    rs = random.Random(seed)
    row = [rs.choice((0, 0, 1, 2, 3)) * k for _ in range(h)]
    col = [rs.choice((0, 0, 1, 2, 3)) * k for _ in range(w)]
    im = Image.new("RGB", (w, h))
    px = im.load()
    for y in range(h):
        for x in range(w):
            a = row[y] if (x + y) % 2 == 0 else col[x]
            px[x, y] = tuple(max(0, min(255, v + a)) for v in base)
    return im
if __name__ == "__main__":
    for k in PAL:
        make(k).save(f"{sys.argv[1]}/kanji-{k}.png")

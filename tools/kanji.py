"""The default wallpapers: one kanji, 灯 (a lamp, a light), on a flat ground. 320 x 180 art pixels, shown 6x (1920 x 1080).

The character is Sumi UI 16's own glyph (SumiUI16.ttf, drawn at 16 px), taken dot for dot; each dot is 4 art
pixels (24 px on a 1080p screen), centred. Nothing else on the picture. To change the character: put its rows below.
Call: python3 tools/kanji.py OUTDIR  (writes kanji-night.png and kanji-day.png)"""
import importlib.util
import pathlib
import sys
from PIL import Image
GLYPH = """\
....#..........
....#..........
....#..########
....#..#...#...
..#.#..#...#...
..#.#.#....#...
..#.#.#....#...
.#..#......#...
....#......#...
....##.....#...
...#..#....#...
...#..#....#...
..#....#...#...
..#....#...#...
.#.........#...
#.........##...""".split("\n")
W, H, DOT = 320, 180, 4
# The kanji's ink is the theme's own (tools/wada-palette.py, what the bar is drawn in): the bar's text by night, the
# accent by day. The grounds sit a step off the bar's: night the lock's warm black (tools/build-lock.py), day the paper.
_s = importlib.util.spec_from_file_location("wada_palette", pathlib.Path(__file__).with_name("wada-palette.py"))
_w = importlib.util.module_from_spec(_s)
_s.loader.exec_module(_w)
_P = _w.palette()[0]
def rgb(h):
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))
PAL = dict(day=((241, 235, 215), rgb(_P["light"]["accent"])), night=((16, 14, 13), rgb(_P["dark"]["text"])))
def make(kind):
    ground, ink = PAL[kind]
    im = Image.new("RGB", (W, H), ground)
    px = im.load()
    x0 = (W - len(GLYPH[0]) * DOT) // 2
    y0 = (H - len(GLYPH) * DOT) // 2
    for y, row in enumerate(GLYPH):
        for x, c in enumerate(row):
            if c == "#":
                for j in range(DOT):
                    for i in range(DOT):
                        px[x0 + x * DOT + i, y0 + y * DOT + j] = ink
    return im
if __name__ == "__main__":
    for k in PAL:
        make(k).save(f"{sys.argv[1]}/kanji-{k}.png")

"""The menacing joker (owner, 10 Dec 20:39): chunkier, game-like pixel art, 100 x 140 art px (x3 on screen).
Smooth pieces at 8x -> majority per cell -> shade, engrave, outline; face, bells, smoke by hand."""
import math, subprocess, os
import numpy as np
from PIL import Image
from j2 import catmull, tube, circle, ellipse, flap, steps

HERE = os.path.dirname(os.path.abspath(__file__))
W, H, K = 112, 156, 8
OX, OY = 6, 8           # the figure's place on the larger card

def hx(s): return np.array([int(s[i:i + 2], 16) for i in (0, 2, 4)], np.uint8)

# darker, older inks: highlight, base, shade, deep
RAMP = {
    'red':    ['e0624a', 'b8302a', '82201f', '4f1416'],
    'blue':   ['5a7fc0', '2f4f94', '1f3466', '141f40'],
    'yellow': ['f0cf6a', 'cf9e34', '946a22', '5c3f16'],
    'green':  ['6fa860', '3f7448', '29502f', '17301e'],
    'skin':   ['f4ead2', 'dcc9a2', 'b09a72', '7a6448'],
    'face':   ['fbf4e4', 'ece1c8', 'c8b896', '8f7c5c'],
}
OUT = hx('140c0a')
PAPER = hx('e9dcba')

PIECES, TIPS = [], []
def add(name, fam, polys): PIECES.append((name, fam, polys))
def add_flap(name, fam, base, tip, width, curl=0.3, hook=0.25, bell=True):
    polys, end = flap(base, tip, width, curl, hook)
    add(name, fam, polys)
    if bell: TIPS.append(end)

HEAD = (51, 40)

def hand(cx, cy, ang, spread=0.42, L=6.0, r=3.4):
    """an open hand: a palm and five long fingers fanned round ang (radians)"""
    polys = [ellipse(cx, cy, r, r * 1.1, ang)]
    for i, k in enumerate((-2, -1, 0, 1, 2)):
        a = ang + k * spread * 0.5
        ln = L * (0.75 if k in (-2,) else 1.0) * (0.9 if abs(k) == 2 else 1)
        if k == -2:   # the thumb, lower and wider
            a = ang - 1.25
        x0 = cx + math.cos(a) * r * 0.7; y0 = cy + math.sin(a) * r * 0.7
        polys += tube([(x0, y0), (x0 + math.cos(a) * ln, y0 + math.sin(a) * ln)], [1.2, 0.85])
    return polys


def build():
    PIECES.clear(); TIPS.clear()
    # the leg reaching down to the left (blue), a red shoe curling to a point
    add('leg_l', 'blue', tube([(45, 84), (38, 96), (32, 108), (25, 119)], [5.0, 4.4, 3.6, 2.8]))
    add('shoe_l', 'red', tube([(25, 120), (18, 124), (11, 124), (6, 120), (6, 115)], [3.4, 3.0, 2.2, 1.4, 0.8]))
    TIPS.append((6, 113))
    for tip, fam, cu in [((18, 110), 'yellow', 0.4), ((33, 114), 'green', -0.4), ((28, 128), 'blue', -0.3)]:
        add_flap('cuff_l', fam, (25, 117), tip, 3.0, cu, 0.25)
    # the knee raised to the right (yellow), a blue shoe
    add('leg_r', 'yellow', tube([(56, 84), (68, 86), (78, 92), (77, 104), (72, 114)], [5.2, 4.8, 4.2, 3.6, 3.0]))
    add('shoe_r', 'blue', tube([(72, 116), (80, 120), (88, 119), (93, 114), (94, 109)], [3.4, 3.0, 2.2, 1.4, 0.8]))
    TIPS.append((94, 107))
    for tip, fam, cu in [((64, 112), 'red', -0.3), ((82, 106), 'green', 0.4), ((70, 126), 'red', 0.3)]:
        add_flap('cuff_r', fam, (72, 114), tip, 3.0, cu, 0.25)
    # the body: blue chest, yellow side, a seam of brass buttons
    body = catmull([(41, 56), (46, 53), (52, 52), (60, 55), (62, 62), (60, 74), (57, 86), (50, 88), (44, 86), (42, 74), (40, 62), (41, 56)], 6)
    add('body', 'blue', [body])
    side = catmull([(52, 52), (60, 55), (62, 62), (60, 74), (57, 86), (52, 88)], 6)
    add('body_y', 'yellow', [np.vstack([side, [(52, 88), (54, 70), (52, 52)]])])
    # the waist ruff: torn points, wide
    for tip, fam, cu in [((24, 88), 'green', 0.35), ((32, 98), 'red', 0.3), ((44, 102), 'blue', 0.15),
                         ((58, 101), 'green', -0.15), ((70, 97), 'red', -0.3), ((80, 88), 'green', -0.35)]:
        add_flap('ruff', fam, (51, 84), tip, 5.0, cu, 0.28)
    add('belt', 'yellow', tube([(42, 83), (51, 85), (59, 82)], [1.5, 1.6, 1.5]))
    # the arm flung out to the left (red sleeve), the open hand
    add('arm_l', 'red', tube([(43, 58), (33, 64), (24, 66), (18, 62)], [4.0, 3.4, 3.0, 2.6]))
    for tip, fam, cu in [((14, 72), 'blue', 0.3), ((22, 74), 'yellow', 0.35), ((24, 54), 'blue', -0.3)]:
        add_flap('cuff_al', fam, (19, 63), tip, 2.8, cu, 0.25)
    # the arm thrown up over the head (red sleeve), the hand open at the top
    add('arm_r', 'red', tube([(59, 57), (68, 46), (71, 34), (70, 24)], [4.0, 3.5, 3.0, 2.6]))
    for tip, fam, cu in [((60, 30), 'green', 0.35), ((81, 27), 'blue', -0.35), ((79, 37), 'yellow', -0.3)]:
        add_flap('cuff_ar', fam, (70, 29), tip, 2.8, cu, 0.25)
    # the collar: points of red and yellow round the neck
    cols = ['red', 'yellow', 'red', 'green', 'red', 'yellow', 'red']
    for i, ang in enumerate(np.linspace(200, -20, 7)):
        a = math.radians(ang)
        tip = (51 + 18 * math.cos(a), 52 + 18 * math.sin(a) * 0.5 + 5)
        add_flap('collar', cols[i], (51, 51), tip, 5.6, 0.25 if ang > 90 else -0.25, 0.3)
    # the head
    add('face', 'face', [ellipse(HEAD[0], HEAD[1], 8.6, 9.6, 0.0)])
    # the hat: three long points, spikes at the brim
    add_flap('hat_g', 'green', (47, 31), (24, 18), 5.8, 0.5, 0.4)
    add_flap('hat_l', 'red', (45, 33), (19, 38), 6.2, 0.55, 0.4)
    add_flap('hat_t', 'blue', (52, 30), (44, 4), 6.2, -0.6, 0.4)
    add('band', 'red', tube([(42, 33), (51, 30.5), (60, 33)], [2.2, 2.4, 2.2]))


def to_svg():
    out = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{W*K}" height="{H*K}" viewBox="0 0 {W} {H}" shape-rendering="crispEdges">',
           f'<rect width="{W}" height="{H}" fill="rgb(0,0,0)"/>', f'<g transform="translate({OX},{OY})">']
    for i, (name, fam, polys) in enumerate(PIECES):
        pid = i + 1
        for p in polys:
            d = 'M' + ' L'.join(f'{x:.3f},{y:.3f}' for x, y in p) + ' Z'
            out.append(f'<path d="{d}" fill="rgb({pid},0,7)"/>')
    out.append('</g></svg>')
    return '\n'.join(out)


def raster():
    svg = os.path.join(HERE, 'j3.svg'); png = os.path.join(HERE, 'j3-ids.png')
    open(svg, 'w').write(to_svg())
    subprocess.run(['rsvg-convert', '-o', png, svg], check=True)
    a = np.array(Image.open(png).convert('RGB')).astype(np.int32)
    ids = a[..., 0].copy(); ids[a[..., 2] != 7] = 0
    blk = ids.reshape(H, K, W, K).transpose(0, 2, 1, 3).reshape(H, W, K * K)
    n = len(PIECES) + 1
    out = np.zeros((H, W), np.int32)
    for y in range(H):
        for x in range(W):
            cnt = np.bincount(blk[y, x], minlength=n)
            best = 0
            for pid in range(n - 1, 0, -1):
                if cnt[pid] >= 0.40 * K * K: best = pid; break
            else:
                best = int(np.argmax(cnt)) if cnt[1:].sum() >= 0.5 * K * K else 0
            out[y, x] = best
    # lone pixels join their neighbours
    for _ in range(2):
        pad = np.pad(out, 1)
        nb = np.stack([pad[:-2, 1:-1], pad[2:, 1:-1], pad[1:-1, :-2], pad[1:-1, 2:]])
        lone = (nb == out).sum(0) <= 1
        for y, x in zip(*np.nonzero(lone)):
            v, c = np.unique(nb[:, y, x], return_counts=True); out[y, x] = v[np.argmax(c)]
    return out


def paint(ids, paper):
    img = np.zeros((H, W, 3), np.uint8); img[:] = paper
    yy, xx = np.mgrid[0:H, 0:W]
    engr = ((xx + yy) % 3 == 0)              # the engraving: diagonal lines in the half-shade
    for pid in range(1, len(PIECES) + 1):
        m = ids == pid
        if not m.any(): continue
        fam = PIECES[pid - 1][1]
        hi, base, shade, deep = [hx(c) for c in RAMP[fam]]
        dd = steps(m, 1, 1, 8); du = steps(m, -1, -1, 8)
        col = np.zeros((H, W, 3), np.uint8); col[:] = base
        if fam in ('face', 'skin'):
            col[dd <= 2] = shade
            col[dd == 1] = deep
            col[(du == 1) & (dd > 2)] = hi
        else:
            col[(dd >= 3) & (dd <= 4) & engr] = shade
            col[(dd == 2)] = shade
            col[dd == 1] = deep
            col[(du == 1) & (dd > 3)] = hi
        img[m] = col[m]
    pad = np.pad(ids, 1)
    line = np.zeros((H, W), bool)
    for n in (pad[:-2, 1:-1], pad[2:, 1:-1], pad[1:-1, :-2], pad[1:-1, 2:]):
        line |= (n > ids)
    img[line] = OUT
    return img


BELL = [".kk.", "khbk", "kbsk", ".kk."]          # brass bells, 4 px

def bells(img):
    pal = {'k': OUT, 'h': hx('f0cf6a'), 'b': hx('b88a2c'), 's': hx('6b4a18')}
    for (x, y) in TIPS:
        x0 = int(round(x)) - 2 + OX; y0 = int(round(y)) - 2 + OY
        for j, row in enumerate(BELL):
            for i, ch in enumerate(row):
                if ch in pal and 0 <= y0 + j < H and 0 <= x0 + i < W: img[y0 + j, x0 + i] = pal[ch]


# the face: a bone-white mask, burning eyes, a grin full of teeth. 17 wide, centre col 8 = x 51.
FACE = {
 'idle': [
  "....kkkkkkkkk....",
  "..kkfffffffffkk..",
  ".kffbffffffffbfk.",
  ".kfkkffffffkkkfk.",
  "kffkkkkfffkkkkffk",
  "kfkkeekfffkeekkfk",
  "kffkkkkfffkkkkffk",
  "kfffrffffffffrffk",
  "kffrrrffkffrrrffk",
  "kkfffrffkfffrffkk",
  "kkfffffffffffffkk",
  "kfkffkffkffkffkfk",
  ".kfkkkkkkkkkkkfk.",
  ".kfffkffkffkfffk.",
  "..kfffffffffffk..",
  "...kfffffffffk...",
  "....kkfffffkk....",
  "......kkkkk......",
 ],
 'grin': [
  "....kkkkkkkkk....",
  "..kkfffffffffkk..",
  ".kfbbffffffffbbk.",
  ".kkkkkffffkkkkkk.",
  "kfkkkkkfffkkkkkfk",
  "kfkeEEkfffkEEekfk",
  "kffkkkkfffkkkkffk",
  "kfffrffffffffrffk",
  "kkfrrrffkffrrrfkk",
  "kmkffrffkfffrffmk",
  "kmmkkkkkkkkkkkkmk",
  "kmktktktktktktkmk",
  "kfkkmmmmmmmmmmkfk",
  ".kfkmmmmmmmmmkfk.",
  ".kfktktktktktkfk.",
  "..kfkkkkkkkkkfk..",
  "...kkfffffffkk...",
  "......kkkkk......",
 ],
}
FPAL = {'k': OUT, 'f': hx('ece1c8'), 'F': hx('fbf4e4'), 'b': hx('2f4f94'), 'r': hx('b8302a'),
        'e': hx('c9862a'), 'E': hx('e0624a'), 'Y': hx('fff0a0'), 'm': hx('3a0f10'), 't': hx('fbf4e4')}


def face(img, mood):
    rows = FACE['grin' if mood in ('grin', 'flare') else 'idle']
    if mood == 'flare':
        rows = [r.replace('e', 'Y').replace('E', 'Y') for r in rows]
    x0 = HEAD[0] - 8 + OX; y0 = HEAD[1] - 9 + OY
    for j, row in enumerate(rows):
        assert len(row) == 17, (j, len(row))
        if j < 2: continue              # under the band
        for i, ch in enumerate(row):
            if ch in FPAL: img[y0 + j, x0 + i] = FPAL[ch]


def smoke(img, mood):
    """green and violet wisps rising off the open hand"""
    G = [hx('9fe07a'), hx('5fae4a'), hx('2f6a34')]
    V = [hx('b08ad0'), hx('7a5aa0'), hx('4a3468')]
    wisps = [([(12, 52), (8, 44), (13, 36), (9, 28)], G), ([(16, 50), (20, 42), (16, 34), (20, 26), (17, 20)], V),
             ([(8, 56), (3, 48), (5, 40)], V), ([(20, 54), (26, 46), (24, 40)], G)]
    for pts, ramp in wisps:
        c = catmull(pts, 14)
        for k, (x, y) in enumerate(c):
            t = k / len(c)
            col = ramp[0] if t < 0.25 else ramp[1] if t < 0.7 else ramp[2]
            xi, yi = int(round(x)), int(round(y))
            if (t > 0.75) and (xi + yi) % 2:   # the tail breaks up
                continue
            if 0 <= yi < H and 0 <= xi < W and np.all(img[yi, xi] == PAPER):
                img[yi, xi] = col


# ---- the card: old paper, a dark double rule, flourishes, the J
def card_paper():
    rng = np.random.default_rng(7)
    img = np.zeros((H, W, 3), np.int16); img[:] = PAPER
    yy, xx = np.mgrid[0:H, 0:W]
    edge = np.minimum.reduce([xx, yy, W - 1 - xx, H - 1 - yy])
    # age: darker toward the edges, and specks
    img[edge < 3] = hx('d4c29a'); img[edge < 1] = hx('bfa97c')
    speck = rng.random((H, W))
    img[(speck < 0.025) & (edge > 2)] = hx('dccb9f')
    img[(speck < 0.006) & (edge > 2)] = hx('c9b385')
    img = img.astype(np.uint8)
    # the double rule
    R = hx('4a2a1c')
    img[4, 4:W - 4] = R; img[H - 5, 4:W - 4] = R; img[4:H - 4, 4] = R; img[4:H - 4, W - 5] = R
    img[6, 6:W - 6] = R; img[H - 7, 6:W - 6] = R; img[6:H - 6, 6] = R; img[6:H - 6, W - 7] = R
    # a diamond knot on each corner of the inner rule
    for cx, cy in ((6, 6), (W - 7, 6), (6, H - 7), (W - 7, H - 7)):
        for dy in range(-2, 3):
            for dx in range(-2, 3):
                if abs(dx) + abs(dy) <= 2: img[cy + dy, cx + dx] = R
        img[cy, cx] = hx('cf9e34')
    return img


JL = [".rrrrrr",
      "...rrd.",
      "...rrd.",
      "...rrd.",
      "...rrd.",
      "...rrd.",
      "rr.rrd.",
      "rd.rrd.",
      ".rrrd..",
      "..dd...",
      ".......",
      "...r...",
      "..rrr..",
      ".rrrrr.",
      "..rrd..",
      "...d..."]


def index(img):
    pal = {'r': hx('8e2418'), 'd': hx('4f1416')}
    t = np.zeros((len(JL), 7, 3), np.uint8)
    t[:] = 0
    for j, row in enumerate(JL):
        for i, ch in enumerate(row):
            if ch in pal: img[10 + j, 10 + i] = pal[ch]; img[H - 11 - j, W - 11 - i] = pal[ch]


HAND_UP = ["..k.k.k...",
           ".kfkfkfk..",
           ".kfkfkfkk.",
           ".kfkfkfkfk",
           ".kfkfkfkfk",
           ".kfffffkfk",
           "kkfffffffk",
           "kfkffffffk",
           "kffkfffffk",
           ".kfffffssk",
           "..kffffsk.",
           "...kkkkk.."]
HPAL = {'k': OUT, 'f': hx('dcc9a2'), 's': hx('b09a72'), 'h': hx('f4ead2')}


def sprite(img, rows, x0, y0, pal):
    for j, row in enumerate(rows):
        for i, ch in enumerate(row):
            if ch in pal: img[y0 + j, x0 + i] = pal[ch]


def hands(img):
    up = HAND_UP
    sprite(img, up, OX + 65, OY + 15, HPAL)                          # the raised hand
    left = [''.join(r) for r in np.rot90(np.array([list(r) for r in up]), 1)]
    sprite(img, left, OX + 5, OY + 52, HPAL)                        # the hand flung out, fingers to the left


_C = {}
def front(mood='idle'):
    if 'ids' not in _C:
        build(); _C['ids'] = raster()
    ids = _C['ids']
    paper = card_paper()
    img = paint(ids, PAPER)
    fig = ids > 0
    pad = np.pad(fig, 1)
    near = fig | pad[:-2, 1:-1] | pad[2:, 1:-1] | pad[1:-1, :-2] | pad[1:-1, 2:]
    out = paper.copy(); out[near] = img[near]
    bells(out); hands(out); face(out, mood)
    _smoke(out, paper)
    index(out)
    return out


def _smoke(img, paper):
    """a few bold wisps curling up off the flung hand: a light core, a darker skin, a broken tail"""
    G = [hx('b8f08e'), hx('6fbf52'), hx('3f7a3a')]
    V = [hx('c9a6e8'), hx('8a64b4'), hx('54407a')]
    wisps = [([(12, 56), (7, 48), (12, 40), (8, 31), (12, 23)], G, 1.6),
             ([(18, 54), (23, 46), (19, 38), (24, 30)], V, 1.4),
             ([(8, 62), (3, 55), (6, 47)], V, 1.1)]
    for pts, ramp, r0 in wisps:
        c = catmull([(x + OX, y + OY) for x, y in pts], 18)
        n = len(c)
        for k, (x, y) in enumerate(c):
            t = k / n
            r = r0 * (1 - t * 0.75)
            for yy in range(int(y - 3), int(y + 4)):
                for xx in range(int(x - 3), int(x + 4)):
                    d = math.hypot(xx - x, yy - y)
                    if d > r + 0.4: continue
                    if not (7 < yy < H - 7 and 7 < xx < W - 7): continue
                    if not np.all(img[yy, xx] == paper[yy, xx]) and not any(np.all(img[yy, xx] == q) for q in ramp): continue
                    if t > 0.7 and (xx + yy) % 2: continue
                    col = ramp[0] if d < r * 0.45 and t < 0.6 else ramp[1] if t < 0.75 else ramp[2]
                    img[yy, xx] = col


if __name__ == '__main__':
    for m in ('idle', 'grin', 'flare'):
        im = front(m)
        Image.fromarray(im).save(os.path.join(HERE, f'm-front-{m}.png'))
        Image.fromarray(im).resize((W * 6, H * 6), Image.NEAREST).save(os.path.join(HERE, f'm-front-{m}-x6.png'))
    print('ok', len(PIECES))

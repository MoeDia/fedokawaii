"""Joker front, take 2: drawn as smooth vector pieces at 8x, pixelated by majority per cell,
then shaded, hatched and outlined at the pixel level. Face and bells placed pixel by pixel."""
import math, subprocess, os, sys
import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
W, H, K = 150, 210, 8

def hx(s): return np.array([int(s[i:i + 2], 16) for i in (0, 2, 4)], np.uint8)

# hue-shifted ramps: highlight, base, shade, deep  (bases from the theme tokens)
RAMP = {
    'red':    ['f8a17a', 'eb5324', 'b8361f', '7a2418'],
    'blue':   ['8fb4d8', '3f72b0', '2a4f86', '1f3358'],
    'yellow': ['fbe6a0', 'e8b84a', 'b8862f', '7d5a22'],
    'green':  ['b4d29a', '6f9e5f', '4a7446', '2c4a33'],
    'glove':  ['fffaf0', 'f3e9d2', 'd9c7a2', 'a8916a'],
    'face':   ['fffaf0', 'f8efdc', 'e4d3b0', 'b8a07a'],
}
OUT = hx('1c1410')
PAPER = hx('f1ebd7')

# ---------------------------------------------------------------- geometry
def catmull(pts, n=12):
    p = [pts[0]] + list(pts) + [pts[-1]]
    out = []
    for i in range(1, len(p) - 2):
        p0, p1, p2, p3 = map(np.array, (p[i - 1], p[i], p[i + 1], p[i + 2]))
        for k in range(n):
            t = k / n
            out.append(0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t + (-p0 + 3 * p1 - 3 * p2 + p3) * t ** 3))
    out.append(np.array(pts[-1], float))
    return np.array(out)

def tube(pts, radii, cap=True):
    c = catmull(pts)
    # radius along the curve
    seglen = np.r_[0, np.cumsum(np.linalg.norm(np.diff(c, axis=0), axis=1))]
    knots = np.r_[0, np.cumsum([math.dist(pts[i], pts[i + 1]) for i in range(len(pts) - 1)])]
    knots = knots / knots[-1] * seglen[-1]
    r = np.interp(seglen, knots, radii)
    d = np.gradient(c, axis=0); d /= np.linalg.norm(d, axis=1)[:, None] + 1e-9
    nrm = np.stack([-d[:, 1], d[:, 0]], 1)
    left = c + nrm * r[:, None]; right = c - nrm * r[:, None]
    polys = [np.vstack([left, right[::-1]])]
    if cap:
        for (x, y), rr in ((c[0], r[0]), (c[-1], r[-1])):
            polys.append(circle(x, y, rr))
    return polys

def circle(x, y, r, n=24):
    a = np.linspace(0, 2 * math.pi, n, endpoint=False)
    return np.stack([x + r * np.cos(a), y + r * np.sin(a)], 1)

def ellipse(x, y, rx, ry, rot=0, n=36):
    a = np.linspace(0, 2 * math.pi, n, endpoint=False)
    e = np.stack([rx * np.cos(a), ry * np.sin(a)], 1)
    c, s = math.cos(rot), math.sin(rot)
    return e @ np.array([[c, s], [-s, c]]) + [x, y]

def flap(base, tip, width, curl=0.35, hook=0.25):
    """a motley point: leaves the base, bends, and its last part hooks over (curl sign = side)"""
    b = np.array(base, float); t = np.array(tip, float)
    v = t - b; L = np.linalg.norm(v); u = v / L; nrm = np.array([-u[1], u[0]])
    mid = b + v * 0.55 + nrm * curl * L * 0.35
    end = t + nrm * curl * L * hook * 0.6 - u * L * hook * 0.15
    pts = [tuple(b), tuple(mid), tuple(t), tuple(end)] if hook else [tuple(b), tuple(mid), tuple(t)]
    c = catmull(pts, 10)
    n = len(c)
    rr = width * (1 - np.linspace(0, 1, n)) ** 1.1 + 0.35
    d = np.gradient(c, axis=0); d /= np.linalg.norm(d, axis=1)[:, None] + 1e-9
    nn = np.stack([-d[:, 1], d[:, 0]], 1)
    return [np.vstack([c + nn * rr[:, None], (c - nn * rr[:, None])[::-1]])], tuple(c[-1])

# ---------------------------------------------------------------- the figure
PIECES = []   # (name, family, polys)
TIPS = []     # bell positions

def add(name, fam, polys):
    PIECES.append((name, fam, polys))

def add_flap(name, fam, base, tip, width, curl=0.35, hook=0.25, bell=True):
    polys, end = flap(base, tip, width, curl, hook)
    add(name, fam, polys)
    if bell: TIPS.append(end)

HEAD = (73, 52)

def build():
    PIECES.clear(); TIPS.clear()
    # back leg: kicked up behind, to the right (yellow), shoe blue
    add('leg_r', 'yellow', tube([(84, 118), (100, 117), (115, 122), (115, 137), (110, 152)], [7.4, 6.8, 6.2, 5, 4.2]))
    add('shoe_r', 'blue', tube([(110, 154), (118, 160), (128, 160), (136, 155), (138, 148)], [5, 4.6, 3.6, 2.4, 1.4]))
    TIPS.append((138.5, 146))
    for tip, fam, cu in [((100, 162), 'red', -0.3), ((122, 146), 'green', 0.4), ((112, 168), 'green', 0.3)]:
        add_flap('cuff_r', fam, (110, 152), tip, 3.8, cu, 0.2)
    # front leg: stepping down to the left (red), shoe green
    add('leg_l', 'red', tube([(68, 118), (60, 134), (58, 150), (48, 174)], [7.6, 6.8, 5.6, 4.2]))
    add('shoe_l', 'green', tube([(47, 176), (38, 181), (28, 180), (21, 174), (20, 167)], [5, 4.6, 3.6, 2.4, 1.4]))
    TIPS.append((20, 165))
    for tip, fam, cu in [((36, 166), 'blue', 0.4), ((58, 168), 'yellow', -0.4), ((55, 186), 'blue', -0.3)]:
        add_flap('cuff_l', fam, (48, 173), tip, 3.6, cu, 0.2)
    # body: split down the middle, blue | red
    body = np.array(catmull([(58, 76), (63, 74), (75, 72), (88, 75), (92, 80), (90, 96), (86, 118), (76, 122), (66, 120), (62, 100), (57, 84), (58, 76)], 6))
    add('body', 'blue', [body])
    right = np.array(catmull([(75, 72), (88, 75), (92, 80), (90, 96), (86, 118), (77, 121)], 6))
    add('body_r', 'red', [np.vstack([right, [(77, 121), (76, 96), (75, 72)]])])
    # the peplum at the waist
    for tip, fam, cu in [((48, 128), 'green', 0.35), ((60, 143), 'yellow', 0.25), ((77, 148), 'blue', 0.0),
                         ((93, 142), 'green', -0.25), ((105, 128), 'yellow', -0.35)]:
        add_flap('peplum', fam, (76, 116), tip, 7.4, cu, 0.24)
    add('belt', 'yellow', tube([(62, 116), (76, 119), (88, 115)], [2.2, 2.4, 2.2]))
    # the arm on the hip (blue sleeve), glove on the hip
    add('arm_r', 'blue', tube([(88, 80), (104, 92), (106, 102), (95, 113)], [5.6, 4.8, 4.4, 3.6]))
    for tip, fam, cu in [((106, 116), 'yellow', 0.3), ((100, 121), 'green', 0.4), ((108, 109), 'red', -0.2)]:
        add_flap('cuff_ar', fam, (97, 112), tip, 3.0, cu, 0.2)
    add('glove_r', 'glove', [ellipse(91, 114, 4.2, 3.4, 0.6)])
    # the arm flung up (yellow sleeve), the open hand
    add('arm_l', 'yellow', tube([(61, 79), (48, 74), (40, 64), (36, 52)], [5.6, 4.8, 4.2, 3.6]))
    for tip, fam, cu in [((26, 58), 'red', 0.3), ((30, 64), 'blue', 0.3), ((46, 58), 'green', -0.4)]:
        add_flap('cuff_al', fam, (37, 53), tip, 3.0, cu, 0.2)
    hand = [ellipse(35, 45, 4.6, 5.0, 0.3)]
    for (x0, y0), (x1, y1) in [((32, 43), (26, 38)), ((33, 42), (29, 33)), ((35, 41), (34, 32)), ((37, 41), (39, 33)), ((39, 45), (43, 41))]:
        hand += tube([(x0, y0), (x1, y1)], [1.5, 1.2])
    add('glove_l', 'glove', hand)
    # the neck ruff: one ring of broad points over the shoulders
    cols = ['green', 'red', 'yellow', 'green', 'yellow', 'green', 'red']
    for i, ang in enumerate(np.linspace(198, -18, 7)):
        a = math.radians(ang)
        L = 28
        tip = (74 + L * math.cos(a), 67 + L * math.sin(a) * 0.55 + 6)
        add_flap('collar', cols[i], (74, 66), tip, 8.6, 0.25 if ang > 90 else -0.25, 0.28)
    # head
    add('face', 'face', [ellipse(HEAD[0], HEAD[1], 11.5, 13, 0.08)])
    # the hat: three great points over a band
    add_flap('hat_c', 'red', (68, 40), (40, 24), 8.5, 0.55, 0.35)
    add_flap('hat_b', 'blue', (80, 40), (116, 30), 8.5, -0.55, 0.35)
    add_flap('hat_a', 'yellow', (74, 38), (86, 8), 7.5, -0.45, 0.35)
    add('band', 'green', tube([(61, 42), (73, 39), (85, 42)], [3.2, 3.4, 3.2]))


def to_svg(scale=K):
    out = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{W*scale}" height="{H*scale}" viewBox="0 0 {W} {H}" shape-rendering="crispEdges">',
           f'<rect width="{W}" height="{H}" fill="rgb(0,0,0)"/>']
    for i, (name, fam, polys) in enumerate(PIECES):
        pid = i + 1
        col = f'rgb({pid % 256},{pid // 256},7)'
        for p in polys:
            d = 'M' + ' L'.join(f'{x:.3f},{y:.3f}' for x, y in p) + ' Z'
            out.append(f'<path d="{d}" fill="{col}"/>')
    out.append('</svg>')
    return '\n'.join(out)


def raster():
    svg = os.path.join(HERE, 'j2.svg'); png = os.path.join(HERE, 'j2-ids.png')
    open(svg, 'w').write(to_svg())
    subprocess.run(['rsvg-convert', '-o', png, svg], check=True)
    a = np.array(Image.open(png).convert('RGB')).astype(np.int32)
    ids = a[..., 0] + a[..., 1] * 256
    ids[a[..., 2] != 7] = 0
    blk = ids.reshape(H, K, W, K).transpose(0, 2, 1, 3).reshape(H, W, K * K)
    out = np.zeros((H, W), np.int32)
    n = len(PIECES) + 1
    for y in range(H):
        for x in range(W):
            b = blk[y, x]
            cnt = np.bincount(b, minlength=n)
            # a piece on top wins a cell it fills at least 40 %: keeps thin points alive
            order = np.argsort(-np.arange(n))
            best = 0
            for pid in range(n - 1, 0, -1):
                if cnt[pid] >= 0.40 * K * K:
                    best = pid; break
            else:
                best = int(np.argmax(cnt)) if cnt[1:].sum() >= 0.5 * K * K else 0
            out[y, x] = best
    return out


def clean(ids, rounds=2):
    for _ in range(rounds):
        pad = np.pad(ids, 1)
        nb = np.stack([pad[:-2, 1:-1], pad[2:, 1:-1], pad[1:-1, :-2], pad[1:-1, 2:]])
        same = (nb == ids).sum(0)
        lone = same <= 1
        # take the most common neighbour
        for y, x in zip(*np.nonzero(lone)):
            v = nb[:, y, x]
            vals, c = np.unique(v, return_counts=True)
            ids[y, x] = vals[np.argmax(c)]
    return ids


def steps(mask, dy, dx, maxk=7):
    """for each pixel: how many steps along (dy,dx) stay inside the mask (1 = at the edge)"""
    H_, W_ = mask.shape
    d = np.full(mask.shape, maxk + 1, np.int32)
    for k in range(maxk, 0, -1):
        sh = np.zeros_like(mask)
        ys = slice(max(0, -dy * k), H_ - max(0, dy * k)); xs = slice(max(0, -dx * k), W_ - max(0, dx * k))
        yd = slice(max(0, dy * k), H_ - max(0, -dy * k)); xd = slice(max(0, dx * k), W_ - max(0, -dx * k))
        sh[ys, xs] = mask[yd, xd]
        d[mask & ~sh] = k
    return d


BELL = [".kkk.",
        "khhbk",
        "kbhbk",
        "kbksk",
        ".kkk."]


def paint(ids, hatch_fams=('yellow', 'red', 'blue', 'green')):
    img = np.zeros((H, W, 3), np.uint8); img[:] = PAPER
    yy, xx = np.mgrid[0:H, 0:W]
    lines = ((xx + yy) % 3 == 0)
    for pid in range(1, len(PIECES) + 1):
        m = ids == pid
        if not m.any(): continue
        name, fam, _ = PIECES[pid - 1]
        hi, base, shade, deep = [hx(c) for c in RAMP[fam]]
        dd = steps(m, 1, 1); du = steps(m, -1, -1)
        col = np.zeros((H, W, 3), np.uint8); col[:] = base
        soft = fam in ('face', 'glove')
        if not soft:
            hat = (dd >= 4) & (dd <= 6) & lines & (fam in hatch_fams)
            col[hat] = shade
            col[(dd >= 2) & (dd <= 3)] = shade
            col[dd == 1] = deep
            col[(du == 1) & (dd > 2)] = hi
        else:
            col[(dd <= 2)] = shade
            col[(du == 1) & (dd > 2)] = hi
        img[m] = col[m]
    # outlines: carved into whatever lies under a piece's edge, and round the silhouette
    pad = np.pad(ids, 1)
    nbs = [pad[:-2, 1:-1], pad[2:, 1:-1], pad[1:-1, :-2], pad[1:-1, 2:]]
    line = np.zeros((H, W), bool)
    for n in nbs:
        line |= (n > ids)          # a piece above touches this pixel
    img[line] = OUT
    return img


def bells(img):
    pal = {'k': OUT, 'h': hx('fffaf0'), 'b': hx('e0cfa8'), 's': hx('a8916a')}
    for (x, y) in TIPS:
        x0 = int(round(x)) - 2; y0 = int(round(y)) - 2
        for j, row in enumerate(BELL):
            for i, ch in enumerate(row):
                if ch in pal and 0 <= y0 + j < H and 0 <= x0 + i < W:
                    img[y0 + j, x0 + i] = pal[ch]


FACE_PAL = {'e': OUT, 'k': OUT, 'b': OUT, 'w': hx('fffaf0'), 't': hx('fffaf0'), 'r': hx('eb5324'),
            'R': hx('f8a17a'), 'd': hx('7a2418'), 'c': hx('f6a58a'), 's': hx('e4d3b0'), 'S': hx('d6bf9a')}
FO = (62, 44)   # the face grid's top left: 23 wide, centre column 11 = x 73


def face(img, ids, mood):
    fid = [i + 1 for i, p in enumerate(PIECES) if p[0] == 'face'][0]
    m = ids == fid
    pts = {}
    def put(r, c, ch): pts[(r, c)] = ch
    # the band's shadow on the brow
    for c in range(0, 23): put(0, c, 's')
    for c in range(2, 21): put(1, c, 's') if c in (2, 3, 19, 20) else None
    def eye_open(c0):
        for r, row in enumerate(['.ee.', 'eewe', 'eeee', '.ee.']):
            for i, ch in enumerate(row):
                if ch != '.': put(4 + r, c0 + i, ch)
    def eye_happy(c0):
        put(5, c0 + 1, 'e'); put(5, c0 + 2, 'e'); put(6, c0, 'e'); put(6, c0 + 3, 'e')
    def brows(lift):
        r = 2 - lift
        for c in (5, 6, 7, 15, 16, 17): put(r, c, 'b')
        for c in (4, 8, 14, 18): put(r + 1, c, 'b')
    # cheeks
    for r, c in [(9, 3), (9, 4), (10, 3), (10, 4), (10, 5), (9, 18), (9, 19), (10, 17), (10, 18), (10, 19)]:
        put(r, c, 'c')
    # nose
    put(8, 10, 'R'); put(8, 11, 'r'); put(9, 10, 'r'); put(9, 11, 'r'); put(9, 12, 'r'); put(10, 11, 'd'); put(8, 12, 'r'); put(10, 10, 'd'); put(10, 12, 'd')
    if mood == 'smile':
        brows(0); eye_open(5); eye_open(14)
        put(12, 5, 'k'); put(12, 17, 'k'); put(13, 6, 'k'); put(13, 16, 'k')
        for c in range(7, 16): put(14, c, 'k')
        put(15, 10, 's'); put(15, 11, 's'); put(15, 12, 's')
    else:
        brows(1)
        if mood == 'grin':
            eye_happy(5); eye_happy(14)
        else:   # the wink
            eye_open(5); eye_happy(14)
        put(11, 4, 'k'); put(11, 18, 'k')
        for c in range(5, 18): put(12, c, 'k')
        put(13, 5, 'k'); put(13, 17, 'k')
        for c in range(6, 17): put(13, c, 't')
        for c in (8, 11, 14): put(13, c, 's')
        put(14, 6, 'k'); put(14, 16, 'k')
        for c in range(7, 16): put(14, c, 'd')
        put(15, 7, 'k'); put(15, 15, 'k')
        for c in range(8, 15): put(15, c, 'r')
        put(15, 10, 'R'); put(15, 11, 'R')
        for c in range(8, 15): put(16, c, 'k')
    for (r, c), ch in pts.items():
        y, x = FO[1] + r, FO[0] + c
        if m[y, x]:
            img[y, x] = FACE_PAL[ch]


J_IDX = ["..rrrrrrR",
         "....rrd..",
         "....rrd..",
         "....rrd..",
         "....rrd..",
         "....rrd..",
         "....rrd..",
         "....rrd..",
         "rr..rrd..",
         "rrd.rrd..",
         ".rrrrd...",
         "..ddd...."]


def index(img):
    pal = {'r': hx('eb5324'), 'd': hx('b8361f'), 'R': hx('b8361f')}
    tile = np.zeros((len(J_IDX), 9, 3), np.uint8); tile[:] = PAPER
    for j, row in enumerate(J_IDX):
        for i, ch in enumerate(row):
            if ch in pal: tile[j, i] = pal[ch]
    img[7:7 + tile.shape[0], 7:16] = tile
    t2 = tile[::-1, ::-1]
    img[H - 7 - tile.shape[0]:H - 7, W - 16:W - 7] = t2


POM = [".kkk.", "khhwk", "khwwk", "kwwsk", ".kkk."]


def poms(img):
    pal = {'k': OUT, 'w': hx('f3e3b4'), 'h': hx('fffaf0'), 's': hx('c9a66a')}
    for y0 in (84, 96, 108):
        for j, row in enumerate(POM):
            for i, ch in enumerate(row):
                if ch in pal: img[y0 + j, 74 + i] = pal[ch]


_CACHE = {}


def front(mood='smile'):
    if 'ids' not in _CACHE:
        build()
        _CACHE['ids'] = clean(raster())
    ids = _CACHE['ids']
    img = paint(ids)
    bells(img)
    poms(img)
    face(img, ids, mood)
    index(img)
    return img


if __name__ == '__main__':
    import sys
    ims = [front(m) for m in ('smile', 'grin', 'wink')]
    for m, im in zip(('smile', 'grin', 'wink'), ims):
        Image.fromarray(im).save(os.path.join(HERE, f'front-{m}.png'))
    Image.fromarray(ims[0]).resize((W * 5, H * 5), Image.NEAREST).save(os.path.join(HERE, 'j2-x5.png'))
    heads = [Image.fromarray(im[20:90, 30:120]).resize((90 * 6, 70 * 6), Image.NEAREST) for im in ims]
    sh = Image.new('RGB', (90 * 6 * 3 + 20, 70 * 6), (60, 60, 60))
    for i, h in enumerate(heads): sh.paste(h, (i * (90 * 6 + 10), 0))
    sh.save(os.path.join(HERE, 'j2-heads.png'))
    print('ok', len(PIECES))

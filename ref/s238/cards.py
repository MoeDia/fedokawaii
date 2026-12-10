"""Plain playing cards for the lock: a back, and faces built from ranks and suit pips only."""
import math, os
import numpy as np
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
def hx(s): return np.array([int(s[i:i + 2], 16) for i in (0, 2, 4)], np.uint8)

PAPER = hx('f4ecd4'); PAPER_EDGE = hx('e2d4b0')
INK = hx('1c1916'); RED = hx('d2452a'); RED_LO = hx('9e3220')
BACKR = hx('b8402a'); BACK_LO = hx('8a2c1e'); BACK_HI = hx('d9634a'); CREAM = hx('f4ecd4')


def shape_mask(draw_fn, w, h, k=8):
    im = Image.new('L', (w * k, h * k), 0)
    draw_fn(ImageDraw.Draw(im), k)
    a = np.array(im).reshape(h, k, w, k).mean(axis=(1, 3))
    return a >= 128


SMALL = {
    's': ["...#...", "..###..", ".#####.", "#######", "#######", "##.#.##", "..###.."],
    'h': [".##.##.", "#######", "#######", "#######", ".#####.", "..###..", "...#..."],
    'd': ["...#...", "..###..", ".#####.", "#######", ".#####.", "..###..", "...#..."],
    'c': ["..###..", "..###..", "##.#.##", "#######", "##.#.##", "...#...", "..###.."],
}


def pip(suit, size):
    """a suit sign, size px tall, as a mask"""
    if size == 7:
        return np.array([[c == '#' for c in r] for r in SMALL[suit]])
    s = size; w = s
    def heart(d, k):
        r = s * 0.27 * k
        d.ellipse([s * 0.05 * k, s * 0.08 * k, s * 0.05 * k + 2 * r, s * 0.08 * k + 2 * r], fill=255)
        d.ellipse([s * 0.95 * k - 2 * r, s * 0.08 * k, s * 0.95 * k, s * 0.08 * k + 2 * r], fill=255)
        d.polygon([(s * 0.07 * k, s * 0.42 * k), (s * 0.93 * k, s * 0.42 * k), (s * 0.5 * k, s * 0.97 * k)], fill=255)
    def diamond(d, k):
        d.polygon([(s * 0.5 * k, 0), (s * 0.9 * k, s * 0.5 * k), (s * 0.5 * k, s * k), (s * 0.1 * k, s * 0.5 * k)], fill=255)
    def spade(d, k):
        r = s * 0.25 * k
        d.polygon([(s * 0.5 * k, s * 0.02 * k), (s * 0.95 * k, s * 0.55 * k), (s * 0.05 * k, s * 0.55 * k)], fill=255)
        d.ellipse([s * 0.04 * k, s * 0.33 * k, s * 0.04 * k + 2 * r, s * 0.33 * k + 2 * r], fill=255)
        d.ellipse([s * 0.96 * k - 2 * r, s * 0.33 * k, s * 0.96 * k, s * 0.33 * k + 2 * r], fill=255)
        d.polygon([(s * 0.5 * k, s * 0.55 * k), (s * 0.66 * k, s * 0.98 * k), (s * 0.34 * k, s * 0.98 * k)], fill=255)
    def club(d, k):
        r = s * 0.23 * k
        for cx, cy in ((0.5, 0.25), (0.25, 0.56), (0.75, 0.56)):
            d.ellipse([cx * s * k - r, cy * s * k - r, cx * s * k + r, cy * s * k + r], fill=255)
        d.polygon([(s * 0.5 * k, s * 0.4 * k), (s * 0.66 * k, s * 0.98 * k), (s * 0.34 * k, s * 0.98 * k)], fill=255)
    return shape_mask({'h': heart, 'd': diamond, 's': spade, 'c': club}[suit], w, s)


GLYPH = {  # 5 x 7, the ranks
    'A': [".###.", "#...#", "#...#", "#####", "#...#", "#...#", "#...#"],
    'K': ["#...#", "#..#.", "#.#..", "##...", "#.#..", "#..#.", "#...#"],
    'Q': [".###.", "#...#", "#...#", "#...#", "#.#.#", "#..#.", ".##.#"],
    'J': ["..###", "...#.", "...#.", "...#.", "#..#.", "#..#.", ".##.."],
    '10': ["#..#.", "#.#.#", "#.#.#", "#.#.#", "#.#.#", "#.#.#", "#..#."],
}


def stamp(img, mask, x, y, col):
    h, w = mask.shape
    sub = img[y:y + h, x:x + w]
    sub[mask] = col


def glyph_mask(r, scale=1):
    g = np.array([[c == '#' for c in row] for row in GLYPH[r]])
    return g.repeat(scale, 0).repeat(scale, 1)


def face(rank, suit, W=64, H=90):
    img = np.zeros((H, W, 3), np.uint8); img[:] = PAPER
    img[0, :] = PAPER_EDGE; img[-1, :] = PAPER_EDGE; img[:, 0] = PAPER_EDGE; img[:, -1] = PAPER_EDGE
    col = RED if suit in 'hd' else INK
    # corner index: rank, a small pip under it; and the same turned round
    g = glyph_mask(rank)
    p = pip(suit, 7)
    corner = np.zeros((17, 7, 3), np.uint8); corner[:] = PAPER
    cm = np.zeros((17, 7), bool)
    gx = (7 - g.shape[1]) // 2
    cm[0:7, gx:gx + g.shape[1]] = g
    cm[9:16, 0:7] = p
    for (x, y, flip) in ((4, 4, False), (W - 11, H - 21, True)):
        m = cm[::-1, ::-1] if flip else cm
        stamp(img, m, x, y, col)
    cx, cy = W // 2, H // 2
    if rank == 'A':
        big = pip(suit, 30)
        stamp(img, big, cx - 15, cy - 15, col)
    elif rank == '10':
        P = pip(suit, 9)
        xs = (cx - 13, cx + 4)
        for yy in (14, 28, 52, 66):
            for xx in xs: stamp(img, P[::-1, ::-1] if yy > cy else P, xx, yy, col)
        stamp(img, P, cx - 4, 21, col); stamp(img, P[::-1, ::-1], cx - 4, 59, col)
        for xx in xs: stamp(img, P, xx, 40, col)
    else:  # J Q K: a large letter in a frame, a pip above and below
        img[16:H - 16, 13] = col; img[16:H - 16, W - 14] = col
        img[16, 13:W - 13] = col; img[H - 17, 13:W - 13] = col
        big = glyph_mask(rank, 4)
        stamp(img, big, cx - big.shape[1] // 2, cy - big.shape[0] // 2, col)
        P = pip(suit, 9)
        stamp(img, P, cx - 4, 20, col); stamp(img, P[::-1, ::-1], cx - 4, H - 29, col)
    return img


def back(W=64, H=90, emblem='s'):
    img = np.zeros((H, W, 3), np.uint8); img[:] = PAPER
    img[0, :] = PAPER_EDGE; img[-1, :] = PAPER_EDGE; img[:, 0] = PAPER_EDGE; img[:, -1] = PAPER_EDGE
    yy, xx = np.mgrid[0:H, 0:W]
    u = xx - (W - 1) / 2; v = yy - (H - 1) / 2
    inset = np.minimum((W / 2 - 0.5) - np.abs(u), (H / 2 - 0.5) - np.abs(v))
    f = inset >= 4
    img[f] = BACKR
    img[f & (inset < 5)] = BACK_LO
    img[f & (inset >= 6) & (inset < 7)] = BACK_HI
    inner = f & (inset >= 8)
    s = 6
    p = (np.abs(u) + np.abs(v)) % s; q = (np.abs(u) - np.abs(v)) % s
    img[inner & ((p < 1) | (q < 1))] = BACK_LO
    img[inner & (p < 1) & (q < 1)] = BACK_HI
    # the middle: a cream disc with one spade
    r = np.hypot(u, v)
    img[r < 13] = BACK_LO
    img[r < 12] = CREAM
    P = pip(emblem, 14)
    stamp(img, P, W // 2 - 7, H // 2 - 7, INK)
    return img


if __name__ == '__main__':
    out = [face('A', 's'), face('K', 'h'), face('10', 'd'), face('Q', 'c'), back()]
    sh = np.zeros((90 * 4 + 20, (64 * 4 + 20) * len(out), 3), np.uint8); sh[:] = (16, 14, 13)
    for i, c in enumerate(out):
        big = c.repeat(4, 0).repeat(4, 1)
        sh[10:10 + 360, 10 + i * 276:10 + i * 276 + 256] = big
    Image.fromarray(sh).save(os.path.join(HERE, 'cards-test.png'))
    print('ok')

"""Design A, final: one card. 128 x 180 art px, x2 on screen (256 x 360).
The back: a detailed red guilloche back. The face: the joker as one flat emblem in a menacing red."""
import math, os
import numpy as np
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
W, H = 128, 180
def hx(s): return np.array([int(s[i:i + 2], 16) for i in (0, 2, 4)], np.uint8)

CREAM = hx('f4ecd4'); CREAM_LO = hx('e2d4b0'); INK = hx('140c0a')
R0 = hx('2a0707'); R1 = hx('4a0c0c'); R2 = hx('6e1212'); R3 = hx('961a18'); R4 = hx('c0261e'); R5 = hx('e8452e'); R6 = hx('f08a6a')

CX, CY = (W - 1) / 2, (H - 1) / 2
yy, xx = np.mgrid[0:H, 0:W]
U = xx - CX; V = yy - CY
AU, AV = np.abs(U), np.abs(V)
INSET = np.minimum((W / 2 - 0.5) - AU, (H / 2 - 0.5) - AV)


def ss_mask(fn, k=8):
    """draw at k x with PIL, keep a cell when at least half of it is covered"""
    im = Image.new('L', (W * k, H * k), 0)
    fn(ImageDraw.Draw(im), k)
    a = np.array(im, np.float32).reshape(H, k, W, k).mean(axis=(1, 3))
    return a >= 128


SMALL = {
    's': ["...#...", "..###..", ".#####.", "#######", "#######", "##.#.##", "..###.."],
    'h': [".##.##.", "#######", "#######", "#######", ".#####.", "..###..", "...#..."],
    'd': ["...#...", "..###..", ".#####.", "#######", ".#####.", "..###..", "...#..."],
    'c': ["..###..", "..###..", "##.#.##", "#######", "##.#.##", "...#...", "..###.."],
}
def small(s): return np.array([[c == '#' for c in r] for r in SMALL[s]])


def put(img, mask, x, y, col):
    h, w = mask.shape
    img[y:y + h, x:x + w][mask] = col


# ------------------------------------------------------------------ the back
def back():
    img = np.zeros((H, W, 3), np.uint8); img[:] = CREAM
    img[INSET < 1] = CREAM_LO
    field = INSET >= 5
    img[field] = R2
    # rules: a dark outer rule, a bright hairline, a dark one
    img[field & (INSET < 6)] = R0
    img[field & (INSET >= 7) & (INSET < 8)] = R5
    img[field & (INSET >= 8) & (INSET < 9)] = R0
    # the band (9 .. 19): a chain of the four suits, cream on the darkest red, between beaded rules
    band = field & (INSET >= 9) & (INSET < 19)
    img[band] = R1
    img[field & (INSET >= 9) & (INSET < 10)] = R3
    img[field & (INSET >= 18) & (INSET < 19)] = R3
    # beads on the band's rules
    along_x = AU; along_y = AV
    top = band & (AV >= (H / 2 - 0.5 - 19))   # the band's top and bottom runs
    side = band & ~top
    # suits along the band: every 12 px, the four in turn, symmetric about the middle
    suits = 'shdc'
    for i, x0 in enumerate(range(int(CX) - 6 - 12 * 4, int(CX) + 12 * 4, 12)):
        s = small(suits[i % 4])
        put(img, s, x0 + 3, 10, CREAM); put(img, s[::-1, ::-1], W - x0 - 10, H - 17, CREAM)
    for i, y0 in enumerate(range(int(CY) - 6 - 12 * 6, int(CY) + 12 * 6, 12)):
        if y0 < 22 or y0 > H - 30: continue
        s = small(suits[(i + 1) % 4])
        put(img, np.rot90(s, -1), 10, y0 + 3, CREAM); put(img, np.rot90(s, 1), W - 17, y0 + 3, CREAM)
    # the band's four corners: a cream diamond knot
    for cx, cy in ((13, 13), (W - 14, 13), (13, H - 14), (W - 14, H - 14)):
        d = np.abs(xx - cx) + np.abs(yy - cy)
        img[d <= 4] = CREAM; img[d <= 2] = R4; img[d == 0] = CREAM
    # inner field (from 20): interlocking rings, the old deck's mesh, in two reds, a bead in every ring
    inner = field & (INSET >= 20)
    img[inner] = R2
    P = 9.0
    gx = ((U + P / 2) % P) - P / 2; gy = ((V + P / 2) % P) - P / 2
    gx2 = (U % P) - P / 2; gy2 = (V % P) - P / 2
    r1 = np.hypot(gx, gy); r2 = np.hypot(gx2, gy2)
    ring = 5.3
    img[inner & (np.abs(r1 - ring) < 0.55)] = R4
    img[inner & (np.abs(r2 - ring) < 0.55)] = R1
    img[inner & (r1 < 1.0)] = R5
    img[inner & (r2 < 0.8)] = R0
    # the inner rule
    img[field & (INSET >= 19) & (INSET < 20)] = R5
    img[field & (INSET >= 20) & (INSET < 21)] = R0
    # corner rosettes: a scalloped disc in each corner of the mesh
    for sx in (-1, 1):
        for sy in (-1, 1):
            ox = CX + sx * (W / 2 - 33); oy = CY + sy * (H / 2 - 33)
            r = np.hypot(xx - ox, yy - oy); a = np.arctan2(yy - oy, xx - ox)
            edge = 11 + 1.3 * np.cos(8 * a)
            img[r < edge + 1.2] = R0
            img[r < edge] = R3
            img[(r < edge) & (np.abs(r - (7 + 0.8 * np.cos(8 * a + math.pi))) < 0.6)] = R6
            img[(r < 4.2)] = R1
            img[(r < 2.6)] = CREAM
            img[(r < 1.2)] = R4
    # top and bottom cartouches: a lozenge with a spade
    for oy, flip in ((34, False), (H - 35, True)):
        d = np.abs(xx - CX) / 14 + np.abs(yy - oy) / 7
        img[d < 1.12] = R0
        img[d < 1.0] = R4
        img[d < 0.8] = R1
        s = small('s'); s = s[::-1, ::-1] if flip else s
        put(img, s, int(CX) - 3, oy - 3, CREAM)
    # the medallion: a guilloche rosette, rings of waves woven over each other
    r = np.hypot(U, V * 0.82); a = np.arctan2(V * 0.82, U)
    Rm = 31
    outer = Rm + 1.6 * np.cos(16 * a)
    img[r < outer + 1.6] = R0
    img[r < outer] = R1
    for k, (base, amp, n, col, ph) in enumerate([
            (27, 1.4, 16, R5, 0), (27, 1.4, 16, R3, math.pi / 16),
            (21.5, 1.6, 12, R6, 0), (21.5, 1.6, 12, R4, math.pi / 12)]):
        line = base + amp * np.sin(n * a + ph)
        img[(np.abs(r - line) < 0.55) & (r < outer)] = col
    # petals between the waves
    pet = (r > 14.5) & (r < 19) & (np.cos(12 * a) > 0.5)
    img[pet] = R3
    img[(r > 15) & (r < 18) & (np.cos(12 * a) > 0.88)] = R5
    # the centre: a cream disc, a dark ring, the jester's hat as the emblem
    img[r < 14.5] = R0
    img[r < 13.5] = CREAM
    img[(r < 13.5) & (r > 12.5)] = R4
    hat = hat_mask(int(CX), int(CY) + 1, 18)
    img[hat] = R1
    return img


# ------------------------------------------------------------------ the joker emblem
def hat_mask(cx, cy, size):
    """a three-pointed jester's cap, curling, with bells: a flat sign like a suit's"""
    s = size
    def fn(d, k):
        def P(x, y): return ((cx + x * s) * k, (cy + y * s) * k)
        # the brim
        d.polygon([P(-0.42, 0.28), P(0.42, 0.28), P(0.36, 0.05), P(-0.36, 0.05)], fill=255)
        # left point, curling down
        d.polygon([P(-0.36, 0.08), P(-0.05, 0.05), P(-0.30, -0.30), P(-0.62, -0.22), P(-0.70, 0.02), P(-0.52, -0.08)], fill=255)
        # middle point, up and over
        d.polygon([P(-0.14, 0.06), P(0.14, 0.06), P(0.10, -0.38), P(-0.06, -0.62), P(-0.20, -0.50), P(-0.08, -0.36)], fill=255)
        # right point
        d.polygon([P(0.05, 0.05), P(0.36, 0.08), P(0.52, -0.08), P(0.70, 0.02), P(0.62, -0.22), P(0.30, -0.30)], fill=255)
        for bx, by in ((-0.70, 0.06), (0.70, 0.06), (-0.20, -0.56)):
            r = 0.09
            d.ellipse([P(bx - r, by - r), P(bx + r, by + r)], fill=255)
    return ss_mask(fn)


def joker_mask():
    """the face's emblem: the cap over a long, thin grin of teeth and two slanted eyes"""
    def fn(d, k):
        def P(x, y): return ((CX + x) * k, (CY + y) * k)
        # cap
        s = 56
        def Q(x, y): return ((CX + x * s) * k, (CY - 16 + y * s) * k)
        d.polygon([Q(-0.42, 0.28), Q(0.42, 0.28), Q(0.36, 0.05), Q(-0.36, 0.05)], fill=255)
        d.polygon([Q(-0.36, 0.08), Q(-0.05, 0.05), Q(-0.30, -0.30), Q(-0.62, -0.22), Q(-0.74, 0.04), Q(-0.52, -0.08)], fill=255)
        d.polygon([Q(-0.14, 0.06), Q(0.14, 0.06), Q(0.10, -0.38), Q(-0.06, -0.62), Q(-0.22, -0.52), Q(-0.08, -0.36)], fill=255)
        d.polygon([Q(0.05, 0.05), Q(0.36, 0.08), Q(0.52, -0.08), Q(0.74, 0.04), Q(0.62, -0.22), Q(0.30, -0.30)], fill=255)
        for bx, by in ((-0.74, 0.08), (0.74, 0.08), (-0.22, -0.58)):
            r = 0.075
            d.ellipse([Q(bx - r, by - r), Q(bx + r, by + r)], fill=255)
        # the mask under the cap: a wide face narrowing to a point
        d.polygon([P(-22, 1), P(22, 1), P(20, 14), P(12, 26), P(0, 32), P(-12, 26), P(-20, 14)], fill=255)
    m = ss_mask(fn)
    # cut the eyes and the grin out of the mask (they show the card's paper)
    def cut(d, k):
        def P(x, y): return ((CX + x) * k, (CY + y) * k)
        d.polygon([P(-16, 8), P(-5, 11), P(-7, 14), P(-15, 12)], fill=255)      # eyes slant down to the nose
        d.polygon([P(16, 8), P(5, 11), P(7, 14), P(15, 12)], fill=255)
        # the grin: a crescent from cheek to cheek
        pts_top = [P(-17, 17), P(-9, 21), P(0, 22.5), P(9, 21), P(17, 17)]
        pts_bot = [P(15, 20), P(8, 25.5), P(0, 27), P(-8, 25.5), P(-15, 20)]
        d.polygon(pts_top + pts_bot, fill=255)
    c = ss_mask(cut)
    # teeth: the paper's crescent broken by red teeth every 3 px
    teeth = c & (((xx - int(CX)) % 3) == 0) & (yy > CY + 21) & (yy < CY + 26)
    return m, c, teeth


GL = {'J': ["..###", "...#.", "...#.", "...#.", "#..#.", "#..#.", ".##.."]}


def face():
    img = np.zeros((H, W, 3), np.uint8); img[:] = CREAM
    img[INSET < 1] = CREAM_LO
    # a thin red rule inside the edge
    img[(INSET >= 5) & (INSET < 6)] = R3
    m, c, teeth = joker_mask()
    img[m] = R3
    # shade the emblem's lower right a step down, its upper left a step up: a printed sheen, still flat
    pad = np.pad(m, 1)
    img[m & ~pad[2:, 1:-1]] = R1; img[m & ~pad[1:-1, 2:]] = R1
    img[m & ~pad[:-2, 1:-1] & pad[2:, 1:-1]] = R4
    img[c] = CREAM
    img[teeth] = R2
    # the corners: a J and a small cap, twice the glyph size
    g = np.array([[ch == '#' for ch in r] for r in GL['J']]).repeat(2, 0).repeat(2, 1)
    hatm = hat_mask(0, 0, 1)  # placeholder (not used)
    cap = small_cap()
    for (x, y, flip) in ((9, 9, False), (W - 19, H - 35, True)):
        gm = g[::-1, ::-1] if flip else g
        cm = cap[::-1, ::-1] if flip else cap
        if not flip:
            put(img, gm, x, y, R3); put(img, cm, x - 1, y + 17, R3)
        else:
            put(img, cm, x - 1, y, R3); put(img, gm, x, y + 12, R3)
    return img


def small_cap():
    rows = ["#....#....#",
            ".#...#...#.",
            ".##.###.##.",
            "..#######..",
            "..#######.."]
    return np.array([[c == '#' for c in r] for r in rows])


if __name__ == '__main__':
    b = back(); f = face()
    Image.fromarray(b).save(os.path.join(HERE, 'a-back.png')); Image.fromarray(f).save(os.path.join(HERE, 'a-face.png'))
    sh = np.zeros((H * 3 + 40, W * 3 * 2 + 60, 3), np.uint8); sh[:] = (16, 14, 13)
    sh[20:20 + H * 3, 20:20 + W * 3] = b.repeat(3, 0).repeat(3, 1)
    sh[20:20 + H * 3, 40 + W * 3:40 + W * 6] = f.repeat(3, 0).repeat(3, 1)
    Image.fromarray(sh).save(os.path.join(HERE, 'a-pair.png'))
    print('ok')

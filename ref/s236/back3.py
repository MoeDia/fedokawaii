"""The back for the menacing joker: black and oxblood diamonds under thin old gold, his grinning head in a
diamond, on the same aged paper as the front."""
import math, os
import numpy as np
from PIL import Image
import j3
from j3 import W, H, hx, OUT

CX, CY = (W - 1) / 2, (H - 1) / 2
GOLD = [hx('f0cf6a'), hx('cf9e34'), hx('946a22'), hx('5c3f16')]
BLACK = hx('120a0a'); OX1 = hx('2a0e0e'); OX2 = hx('461414'); OX3 = hx('6a1c18')


def head_pieces(cx, cy):
    """just his head: face, band, three points, a collar"""
    j3.PIECES.clear(); j3.TIPS.clear()
    hx_, hy = cx - j3.OX, cy - j3.OY            # j3 draws through the figure's offset
    cols = ['red', 'yellow', 'red', 'green', 'red', 'yellow', 'red']
    for i, ang in enumerate(np.linspace(200, -20, 7)):
        a = math.radians(ang)
        tip = (hx_ + 17 * math.cos(a), hy + 12 + 17 * math.sin(a) * 0.5 + 3)
        j3.add_flap('collar', cols[i], (hx_, hy + 11), tip, 5.2, 0.25 if ang > 90 else -0.25, 0.3)
    j3.add('face', 'face', [j3.ellipse(hx_, hy, 8.6, 9.6, 0.0)])
    j3.add_flap('hat_l', 'red', (hx_ - 5, hy - 7), (hx_ - 25, hy - 4), 6.0, 0.55, 0.4)
    j3.add_flap('hat_t', 'blue', (hx_, hy - 10), (hx_ - 3, hy - 31), 6.0, -0.5, 0.4)
    j3.add_flap('hat_r', 'green', (hx_ + 5, hy - 7), (hx_ + 25, hy - 4), 6.0, -0.55, 0.4)
    j3.add('band', 'red', j3.tube([(hx_ - 9, hy - 7), (hx_, hy - 9.5), (hx_ + 9, hy - 7)], [2.2, 2.4, 2.2]))


def back(mood='grin'):
    paper = j3.card_paper()
    img = paper.copy()
    yy, xx = np.mgrid[0:H, 0:W]
    u = xx - CX; v = yy - CY
    inset = np.minimum((W / 2 - 0.5) - np.abs(u), (H / 2 - 0.5) - np.abs(v))
    field = inset >= 9
    img[field] = BLACK
    # harlequin diamonds: 12 x 16, black and oxblood, edged in thin old gold, a gold stud at every point
    a, b = 11.0, 15.0
    p = (u / a + v / b); q = (u / a - v / b)
    cell = (np.floor(p) + np.floor(q)) % 2 == 0
    img[field & cell] = OX1
    fp = p - np.floor(p); fq = q - np.floor(q)
    edge = (np.minimum(fp, 1 - fp) * a < 0.55) | (np.minimum(fq, 1 - fq) * a < 0.55)
    img[field & edge] = hx('3a2414')
    stud = field & (np.minimum(fp, 1 - fp) * a < 1.0) & (np.minimum(fq, 1 - fq) * a < 1.0)
    img[stud] = GOLD[2]
    # a faint inner light in each oxblood diamond, top-left
    lit = field & cell & ~edge & (fp < 0.22) & (fq > 0.5)
    img[lit & ((xx + yy) % 2 == 0)] = OX2
    # a dark band inside the rule with gold beads
    band = (inset >= 9) & (inset < 14)
    img[band] = BLACK
    img[(inset >= 9) & (inset < 10)] = GOLD[2]
    img[(inset >= 13) & (inset < 14)] = GOLD[3]
    along = np.where((W / 2 - np.abs(u)) < (H / 2 - np.abs(v)), np.abs(v), np.abs(u))
    img[band & (inset >= 11) & (inset < 12) & ((np.floor(along) % 4) == 0)] = GOLD[1]
    # the medallion: a tall diamond with a gold rim, a burning oxblood ground
    dm = np.abs(u) / 38 + np.abs(v) / 52
    img[dm < 1.07] = OUT
    img[(dm >= 0.98) & (dm < 1.04)] = GOLD[1]
    img[(dm >= 0.93) & (dm < 0.98)] = GOLD[3]
    inner = dm < 0.93
    r = np.hypot(u, v * 0.8)
    img[inner] = OX1
    img[inner & (r < 30)] = OX2
    img[inner & (r < 19)] = OX3
    # dither the rings into each other
    chk = (xx + yy) % 2 == 0
    img[inner & (r >= 30) & (r < 32) & chk] = OX2
    img[inner & (r >= 19) & (r < 21) & chk] = OX3
    # his head in the middle
    head_pieces(int(CX) + 1, int(CY) + 2)
    ids = j3.raster()
    fig = j3.paint(ids, hx('000000'))
    m = ids > 0
    pad = np.pad(m, 1)
    near = m | pad[:-2, 1:-1] | pad[2:, 1:-1] | pad[1:-1, :-2] | pad[1:-1, 2:]
    img[near & inner] = fig[near & inner]
    j3.bells(img)
    # the face, through j3's own drawing (it uses HEAD + offset)
    save = j3.HEAD
    j3.HEAD = (int(CX) + 1 - j3.OX, int(CY) + 2 - j3.OY)
    j3.face(img, mood)
    j3.HEAD = save
    # gold corner brackets in the field
    G = GOLD[1]
    for sx, sy in ((1, 1), (-1, 1), (1, -1), (-1, -1)):
        x0 = 15 if sx > 0 else W - 16; y0 = 15 if sy > 0 else H - 16
        for k in range(9):
            img[y0, x0 + sx * k] = G; img[y0 + sy * k, x0] = G
        for k in range(5):
            img[y0 + sy * 2, x0 + sx * (2 + k)] = GOLD[2]; img[y0 + sy * (2 + k), x0 + sx * 2] = GOLD[2]
        img[y0 + sy * 4, x0 + sx * 4] = GOLD[0]
    j3.PIECES.clear(); j3._C.clear()
    return img


if __name__ == '__main__':
    b = back()
    here = os.path.dirname(os.path.abspath(__file__))
    Image.fromarray(b).save(os.path.join(here, 'm-back.png'))
    Image.fromarray(b).resize((W * 5, H * 5), Image.NEAREST).save(os.path.join(here, 'm-back-x5.png'))
    print('ok')

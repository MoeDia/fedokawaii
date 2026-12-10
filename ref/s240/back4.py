"""His back, refined: made truly symmetric (left half mirrored; top half mirrored outside the cap),
then a few quiet embellishments, in our red and our gold."""
import os, numpy as np
from PIL import Image
from scipy import ndimage
import gem

HERE = os.path.dirname(os.path.abspath(__file__))
hx = gem.hx
N = {n: i for i, n in enumerate(gem.NAMES)}
LAT, PIP, PIP2, SHADE = 7, 8, 9, 10  # extra labels: the lattice, (unused), the gold's shadow

COL = {N['white']: 'f4ecd4', N['navy']: 'a84222', N['gold']: 'e2b540', N['cream']: 'f5ecc2',
       N['skin']: 'e2b540', N['red']: 'a84222', LAT: '8e3a20', PIP: 'c98a2e', PIP2: '733421', SHADE: '733421'}
import sys
if len(sys.argv) > 1 and sys.argv[1] == 'bright':
    COL.update({N['navy']: 'eb5324', N['red']: 'eb5324', LAT: 'd24a22', PIP2: 'a84222', SHADE: 'a84222'})
# 8e3a20 / c98a2e: the red and the gold a step toward each other (between a84222-733421, e2b540-986f2d)


def refine(b):
    b = b.copy()
    H, W = b.shape
    # the paper margin: 3 px all round, white; the four rounded corners alike
    b[:3, :] = N['white']; b[-3:, :] = N['white']; b[:, :3] = N['white']; b[:, -3:] = N['white']
    corner = np.array([[1, 1, 0], [1, 0, 0], [0, 0, 0]], bool)
    for sy in (1, -1):
        for sx in (1, -1):
            c = corner[::sy, ::sx]
            ys = slice(0, 3) if sy > 0 else slice(H - 3, H); xs = slice(0, 3) if sx > 0 else slice(W - 3, W)
            blk = b[ys, xs]; blk[c] = N['out']
    cx, cy = 35, 50
    # left half is the master
    for d in range(1, W - cx):
        b[:, cx + d] = b[:, cx - d]
    # top half is the master, except the cap and its glow in the medallion's heart
    keep = np.zeros_like(b, bool); keep[38:61, 21:50] = True
    for d in range(1, H - cy):
        if cy - d < 0: break
        row = cy + d
        m = ~keep[row]
        b[row, m] = b[cy - d, m]
    return b


def suit(s):
    rows = {'s': ["..#..", ".###.", "#####", "#.#.#", ".###."],
            'h': [".#.#.", "#####", "#####", ".###.", "..#.."],
            'd': ["..#..", ".###.", "#####", ".###.", "..#.."],
            'c': [".###.", ".###.", "#####", "#.#.#", ".###."]}[s]
    return np.array([[c == '#' for c in r] for r in rows])


def embellish(b):
    b = b.copy()
    H, W = b.shape
    yy, xx = np.mgrid[0:H, 0:W]
    open_ = b == N['navy']
    # keep 2 px clear of every line
    ink = np.isin(b, [N['gold'], N['cream'], N['white'], N['skin']])
    clear = open_ & ~ndimage.binary_dilation(ink, iterations=2)
    # a fine diamond lattice, centred, every 6 px
    u = np.abs(xx - 35); v = np.abs(yy - 50)
    lat = (((u + v) % 6) == 0) | (((u - v) % 6) == 0)
    b[clear & lat] = LAT
    # the lattice's crossings get the red's own glint: one pixel a step lighter would be too loud; leave them
    # the gold is struck into the red: a one-pixel shadow under and right of every line, a step down in red
    gold = np.isin(b, [N['gold'], N['cream'], N['skin']])
    pad = np.pad(gold, 1)
    below = pad[:-2, 1:-1]; left = pad[1:-1, :-2]; diag = pad[:-2, :-2]
    shadow = np.isin(b, [N['navy'], LAT]) & (below | left | diag)
    b[shadow] = SHADE
    # a glint on the top-left pixel of every small gold island (the dots and diamonds)
    comp, n = ndimage.label(np.isin(b, [N['gold'], N['cream']]), structure=np.ones((3, 3)))
    for i in range(1, n + 1):
        m = comp == i
        ys, xs = np.nonzero(m)
        if 3 <= len(ys) <= 9 and not (b[m] == N['cream']).any():
            k = np.argmin(ys * 100 + xs); b[ys[k], xs[k]] = N['cream']
    # a row of dots inside the inner frame's long sides: every other pixel of the clear column next to it
    return b


def paint(b):
    img = np.zeros(b.shape + (4,), np.uint8)
    for k, c in COL.items():
        m = b == k
        img[m, :3] = hx(c); img[m, 3] = 255
    return img


if __name__ == '__main__':
    b = np.load(os.path.join(HERE, 'gem/back-lab.npy'))
    r = embellish(refine(b))
    np.save(os.path.join(HERE, 'gem/back4-lab.npy'), r)
    img = paint(r)
    tag = sys.argv[1] if len(sys.argv) > 1 else 'deep'
    Image.fromarray(img, 'RGBA').save(os.path.join(HERE, f'gem/back4-{tag}.png'))
    rgb = img[:, :, :3].copy(); rgb[img[:, :, 3] == 0] = (16, 14, 13)
    src = gem.paint(b, 'back_red')[:, :, :3]
    sh = np.zeros((101 * 6 + 20, 71 * 6 * 2 + 30, 3), np.uint8); sh[:] = (16, 14, 13)
    sh[10:10 + 606, 10:10 + 426] = src.repeat(6, 0).repeat(6, 1)
    sh[10:10 + 606, 20 + 426:20 + 852] = rgb.repeat(6, 0).repeat(6, 1)
    Image.fromarray(sh).save(os.path.join(HERE, f'gem/back4-compare-{tag}.png'))
    print('ok')

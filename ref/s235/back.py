"""The card's back: a red back in the spirit of the old club decks, all our own.
Point-symmetric (it reads the same either way up), drawn on the art grid (150 x 210)."""
import math, os
import numpy as np
from PIL import Image, ImageDraw

W, H = 150, 210
def hx(s): return np.array([int(s[i:i + 2], 16) for i in (0, 2, 4)], np.uint8)

PAPER = hx('f1ebd7'); PAPER_LO = hx('e2cfa0')
FIELD = hx('a84222'); DEEP = hx('6e1f14'); MID = hx('c9452a'); LIGHT = hx('f08a62'); PALE = hx('f8c4a0')
CREAM = hx('f8efdc'); GOLDI = hx('e8b84a'); GOLDLO = hx('b8862f'); INK = hx('1c1410')
CX, CY = 74.5, 104.5


def majority_poly(polys_ids, k=8):
    """draw (polygon, id) at k x and take each cell's majority: smooth shapes on the pixel grid"""
    im = Image.new('L', (W * k, H * k), 0)
    d = ImageDraw.Draw(im)
    for poly, pid in polys_ids:
        d.polygon([(x * k, y * k) for x, y in poly], fill=pid)
    a = np.array(im).reshape(H, k, W, k).transpose(0, 2, 1, 3).reshape(H, W, k * k)
    out = np.zeros((H, W), np.uint8)
    for y in range(H):
        for x in range(W):
            c = np.bincount(a[y, x], minlength=256)
            top = int(np.argmax(c[1:])) + 1
            out[y, x] = top if c[top] >= 0.42 * k * k else (0 if c[0] > c[top] else top)
    return out


def flap_poly(base, tip, width, curl, hook=0.3, n=40):
    b = np.array(base, float); t = np.array(tip, float)
    v = t - b; L = np.linalg.norm(v); u = v / L; nr = np.array([-u[1], u[0]])
    pts = []
    for i in range(n + 1):
        s = i / n
        c = b + v * s + nr * curl * L * math.sin(s * math.pi * 0.9) * 0.35 + nr * curl * L * hook * max(0, s - 0.7) * 1.2
        pts.append(c)
    pts = np.array(pts)
    d = np.gradient(pts, axis=0); d /= np.linalg.norm(d, axis=1)[:, None]
    nn = np.stack([-d[:, 1], d[:, 0]], 1)
    r = width * (1 - np.linspace(0, 1, n + 1)) ** 1.05 + 0.3
    return np.vstack([pts + nn * r[:, None], (pts - nn * r[:, None])[::-1]]), pts[-1]


def back():
    img = np.zeros((H, W, 3), np.uint8); img[:] = PAPER
    yy, xx = np.mgrid[0:H, 0:W]
    u = xx - CX; v = yy - CY
    au, av = np.abs(u), np.abs(v)
    # distance in from the field's edge (field: 8 px of paper all round)
    ex = (W / 2 - 8) - au; ey = (H / 2 - 8) - av
    inset = np.minimum(ex, ey)
    field = inset >= 0
    img[field] = FIELD
    # the field's double rule
    img[field & (inset < 1)] = DEEP
    img[field & (inset >= 2) & (inset < 3)] = LIGHT
    # the border band: beads between two rules
    band = field & (inset >= 4) & (inset < 10)
    img[band] = MID
    img[field & (inset >= 4) & (inset < 5)] = DEEP
    img[field & (inset >= 9) & (inset < 10)] = DEEP
    # beads along the band, every 6 px, symmetric about the centre lines
    along = np.where(ex < ey, av, au)
    bead = band & (inset >= 6) & (inset < 8) & ((np.floor(along) % 6) < 2)
    img[bead] = PALE
    dia = band & (inset >= 5.5) & (inset < 8.5) & ((np.floor(along) % 6) == 4) & (np.abs(inset - 7) < 1)
    img[dia] = DEEP
    # the lattice: a woven trellis (each strand a dark line and a light one) with a flower in every cell
    inner = field & (inset >= 10)
    s = 10
    p = (au + av) % s; q = (au - av) % s
    img[inner & ((p < 1) | (q < 1))] = DEEP
    img[inner & (((p >= 1) & (p < 2)) | ((q >= 1) & (q < 2)))] = MID
    # crossings: a pale knot
    img[inner & (p < 2) & (q < 2)] = LIGHT
    img[inner & (p < 1) & (q < 1)] = PALE
    # the cell's flower: four petals round a bead
    cp = (au + av + s / 2) % s - s / 2; cq = (au - av + s / 2) % s - s / 2
    fl = inner & (np.abs(cp) + np.abs(cq) < 3.1) & ((np.abs(cp) < 1) | (np.abs(cq) < 1))
    img[fl] = LIGHT
    img[inner & (np.abs(cp) < 1) & (np.abs(cq) < 1)] = DEEP
    # the inner rule round the lattice
    img[field & (inset >= 10) & (inset < 12)] = FIELD
    img[field & (inset >= 12) & (inset < 13)] = LIGHT
    img[field & (inset >= 13) & (inset < 14)] = DEEP
    # corner fans: rings opening from each corner of the inner rule toward the middle
    for sx in (-1, 1):
        for sy in (-1, 1):
            ox = CX + sx * (W / 2 - 8 - 12.5); oy = CY + sy * (H / 2 - 8 - 12.5)
            r = np.hypot(xx - ox, yy - oy)
            quadrant = ((xx - ox) * sx <= 0.5) & ((yy - oy) * sy <= 0.5)
            zone = field & (inset >= 14) & quadrant
            for r0, r1, col in [(0, 17, FIELD), (16, 17.2, PALE), (14.8, 16, DEEP), (10, 14.8, MID), (11.4, 12.6, PALE), (8.8, 10, DEEP), (0, 8.8, FIELD), (4, 5.2, LIGHT), (0, 2.4, PALE)]:
                img[zone & (r >= r0) & (r < r1)] = col
            ang = np.arctan2((yy - oy) * -sy, (xx - ox) * -sx)
            spokes = zone & (r >= 10) & (r < 14.8) & ((np.floor(ang / (math.pi / 2) * 8) % 2) == 0)
            img[spokes] = DEEP
    # mid-edge lozenges
    for (ox, oy) in [(CX, 20.5), (CX, H - 21.5), (19.5, CY), (W - 20.5, CY)]:
        dd = np.abs(xx - ox) + np.abs(yy - oy)
        img[(dd < 6.5)] = DEEP
        img[(dd < 5.5)] = LIGHT
        img[(dd < 3.5)] = PALE
        img[(dd < 1.5)] = FIELD
    # the medallion
    r = np.hypot(u, v * 1.0)
    R = 30
    img[r < R + 2] = DEEP
    img[(r >= R - 1) & (r < R + 1)] = CREAM
    ang = np.arctan2(v, u)
    beads = (r >= R - 1) & (r < R + 1) & ((np.floor((ang + math.pi) / (2 * math.pi) * 64) % 2) == 0)
    img[beads] = GOLDLO
    img[(r >= R - 4) & (r < R - 3)] = LIGHT
    img[r < R - 4] = DEEP
    # rays in the medallion
    rays = (r < R - 5) & (r > 8) & ((np.floor((ang + math.pi) / (2 * math.pi) * 32) % 2) == 0)
    img[rays] = hx('571a12')
    # the jester star: eight motley points, all turning the same way (it reads the same upside down)
    polys = []; tips = []
    for i in range(8):
        a = math.radians(-90 + i * 45)
        long_ = i % 2 == 0
        L = 24 if long_ else 15
        tip = (CX + L * math.cos(a), CY + L * math.sin(a))
        poly, t = flap_poly((CX, CY), tip, 5.6 if long_ else 4.2, 0.30, 0.35)
        pid = (1 if (i // 2) % 2 == 0 else 2) if long_ else 3
        polys.append((poly, pid))
        if long_: tips.append(t)
    polys = [pp for pp in polys if pp[1] == 3] + [pp for pp in polys if pp[1] != 3]
    m = majority_poly(polys)
    starcol = {1: (hx('fbe6a0'), GOLDI, GOLDLO), 2: (hx('fffaf0'), CREAM, hx('d9c7a2')), 3: (hx('f8a17a'), hx('eb5324'), hx('b8361f'))}
    for pid, (hi, base_, lo) in starcol.items():
        mk = m == pid
        img[mk] = base_
        pad = np.pad(mk, 1)
        img[mk & (~pad[2:, 1:-1] | ~pad[1:-1, 2:])] = lo
        img[mk & (~pad[:-2, 1:-1] | ~pad[1:-1, :-2]) & (pad[2:, 1:-1] & pad[1:-1, 2:])] = hi
    # outline the star
    st = m > 0
    pad = np.pad(st, 1)
    ring = ~st & (pad[:-2, 1:-1] | pad[2:, 1:-1] | pad[1:-1, :-2] | pad[1:-1, 2:])
    img[ring & (r < R - 1)] = INK
    pm = np.pad(m, 1)
    under = (m == 3) & ((pm[:-2, 1:-1] > 0) & (pm[:-2, 1:-1] != 3) | (pm[2:, 1:-1] > 0) & (pm[2:, 1:-1] != 3) | (pm[1:-1, :-2] > 0) & (pm[1:-1, :-2] != 3) | (pm[1:-1, 2:] > 0) & (pm[1:-1, 2:] != 3))
    img[under] = INK
    # the hub: a red bead
    img[r < 4.6] = INK
    img[r < 3.6] = hx('eb5324')
    img[(r < 2.2) & (u < 0) & (v < 0)] = hx('f8a17a')
    # bells at the four tips
    BELL = [".kkk.", "khhbk", "kbhbk", "kbksk", ".kkk."]
    pal = {'k': INK, 'h': hx('fffaf0'), 'b': hx('e0cfa8'), 's': hx('a8916a')}
    for (tx, ty) in tips:
        x0 = int(round(tx)) - 2; y0 = int(round(ty)) - 2
        for j, row in enumerate(BELL):
            for i, ch in enumerate(row):
                if ch in pal: img[y0 + j, x0 + i] = pal[ch]
    # paper's own edge shade, inside the hairline
    return img


if __name__ == '__main__':
    b = back()
    here = os.path.dirname(os.path.abspath(__file__))
    Image.fromarray(b).save(os.path.join(here, 'back.png'))
    Image.fromarray(b).resize((W * 5, H * 5), Image.NEAREST).save(os.path.join(here, 'back-x5.png'))
    print('ok')

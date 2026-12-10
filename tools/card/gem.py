"""tools/card/gem.py — the lock's card (S239, S241.1, the owner, 10 Dec 2026): his own drawing, face and back, kept as
drawn — resampled on its own pixel grid (70 x 101 the face, 71 x 101 the back), every ink mapped to ours, the two
sparkles beside the face taken out, the blur cleaned out of "JOKER" — nothing redrawn. From face-src.png and
back-src.png (his originals, cropped) beside this file; writes configs/home/.local/share/fedokawaii/card/face.png
and back.png (the deep red and gold back he picked, S241.1) and inks.txt (the art's own inks, as the chess men's:
exempt from the palette check, docs/design-system.md §13). Drawn on the lock at 4 screen px per art px.

  python3 tools/card/gem.py
"""

import os

import numpy as np
from PIL import Image
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(
    HERE, "..", "..", "configs", "home", ".local", "share", "fedokawaii", "card"
)


def hx(s):
    return np.array([int(s[i : i + 2], 16) for i in (0, 2, 4)], np.uint8)


# the source's inks, by name
SRC = {
    "out": "141d29",
    "navy": "192940",
    "white": "fefefe",
    "gold": "ba9d6f",
    "skin": "cfba95",
    "cream": "e3d8c2",
    "red": "9b2b38",
}
NAMES = list(SRC)
ANCH = np.array([hx(SRC[n]) for n in NAMES], float)
WEIGHT = {
    "out": 1.0,
    "navy": 1.5,
    "white": 1.0,
    "gold": 1.7,
    "skin": 1.2,
    "cream": 1.3,
    "red": 1.5,
}
B = 7  # source pixels per new pixel (the source's own are about 5.5): a little coarser


def labels(path):
    a = np.array(Image.open(path).convert("RGB")).astype(float)
    d = ((a[:, :, None, :] - ANCH[None, None]) ** 2).sum(-1)
    return d.argmin(-1)


def coarsen(lab, s=6.3, ox=0.0, oy=0.0):
    """resample on the drawing's own pixel grid (about 6.3 source px), reading each cell's middle"""
    h, w = lab.shape
    W_ = int((w - ox) // s)
    H_ = int((h - oy) // s)
    out = np.zeros((H_, W_), int)
    wts = np.array([WEIGHT[n] for n in NAMES])
    for y in range(H_):
        for x in range(W_):
            x0 = int(round(ox + x * s + s * 0.2))
            x1 = int(round(ox + (x + 1) * s - s * 0.2))
            y0 = int(round(oy + y * s + s * 0.2))
            y1 = int(round(oy + (y + 1) * s - s * 0.2))
            blk = lab[y0 : max(y1, y0 + 1), x0 : max(x1, x0 + 1)].ravel()
            c = np.bincount(blk, minlength=len(NAMES)) * wts
            out[y, x] = int(np.argmax(c))
    return out


def coarsen_blocks(lab):
    h, w = lab.shape
    H, W = h // B, w // B
    ox, oy = (w - W * B) // 2, (h - H * B) // 2
    out = np.zeros((H, W), int)
    wts = np.array([WEIGHT[n] for n in NAMES])
    for y in range(H):
        for x in range(W):
            blk = lab[
                oy + y * B : oy + (y + 1) * B, ox + x * B : ox + (x + 1) * B
            ].ravel()
            c = np.bincount(blk, minlength=len(NAMES)) * wts
            out[y, x] = int(np.argmax(c))
    return out


def drop_sparkles(lab):
    """the two little four-point stars left and right of the face: small gold islands on the paper"""
    g = lab == NAMES.index("gold")
    comp, n = ndimage.label(g)
    H, W = lab.shape
    for i in range(1, n + 1):
        ys, xs = np.nonzero(comp == i)
        cy, cx = ys.mean() / H, xs.mean() / W
        # the stars sit at about (0.28, 0.49) and (0.71, 0.52) of the card, each a few pixels
        if (
            len(ys) <= 24
            and 0.40 < cy < 0.62
            and (0.18 < cx < 0.36 or 0.62 < cx < 0.80)
        ):
            lab[comp == i] = NAMES.index("white")
    return lab


COLOURS = {
    "face": {
        "navy": "1c1916",
        "white": "f4ecd4",
        "gold": "b8862f",
        "skin": "dcc59a",
        "cream": "efe3c4",
        "red": "eb5324",
    },
    "back": {
        "navy": "1c1916",
        "white": "f4ecd4",
        "gold": "e2b540",
        "skin": "e2b540",
        "cream": "f5ecc2",
        "red": "eb5324",
    },
    "back_red": {
        "navy": "6e1212",
        "white": "f4ecd4",
        "gold": "e2b540",
        "skin": "e2b540",
        "cream": "f5ecc2",
        "red": "eb5324",
    },
}


def paint(lab, scheme):
    img = np.zeros(lab.shape + (4,), np.uint8)
    for i, n in enumerate(NAMES):
        if n == "out":
            continue
        m = lab == i
        img[m, :3] = hx(COLOURS[scheme][n])
        img[m, 3] = 255
    return img


def build():
    f = drop_sparkles(
        coarsen(labels(os.path.join(HERE, "face-src.png")), 5.65, 4.94, 0.0)
    )
    b = coarsen(labels(os.path.join(HERE, "back-src.png")), 5.65, 2.825, 2.825)
    b[b == NAMES.index("red")] = NAMES.index(
        "navy"
    )  # the back has no red: those were blur
    b[b == NAMES.index("skin")] = NAMES.index("gold")
    H_ = min(f.shape[0], b.shape[0])
    f, b = f[:H_], b[:H_]  # each keeps its own width (70 and 71): the turn centres them
    # 'out' only where it touches the picture's edge (the rounded corners); inside it was blur
    o = NAMES.index("out")
    for lab, fill in ((f, NAMES.index("navy")), (b, NAMES.index("navy"))):
        comp, n = ndimage.label(lab == o)
        edge_ids = set(np.unique(np.r_[comp[0], comp[-1], comp[:, 0], comp[:, -1]])) - {
            0
        }
        for i in range(1, n + 1):
            if i not in edge_ids:
                lab[comp == i] = fill
    N = {n: i for i, n in enumerate(NAMES)}
    Hf, Wf = f.shape
    # the word: gold and skin specks inside its letters were blur; they go to the ink
    band = f[int(Hf * 0.78) : int(Hf * 0.90), int(Wf * 0.22) : int(Wf * 0.70)]
    band[band == N["cream"]] = N["white"]
    band[np.isin(band, [N["gold"], N["skin"]])] = N["navy"]
    # the source's O lost one pixel to blur: close it
    if f[83, 31] == N["white"] and f[83, 30] == N["navy"] and f[82, 31] == N["navy"]:
        f[83, 31] = N["navy"]
    # lone specks of gold, skin or cream (1-2 px) take their neighbours' colour
    for lab in (f,):  # the face only: the back's fine gold lines are 1 px on purpose
        for name in ("gold", "skin", "cream"):
            comp, n = ndimage.label(lab == N[name])
            for i in range(1, n + 1):
                m = comp == i
                if m.sum() > 2:
                    continue
                ring = ndimage.binary_dilation(m) & ~m
                vals, cnt = np.unique(lab[ring], return_counts=True)
                lab[m] = vals[np.argmax(cnt)]
    # the bells: small paper holes shut inside the ink are the bells' gold
    comp, n = ndimage.label(np.isin(f, [N["white"], N["cream"]]))
    for i in range(1, n + 1):
        m = comp == i
        ys, xs = np.nonzero(m)
        in_word = (Hf * 0.78 < ys.mean() < Hf * 0.91) and (
            Wf * 0.2 < xs.mean() < Wf * 0.72
        )
        if m.sum() <= 4 and not in_word:
            ring = ndimage.binary_dilation(m) & ~m
            if (f[ring] == N["navy"]).mean() > 0.6:
                f[m] = N["gold"]
    # one corner shape for both cards: the face's, mirrored so all four match
    corner = f[:6, :6] == o
    corner = corner | corner[:, ::-1][:, ::-1]
    for lab in (f, b):
        for sy, sx in ((1, 1), (1, -1), (-1, 1), (-1, -1)):
            c = corner[::sy, ::sx]
            ys = slice(0, 6) if sy > 0 else slice(H_ - 6, H_)
            xs = slice(0, 6) if sx > 0 else slice(lab.shape[1] - 6, lab.shape[1])
            blk = lab[ys, xs]
            blk[c] = o
            blk[(~c) & (blk == o)] = NAMES.index("white")
    # the back's outermost ring is its paper: four pixels there were resampling noise (two red, a gold, a cream at
    # x 0 and 70, rows 1, 98, 99 — specks on the light desk), not his drawing; the face's ring is clean already
    ring = np.zeros(b.shape, bool)
    ring[0, :] = ring[-1, :] = ring[:, 0] = ring[:, -1] = True
    b[ring & ~np.isin(b, [o, NAMES.index("white")])] = NAMES.index("white")
    return f, b


if __name__ == "__main__":
    f, b = build()
    face, back = paint(f, "face"), paint(b, "back_red")
    os.makedirs(OUT, exist_ok=True)
    for n, im in (("face", face), ("back", back)):
        Image.fromarray(im, "RGBA").save(os.path.join(OUT, f"{n}.png"), optimize=True)
    inks = sorted(
        {
            "%02x%02x%02x" % tuple(p[:3])
            for im in (face, back)
            for p in im.reshape(-1, 4)
            if p[3]
        }
    )
    with open(os.path.join(OUT, "inks.txt"), "w") as fh:
        fh.write(
            "# the card's own inks (tools/card/gem.py: his drawing in our colours; art inks, as the chess men's)\n"
        )
        fh.write("".join(i + "\n" for i in inks))
    print("card: face", f.shape[::-1], "back", b.shape[::-1], "inks", " ".join(inks))

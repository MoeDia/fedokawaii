"""The lock: the card face down over a password box; shake when wrong, turn over and grin when right."""
import os, math
import numpy as np
from PIL import Image
import j2, back as backmod

HERE = os.path.dirname(os.path.abspath(__file__))
def hx(s): return np.array([int(s[i:i + 2], 16) for i in (0, 2, 4)], np.uint8)

THEME = {
    'dark': dict(desk=hx('100e0d'), surf=hx('1c1916'), hair=hx('60281e'), gold=hx('e2b540'), acc=hx('eb5324')),
    'light': dict(desk=hx('f1ebd7'), surf=hx('ecdfb3'), hair=hx('b07864'), gold=hx('986f2d'), acc=hx('a84222')),
}
SW, SH = 1920, 1080
S = 2
CW, CH = j2.W * S, j2.H * S             # 300 x 420
CX0 = (SW - CW) // 2; CY0 = 250
BOX_W, BOX_H = CW, 40
BX0 = CX0; BY0 = CY0 + CH + 32

FRONTS = {m: np.array(j2.front(m)) for m in ('smile', 'grin', 'wink')}
BACK = backmod.back()


def frame_a(img, x0, y0, x1, y1, T, stairs=True):
    """1 px hairline round (x0,y0)-(x1,y1) inclusive, square corners, gold stair 4,3,2,1 from (2,2)"""
    img[y0, x0:x1 + 1] = T['hair']; img[y1, x0:x1 + 1] = T['hair']
    img[y0:y1 + 1, x0] = T['hair']; img[y0:y1 + 1, x1] = T['hair']
    if not stairs or x1 - x0 < 16: return
    for cx, sx in ((x0, 1), (x1, -1)):
        for cy, sy in ((y0, 1), (y1, -1)):
            for row, n in enumerate((4, 3, 2, 1)):
                for k in range(n):
                    img[cy + sy * (2 + row), cx + sx * (2 + k)] = T['gold']


def dot(img, cx, cy, col):
    # an 8 px round dot
    rows = ["..XXXX..", ".XXXXXX.", "XXXXXXXX", "XXXXXXXX", "XXXXXXXX", "XXXXXXXX", ".XXXXXX.", "..XXXX.."]
    for j, r in enumerate(rows):
        for i, ch in enumerate(r):
            if ch == 'X': img[cy - 4 + j, cx - 4 + i] = col


def card_img(face, width_frac=1.0):
    art = BACK if face == 'back' else FRONTS[face]
    cols = max(1, int(round(j2.W * width_frac)))
    idx = np.clip(((np.arange(cols) + 0.5) * j2.W / cols).astype(int), 0, j2.W - 1)
    a = art[:, idx]
    return a.repeat(S, 0).repeat(S, 1)


def screen(T, face='back', keys=0, dx=0, width_frac=1.0, caret=True):
    img = np.zeros((SH, SW, 3), np.uint8); img[:] = T['desk']
    c = card_img(face, width_frac)
    w = c.shape[1]
    x = CX0 + (CW - w) // 2 + dx
    img[CY0:CY0 + CH, x:x + w] = c
    frame_a(img, x - 1, CY0 - 1, x + w, CY0 + CH, T, stairs=width_frac > 0.2)
    # the box
    img[BY0:BY0 + BOX_H, BX0:BX0 + BOX_W] = T['surf']
    frame_a(img, BX0 - 1, BY0 - 1, BX0 + BOX_W, BY0 + BOX_H, T)
    n = min(keys, 16)
    step = 16
    total = n * step + (6 if caret else 0)
    sx = BX0 + (BOX_W - total) // 2 + 8
    cy = BY0 + BOX_H // 2
    for i in range(n):
        dot(img, sx + i * step, cy, T['acc'])
    if caret:
        cxp = sx + n * step - 4 + (2 if n else 0)
        img[cy - 8:cy + 8, cxp:cxp + 2] = T['acc']
    return img


CROP = (CX0 - 150, CY0 - 50, CX0 + CW + 150, BY0 + BOX_H + 50)


def crop(img):
    x0, y0, x1, y1 = CROP
    return img[y0:y1, x0:x1]


def sequence(T):
    """(frame, ms) for: idle, type 6, wrong (shake), type 9, right (turn over, grin, wink)"""
    seq = [(screen(T), 900)]
    for k in range(1, 7):
        seq.append((screen(T, keys=k), 140))
    seq.append((screen(T, keys=6), 250))
    for dx in (-10, 10, -8, 8, -5, 5, -2, 0):
        seq.append((screen(T, keys=6, dx=dx, caret=False), 40))
    seq.append((screen(T), 600))
    for k in range(1, 10):
        seq.append((screen(T, keys=k), 120))
    seq.append((screen(T, keys=9), 250))
    N = 6
    for i in range(1, N + 1):          # the back narrows to its edge
        seq.append((screen(T, 'back', keys=9, width_frac=math.cos(i / N * math.pi / 2) or 0.01, caret=False), 34))
    for i in range(N - 1, -1, -1):     # the face widens
        seq.append((screen(T, 'smile', keys=9, width_frac=math.cos(i / N * math.pi / 2), caret=False), 34))
    seq.append((screen(T, 'smile', keys=9, caret=False), 350))
    seq.append((screen(T, 'grin', keys=9, caret=False), 450))
    seq.append((screen(T, 'wink', keys=9, caret=False), 900))
    desk = np.zeros((SH, SW, 3), np.uint8); desk[:] = T['desk']
    seq.append((desk, 700))
    return seq


if __name__ == '__main__':
    out = os.path.join(HERE, 'lockout'); os.makedirs(out, exist_ok=True)
    for th in ('dark', 'light'):
        T = THEME[th]
        seq = sequence(T)
        frames = [Image.fromarray(crop(f)) for f, _ in seq]
        frames[0].save(os.path.join(out, f'lock-{th}.gif'), save_all=True, append_images=frames[1:],
                       duration=[d for _, d in seq], loop=0, disposal=1, optimize=False)
        Image.fromarray(screen(T, keys=6)).save(os.path.join(out, f'full-{th}-typing.png'))
        Image.fromarray(screen(T, 'wink', keys=0, caret=False)).save(os.path.join(out, f'full-{th}-wink.png'))
    print('ok')

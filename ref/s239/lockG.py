"""The owner's card on the lock: face down, shake when wrong, turn to the joker when right."""
import os
import numpy as np
from PIL import Image
from lockcards import THEME, blank, box, frame_a, turn_fracs, SW

HERE = os.path.dirname(os.path.abspath(__file__))
S = 4

def load(name):
    return np.array(Image.open(os.path.join(HERE, f'gem/{name}.png')).convert('RGBA'))

def draw(img, art, cx, y, frac=1.0):
    h, w = art.shape[:2]
    cols = max(1, int(round(w * frac)))
    idx = np.clip(((np.arange(cols) + 0.5) * w / cols).astype(int), 0, w - 1)
    a = art[:, idx].repeat(S, 0).repeat(S, 1)
    x0 = cx - a.shape[1] // 2
    sub = img[y:y + a.shape[0], x0:x0 + a.shape[1]]
    m = a[:, :, 3] > 0
    sub[m] = a[:, :, :3][m]

def sequence(T, backname):
    FACE = load('face'); BACK = load(backname)
    ch = FACE.shape[0] * S; cw = BACK.shape[1] * S
    cx = SW // 2; y = 230; by = y + ch + 32
    bw = cw; bx = cx - bw // 2
    def fr(keys, art=BACK, dx=0, frac=1.0, caret=True):
        img = blank(T); draw(img, art, cx + dx, y, frac); box(img, bx, by, bw, keys, T, caret); return img
    seq = [(fr(0), 900)] + [(fr(k), 130) for k in range(1, 7)] + [(fr(6), 250)]
    seq += [(fr(6, dx=d, caret=False), 40) for d in (-10, 10, -8, 8, -5, 5, -2, 0)] + [(fr(0), 600)]
    seq += [(fr(k), 120) for k in range(1, 10)] + [(fr(9), 250)]
    seq += [(fr(9, FACE if f else BACK, frac=q, caret=False), 34) for f, q in turn_fracs()]
    seq += [(fr(9, FACE, caret=False), 1200), (blank(T), 600)]
    return seq, (bx - 160, y - 40, bx + bw + 160, by + 80)

if __name__ == '__main__':
    out = os.path.join(HERE, 'lockG'); os.makedirs(out, exist_ok=True)
    for backname in ('back', 'back-red'):
        for th in ('dark', 'light'):
            seq, (x0, y0, x1, y1) = sequence(THEME[th], backname)
            fr = [Image.fromarray(f[y0:y1, x0:x1]) for f, _ in seq]
            fr[0].save(os.path.join(out, f'lock-{backname}-{th}.gif'), save_all=True, append_images=fr[1:], duration=[d for _, d in seq], loop=0, disposal=1)
    print('ok')

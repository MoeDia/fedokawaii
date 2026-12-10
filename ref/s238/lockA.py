"""Design A, final: one card face down; wrong = it shakes; right = it turns to the joker, then the desktop."""
import os
import numpy as np
from PIL import Image
import card2
from lockcards import THEME, blank, draw_card, box, turn_fracs, SW

HERE = os.path.dirname(os.path.abspath(__file__))
BACK = card2.back(); FACE = card2.face()

def sequence(T):
    S = 2; cw, ch = card2.W * S, card2.H * S
    x = (SW - cw) // 2; y = 250; by = y + ch + 32
    def fr(keys, art=BACK, dx=0, frac=1.0, caret=True):
        img = blank(T); draw_card(img, art, x + dx, y, S, T, frac); box(img, x, by, cw, keys, T, caret); return img
    seq = [(fr(0), 900)] + [(fr(k), 130) for k in range(1, 7)] + [(fr(6), 250)]
    seq += [(fr(6, dx=d, caret=False), 40) for d in (-10, 10, -8, 8, -5, 5, -2, 0)] + [(fr(0), 600)]
    seq += [(fr(k), 120) for k in range(1, 10)] + [(fr(9), 250)]
    seq += [(fr(9, FACE if f else BACK, frac=q, caret=False), 34) for f, q in turn_fracs()]
    seq += [(fr(9, FACE, caret=False), 1200), (blank(T), 600)]
    return seq, (x - 160, y - 40, x + cw + 160, by + 80)

if __name__ == '__main__':
    out = os.path.join(HERE, 'lockA'); os.makedirs(out, exist_ok=True)
    for th in ('dark', 'light'):
        seq, (x0, y0, x1, y1) = sequence(THEME[th])
        fr = [Image.fromarray(f[y0:y1, x0:x1]) for f, _ in seq]
        fr[0].save(os.path.join(out, f'lock-A-{th}.gif'), save_all=True, append_images=fr[1:], duration=[d for _, d in seq], loop=0, disposal=1)
        Image.fromarray(seq[0][0]).save(os.path.join(out, f'lock-A-{th}-full.png'))
    print('ok')

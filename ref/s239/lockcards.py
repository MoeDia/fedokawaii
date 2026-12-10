"""Three simple card locks. Each frame: the desk, cards (back or face, squashed for the turn), the box."""
import os, math
import numpy as np
from PIL import Image
import cards

HERE = os.path.dirname(os.path.abspath(__file__))
hx = cards.hx
THEME = {
    'dark': dict(desk=hx('100e0d'), hair=hx('60281e'), gold=hx('e2b540'), acc=hx('eb5324')),
    'light': dict(desk=hx('f1ebd7'), hair=hx('b07864'), gold=hx('986f2d'), acc=hx('a84222')),
}
SW, SH = 1920, 1080


def frame_a(img, x0, y0, x1, y1, T, stairs=True):
    img[y0, x0:x1 + 1] = T['hair']; img[y1, x0:x1 + 1] = T['hair']
    img[y0:y1 + 1, x0] = T['hair']; img[y0:y1 + 1, x1] = T['hair']
    if not stairs or x1 - x0 < 16: return
    for cx, sx in ((x0, 1), (x1, -1)):
        for cy, sy in ((y0, 1), (y1, -1)):
            for row, n in enumerate((4, 3, 2, 1)):
                for k in range(n):
                    img[cy + sy * (2 + row), cx + sx * (2 + k)] = T['gold']


def draw_card(img, art, x, y, S, T, frac=1.0):
    h, w = art.shape[:2]
    cols = max(1, int(round(w * frac)))
    idx = np.clip(((np.arange(cols) + 0.5) * w / cols).astype(int), 0, w - 1)
    a = art[:, idx].repeat(S, 0).repeat(S, 1)
    x0 = x + (w * S - a.shape[1]) // 2
    img[y:y + a.shape[0], x0:x0 + a.shape[1]] = a
    frame_a(img, x0 - 1, y - 1, x0 + a.shape[1], y + a.shape[0], T, stairs=frac > 0.3)


DOT = ["..XXXX..", ".XXXXXX.", "XXXXXXXX", "XXXXXXXX", "XXXXXXXX", "XXXXXXXX", ".XXXXXX.", "..XXXX.."]


def box(img, x, y, w, keys, T, caret=True):
    frame_a(img, x - 1, y - 1, x + w, y + 40, T)
    n = min(keys, 16); step = 16
    total = n * step + (6 if caret else 0)
    sx = x + (w - total) // 2 + 8; cy = y + 20
    for i in range(n):
        for j, r in enumerate(DOT):
            for k, ch in enumerate(r):
                if ch == 'X': img[cy - 4 + j, sx + i * step - 4 + k] = T['acc']
    if caret:
        cxp = sx + n * step - 4 + (2 if n else 0)
        img[cy - 8:cy + 8, cxp:cxp + 2] = T['acc']


def blank(T):
    img = np.zeros((SH, SW, 3), np.uint8); img[:] = T['desk']; return img


def turn_fracs(N=6):
    out = [(False, math.cos(i / N * math.pi / 2) or 0.02) for i in range(1, N + 1)]
    out += [(True, math.cos(i / N * math.pi / 2)) for i in range(N - 1, -1, -1)]
    return out


# ---------------- A: one card, the ace of spades
def concept_a(T):
    S = 4; cw, ch = 64 * S, 90 * S
    x = (SW - cw) // 2; y = 250; by = y + ch + 32
    back = cards.back(); ace = cards.face('A', 's')
    def fr(keys, art=back, dx=0, frac=1.0, caret=True):
        img = blank(T); draw_card(img, art, x + dx, y, S, T, frac); box(img, x, by, cw, keys, T, caret); return img
    seq = [(fr(0), 800)] + [(fr(k), 130) for k in range(1, 7)] + [(fr(6), 250)]
    seq += [(fr(6, dx=d, caret=False), 40) for d in (-10, 10, -8, 8, -5, 5, -2, 0)] + [(fr(0), 600)]
    seq += [(fr(k), 120) for k in range(1, 10)] + [(fr(9), 250)]
    seq += [(fr(9, ace if f else back, frac=q, caret=False), 34) for f, q in turn_fracs()]
    seq += [(fr(9, ace, caret=False), 1200), (blank(T), 600)]
    return seq, (x - 160, y - 40, x + cw + 160, by + 80)


# ---------------- B: a hand of five, turned one by one into a royal flush
def concept_b(T):
    S = 3; cw, ch = 64 * S, 90 * S
    gap = 132
    xs = [(SW - (cw + 4 * gap)) // 2 + i * gap for i in range(5)]
    y = 280; by = y + ch + 40
    bw = 360; bx = (SW - bw) // 2
    back = cards.back()
    faces = [cards.face(r, 'h') for r in ('10', 'J', 'Q', 'K', 'A')]
    def fr(keys, states=None, dx=0, caret=True):
        img = blank(T)
        states = states or [(back, 1.0)] * 5
        for x0, (art, q) in zip(xs, states):
            draw_card(img, art, x0 + dx, y, S, T, q)
        box(img, bx, by, bw, keys, T, caret)
        return img
    seq = [(fr(0), 800)] + [(fr(k), 130) for k in range(1, 7)] + [(fr(6), 250)]
    seq += [(fr(6, dx=d, caret=False), 40) for d in (-10, 10, -8, 8, -5, 5, -2, 0)] + [(fr(0), 600)]
    seq += [(fr(k), 120) for k in range(1, 10)] + [(fr(9), 250)]
    tf = turn_fracs()
    # each card starts its turn 3 steps after the one before
    total = len(tf) + 3 * 4
    for t in range(total):
        st = []
        for i in range(5):
            k = t - 3 * i
            if k < 0: st.append((back, 1.0))
            elif k >= len(tf): st.append((faces[i], 1.0))
            else:
                f, q = tf[k]; st.append((faces[i] if f else back, q))
        seq.append((fr(9, st, caret=False), 34))
    seq += [(fr(9, [(f, 1.0) for f in faces], caret=False), 1300), (blank(T), 600)]
    return seq, (xs[0] - 60, y - 40, xs[-1] + cw + 60, by + 80)


# ---------------- C: every key deals a card face down; the right word turns them all
def concept_c(T):
    S = 2; cw, ch = 64 * S, 90 * S
    step = 44
    y = 400
    back = cards.back()
    ranks = [('A', 's'), ('K', 'h'), ('Q', 'c'), ('J', 'd'), ('10', 's'), ('A', 'h'), ('K', 'c'), ('Q', 'd'), ('J', 's')]
    def row(n):
        w = cw + step * (n - 1) if n else 0
        return [(SW - w) // 2 + i * step for i in range(n)]
    def fr(n, states=None, dx=0, caret=True):
        img = blank(T)
        xs = row(n)
        states = states or [(back, 1.0)] * n
        for x0, (art, q) in zip(xs, states):
            draw_card(img, art, x0 + dx, y, S, T, q)
        if caret:
            cx = (xs[-1] + cw + 16) if n else SW // 2
            img[y + ch // 2 - 12:y + ch // 2 + 12, cx:cx + 2] = T['acc']
        return img
    seq = [(fr(0), 800)] + [(fr(k), 130) for k in range(1, 7)] + [(fr(6), 250)]
    seq += [(fr(6, dx=d, caret=False), 40) for d in (-10, 10, -8, 8, -5, 5, -2, 0)]
    # wrong: the cards go back to nothing, one by one from the right
    seq += [(fr(k, caret=False), 50) for k in range(5, -1, -1)] + [(fr(0), 500)]
    seq += [(fr(k), 120) for k in range(1, 10)] + [(fr(9), 250)]
    tf = turn_fracs(5)
    faces = [cards.face(r, s) for r, s in ranks]
    total = len(tf) + 2 * 8
    for t in range(total):
        st = []
        for i in range(9):
            k = t - 2 * i
            if k < 0: st.append((back, 1.0))
            elif k >= len(tf): st.append((faces[i], 1.0))
            else:
                f, q = tf[k]; st.append((faces[i] if f else back, q))
        seq.append((fr(9, st, caret=False), 34))
    seq += [(fr(9, [(f, 1.0) for f in faces], caret=False), 1300), (blank(T), 600)]
    xs = row(9)
    return seq, (xs[0] - 120, y - 80, xs[-1] + cw + 120, y + ch + 80)


if __name__ == '__main__':
    out = os.path.join(HERE, 'cardlock'); os.makedirs(out, exist_ok=True)
    for name, fn in (('A-one-ace', concept_a), ('B-royal-flush', concept_b), ('C-deal-a-card-per-key', concept_c)):
        for th in ('dark', 'light'):
            seq, (x0, y0, x1, y1) = fn(THEME[th])
            frames = [Image.fromarray(f[y0:y1, x0:x1]) for f, _ in seq]
            frames[0].save(os.path.join(out, f'{name}-{th}.gif'), save_all=True, append_images=frames[1:],
                           duration=[d for _, d in seq], loop=0, disposal=1)
            # one still: the end state
            Image.fromarray(seq[-2][0][y0:y1, x0:x1]).save(os.path.join(out, f'{name}-{th}-end.png'))
            Image.fromarray(seq[7][0][y0:y1, x0:x1]).save(os.path.join(out, f'{name}-{th}-typing.png'))
            print(name, th, frames[0].size, len(frames))

from PIL import Image, ImageDraw, ImageFont
import os
HERE = os.path.dirname(os.path.abspath(__file__))
FONT = ImageFont.truetype(os.path.join(HERE, 'SumiUI.ttf'), 14)

def hx(s): return s if isinstance(s, tuple) else tuple(int(s[i:i+2], 16) for i in (0, 2, 4))
T = {
 'dark': dict(desk='100e0d', surf='1c1916', edge='2d251e', edge2='3c2f22', faint='bea881', muted='d6bf9a',
              text='ead5a8', strong='f5ecc2', acc='eb5324', gold='e2b540', hair='60281e',
              face='f5ecc2', out='100e0d', ink2='d6bf9a'),
 'light': dict(desk='f1ebd7', surf='ecdfb3', edge='dfcc9c', edge2='d7bc8c', faint='3b4a44', muted='293936',
               text='122625', strong='121b1b', acc='a84222', gold='986f2d', hair='b07864',
               face='f1ebd7', out='122625', ink2='293936'),
}
T = {k: {n: hx(v) for n, v in d.items()} for k, d in T.items()}
S = 2  # art pixel = 2 screen px (as the chess men)

def text(d, xy, s, c, anchor=None):
    d.fontmode = '1'
    d.text(xy, s, font=FONT, fill=c)

def tw(s): return int(FONT.getlength(s))

def jester(d, cx, cy, P, teeth=None, flip=False, r=11):
    """Jester head at art res. cy = centre of face."""
    A, K, F, O, B = P['acc'], P['ink2'], P['face'], P['out'], P['strong']
    top = cy - r
    # hat points
    pts = [
        ([(cx - r, top + 2), (cx - 3, top - 2), (cx - r - 8, top - 12), (cx - r - 7, top - 4)], A),
        ([(cx + r, top + 2), (cx + 3, top - 2), (cx + r + 8, top - 12), (cx + r + 7, top - 4)], A),
        ([(cx - 6, top), (cx + 6, top), (cx, top - 17)], K),
    ]
    for poly, c in pts:
        d.polygon(poly, fill=c, outline=O)
    for bx, by in [(cx - r - 8, top - 12), (cx + r + 8, top - 12), (cx, top - 17)]:
        d.ellipse([bx - 2, by - 2, bx + 2, by + 2], fill=B, outline=O)
    # face
    d.ellipse([cx - r + 1, top, cx + r - 1, cy + r], fill=F, outline=O)
    # band
    d.rectangle([cx - r, top, cx + r, top + 3], fill=A, outline=O)
    for i in range(cx - r + 2, cx + r - 1, 4):
        d.point((i, top + 1), fill=F); d.point((i + 1, top + 2), fill=F)
    # eyes, and a harlequin diamond under each
    for ex in (cx - 6, cx + 4):
        d.rectangle([ex, cy - 4, ex + 1, cy - 3], fill=O)
        for px, py in ((1, 0), (0, 1), (1, 1), (2, 1), (1, 2)):
            d.point((ex - 1 + px + (0 if ex < cx else 1), cy - 1 + py), fill=A)
    # mouth
    my = cy + 5
    if not teeth:
        d.line([(cx - 4, my), (cx + 4, my)], fill=O)
        d.point((cx - 5, my - 1), fill=O); d.point((cx + 5, my - 1), fill=O)
    else:
        n = min(teeth, 8)
        w = 4 + n            # the grin widens with every key
        d.line([(cx - w, my), (cx + w, my)], fill=O)
        d.point((cx - w - 1, my - 1), fill=O); d.point((cx + w + 1, my - 1), fill=O)
        for x in range(cx - w + 1, cx + w):
            depth = 3 if abs(x - cx) < w - 3 else (2 if abs(x - cx) < w - 1 else 1)
            for y in range(my + 1, my + depth + 1):
                d.point((x, y), fill=A)
            d.point((x, my + depth + 1), fill=O)
        # teeth along the top lip, from the middle out, one per key
        slots = sorted(range(-(w - 2), w - 1, 2), key=lambda k: (abs(k), k))
        for k in slots[:teeth]:
            d.point((cx + k, my + 1), fill=F)
    # collar: points down, two inks, no outline
    y0 = cy + r - 1
    d.line([(cx - r - 1, y0 - 1), (cx + r + 1, y0 - 1)], fill=O)
    for i, x in enumerate(range(cx - r - 1, cx + r, 5)):
        c = A if i % 2 == 0 else K
        d.polygon([(x, y0), (x + 4, y0), (x + 2, y0 + 4)], fill=c)


def frameA(img, box, P):
    """1 px hairline, square drawn corners, gold stair 4,3,2,1 from (2,2), no shadow."""
    d = ImageDraw.Draw(img)
    x0, y0, x1, y1 = box
    d.rectangle(box, outline=hx(P['hair']))
    g = hx(P['gold'])
    for (cx, sx), (cy, sy) in [((x0, 1), (y0, 1)), ((x1, -1), (y0, 1)), ((x0, 1), (y1, -1)), ((x1, -1), (y1, -1))]:
        for row, n in enumerate((4, 3, 2, 1)):
            for k in range(n):
                img.putpixel((cx + sx * (2 + k), cy + sy * (2 + row)), g)


def screen(P, card_fn, keys, W=1920, H=1080, cw=92, ch=128):
    img = Image.new('RGB', (W, H), hx(P['desk']))
    art = Image.new('RGB', (cw, ch), hx(P['surf']))
    ad = ImageDraw.Draw(art)
    card_fn(ad, art, P, keys, cw, ch)
    art = art.resize((cw * S, ch * S), Image.NEAREST)
    x = (W - cw * S) // 2; y = (H - ch * S) // 2 - 20
    img.paste(art, (x, y))
    frameA(img, (x - 1, y - 1, x + cw * S, y + ch * S), P)
    return img, (x, y, cw * S, ch * S)

# ---------------- the five cards ----------------

def v1_back(d, art, P, keys, w, h):
    """Face down. Each key lights one diamond of the back's lattice."""
    cols, rows = 6, 9
    gx = (w - 16) / cols; gy = (h - 16) / rows
    n = 0
    for r in range(rows):
        for c in range(cols):
            cx = int(8 + gx * c + gx / 2); cy = int(8 + gy * r + gy / 2)
            lit = n < keys
            col = P['acc'] if lit else P['edge2']
            d.polygon([(cx, cy - 4), (cx + 4, cy), (cx, cy + 4), (cx - 4, cy)], outline=col, fill=P['acc'] if lit else None)
            n += 1


def v2_grin(d, art, P, keys, w, h):
    """The joker grins wider with every key."""
    jester(d, w // 2, 66, P, teeth=keys, r=15)
    text(d, (5, 4), 'J', P['acc']); text(d, (5, 16), '★', P['acc'])
    # mirrored corner
    sub = Image.new('RGB', (9, 26), P['surf'] if isinstance(P['surf'], tuple) else hx(P['surf']))
    sd = ImageDraw.Draw(sub); text(sd, (0, 0), 'J', P['acc']); text(sd, (0, 12), '★', P['acc'])
    art.paste(sub.rotate(180), (w - 14, h - 30))
    lab = 'JOKER'
    text(d, ((w - tw(lab)) // 2, h - 22), lab, P['muted'])


def v3_fool(d, art, P, keys, w, h):
    """Tarot 0, The Fool. Each key puts a star in his sky."""
    s = '0'; text(d, ((w - tw(s)) // 2, 5), s, P['acc'])
    d.line([(10, 21), (w - 11, 21)], fill=P['edge2'])
    d.line([(10, h - 24), (w - 11, h - 24)], fill=P['edge2'])
    lab = 'THE FOOL'; text(d, ((w - tw(lab)) // 2, h - 21), lab, P['muted'])
    stars = [(18, 32), (70, 30), (44, 28), (28, 44), (62, 46), (14, 56), (80, 58), (36, 34), (54, 38), (74, 40),
             (22, 66), (68, 64)]
    for i, (sx, sy) in enumerate(stars):
        if i < keys:
            c = P['acc']
            d.point((sx, sy), fill=c)
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                d.point((sx + dx, sy + dy), fill=c)
        else:
            d.point((sx, sy), fill=P['edge2'])
    jester(d, w // 2, 82, P, r=10)


def v4_court(d, art, P, keys, w, h):
    """A court card, mirrored; the line where the halves meet holds the keys as suits."""
    half = Image.new('RGB', (w, h // 2), hx(P['surf']))
    hd = ImageDraw.Draw(half)
    jester(hd, w // 2 + 6, 40, P, r=11)
    text(hd, (5, 3), 'J', P['acc']); text(hd, (5, 15), 'K', P['acc'])
    art.paste(half, (0, 0))
    art.paste(half.rotate(180), (0, h - h // 2))
    my = h // 2
    d.rectangle([3, my - 7, w - 4, my + 6], fill=P['surf'])
    d.line([(3, my - 7), (w - 4, my - 7)], fill=P['edge2']); d.line([(3, my + 6), (w - 4, my + 6)], fill=P['edge2'])
    suits = '♠♥♣♦'
    n = min(keys, 10)
    total = n * 8
    x = (w - total) // 2
    for i in range(n):
        c = P['acc'] if suits[i % 4] in '♥♦' else P['text']
        text(d, (x + i * 8, my - 8), suits[i % 4], c)
    if keys == 0:
        d.line([(w // 2, my - 4), (w // 2, my + 3)], fill=P['acc'])


def v5_bare(d, art, P, keys, w, h):
    """Bare: one big J wearing the jester's hat, the keys as pips under it."""
    A, K, O, B = P['acc'], P['ink2'], P['out'], P['strong']
    cx = w // 2 + 3
    # the J, drawn: a cap bar, a stem, a hook
    d.rectangle([cx - 9, 40, cx + 6, 44], fill=A)
    d.rectangle([cx, 40, cx + 5, 80], fill=A)
    d.rectangle([cx - 14, 76, cx + 5, 81], fill=A)
    d.rectangle([cx - 19, 66, cx - 14, 79], fill=A)
    # the hat sits on the cap bar
    hx0 = cx - 2; top = 39
    d.polygon([(hx0 - 9, top), (hx0 + 9, top), (hx0 + 6, top - 3), (hx0 - 6, top - 3)], fill=K, outline=O)
    d.polygon([(hx0 - 9, top - 3), (hx0 - 1, top - 3), (hx0 - 8, top - 9), (hx0 - 15, top - 12), (hx0 - 14, top - 5)], fill=A, outline=O)
    d.polygon([(hx0 + 9, top - 3), (hx0 + 1, top - 3), (hx0 + 8, top - 9), (hx0 + 15, top - 12), (hx0 + 14, top - 5)], fill=A, outline=O)
    d.polygon([(hx0 - 5, top - 3), (hx0 + 5, top - 3), (hx0, top - 15)], fill=K, outline=O)
    for bx, by in ((hx0 - 15, top - 12), (hx0 + 15, top - 12), (hx0, top - 15)):
        d.ellipse([bx - 2, by - 2, bx + 2, by + 2], fill=B, outline=O)
    y = 100
    tot = 12 * 5 - 2
    x0 = (w - tot) // 2
    for i in range(12):
        x = x0 + i * 5
        if i < min(keys, 12):
            d.rectangle([x, y, x + 2, y + 2], fill=A)
        else:
            d.point((x + 1, y + 1), fill=P['edge2'])


VARIANTS = [
    ('1-face-down', v1_back, 'Face down: each key lights one diamond on the back; Enter turns the card over'),
    ('2-grin', v2_grin, 'The grin: the joker grins wider, one tooth per key'),
    ('3-the-fool', v3_fool, 'Tarot 0, The Fool: each key puts a star in his sky'),
    ('4-court', v4_court, 'Court card: mirrored halves, the keys appear as suits on the seam'),
    ('5-bare-j', v5_bare, 'Bare: one big J wearing the hat, the keys as pips under it'),
]

if __name__ == '__main__':
    out = os.path.join(HERE, 'out'); os.makedirs(out, exist_ok=True)
    for name, fn, cap in VARIANTS:
        panels = []
        for theme, keys in (('dark', 0), ('dark', 6), ('light', 6)):
            P = T[theme]
            img, (x, y, cw, ch) = screen(P, fn, keys)
            pad = 60
            crop = img.crop((x - pad, y - pad, x + cw + pad, y + ch + pad))
            panels.append((crop.resize((crop.width * 2, crop.height * 2), Image.NEAREST), theme, keys))
            if theme == 'dark' and keys == 6:
                img.save(os.path.join(out, f'{name}-full.png'))
        pw, ph = panels[0][0].size
        sheet = Image.new('RGB', (pw * 3 + 40, ph + 70), (40, 38, 36))
        sd = ImageDraw.Draw(sheet)
        sd.fontmode = '1'
        f2 = ImageFont.truetype(os.path.join(HERE, 'SumiUI.ttf'), 28)
        sd.text((16, 12), f'{name[0]}  ·  {cap}', font=f2, fill=(234, 213, 168))
        for i, (p, theme, keys) in enumerate(panels):
            sheet.paste(p, (10 + i * (pw + 10), 60))
            lab = f'{theme}, ' + ('nothing typed' if keys == 0 else f'{keys} keys typed')
            sd.text((10 + i * (pw + 10) + 10, 60 + ph - 34), lab, font=f2, fill=(150, 140, 120))
        sheet.save(os.path.join(out, f'joker-{name}.png'))
        print(name, sheet.size)

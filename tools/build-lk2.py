#!/usr/bin/env python3
"""tools/build-lk2.py — the lock LK-2 "dmg" (r28 sa31, his pick S35) as kawa-lockmod's parts, at the
Game Boy's own pixels: a 480 × 270 scene the module shows at 4× on 1080p (pixel for pixel), the Game Boy
screen 160 × 144 in its middle, nothing else on the screen (no clock, date or power: S35, "Focus").
    build-lk2.py [OUT]          OUT/dark, OUT/light (OUT: configs/home/.local/share/fedokawaii, the shipped lock): lock-scene.png/.txt, lock-NAME.png strips,
                                lock-samurai.png/.txt (the tanuki), lock-marks.png (a heart a key),
                                lock-glass.png (the glass, 4 ×), lock-layout.png (EN, ع: s79a),
                                lock-says.png (his lines), lock-opens.png (the gate sliding open), lock-walk.png (the
                                view walking through, the open gate and what lies beyond it above)
                                and GREET/dark, GREET/light (GREET: configs/setup/greeter, or OUT when OUT is given):
                                the login's twin (kawa-greet), the same parts as greet-NAME, his own lines (GREET_SAYS)
    build-lk2.py [OUT [GREET]]  the same, GREET named
    build-lk2.py OUT --look     and OUT/MOOD-look.png: every part at its first frame, 4× (to look at)
Drawing from tools/lk-options.py (the option he picked), the scene re-centred; the colours the theme's own
(S41, "fits the theme colors perfectly"): the four shades, the case and the bezel are tokens of
tools/wada-palette.py (TOKENS below), the shades lightest to darkest, a step of 0.18-0.27 in OKLab L each."""
import importlib.util
import pathlib
import sys

import numpy as np
from PIL import Image

sys.dont_write_bytecode = True
_spec = importlib.util.spec_from_file_location("lk", pathlib.Path(__file__).with_name("lk-options.py"))
lk = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(lk)
_spec = importlib.util.spec_from_file_location("wada", pathlib.Path(__file__).with_name("wada-palette.py"))
wada = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(wada)

# the Game Boy's four shades (0 the lightest) and its case and bezel, as the theme's tokens. OKLab L:
# dark  text .86, art_olive .63, hi .36, lo .18 (lamp-lit sumi; lo a step under the case: the screen sits deeper)
# light view .95, art_olive .72, muted .49, text .25 (paper, olive, sage, slate: the old green-grey, from the theme)
TOKENS = {"dark": dict(s=("text", "art_olive", "hi", "lo"), case="ground", bezel="edge"),
          "light": dict(s=("view", "art_olive", "muted", "text"), case="ground", bezel="art_ink")}
_P = wada.palette()[0]
for _m, _t in TOKENS.items():
    lk.PAL2[_m] = dict(lk.PAL2[_m], s=tuple(_P[_m][k] for k in _t["s"]), case=_P[_m][_t["case"]],
                       bezel=_P[_m][_t["bezel"]])

SW, SH = 480, 270
GX, GY = 160, 63                       # the Game Boy screen's top-left, centred
TX, TY = 112, 66                       # the tanuki's head, in the Game Boy screen
CX, CY, CW, CH = TX - 6, TY - 9, 28, 40  # his cell
HEART_Y, PITCH, NSIGHT = 126, 8, 17
SAYS = (lk.SAYS[0], "Whoa, CAPS LOCK!", lk.SAYS[1], lk.SAYS[2])   # his line: at rest, Caps Lock, wrong, right
GREET_SAYS = ("Ah, you are back!", "Whoa, CAPS LOCK!", "Hmm... not you.", "Come in, come in!")   # the login's (r28 sa31d)
LX, LY, LW, LH = 6, 105, 148, 18       # the line's place in the box (the strip lock-says.png, a frame a line)
OX, OY, OW, OH, ON = 60, 42, 40, 50, 21  # the gate's doors, in the Game Boy screen: shut, then a pixel a frame
OPEN_MS, OPEN_AT = 30, 300             # lk-options Dmg.gbscreen's right: 30 ms a pixel from 0.3 s
WALK_D, WALK_AT, WALK_MS = 130, 1000, 600   # and from 1.0 s the view 130 px down in 0.6 s, eased
WALK_STEP = 100                        # his steps: 6 strides of 100 ms, each eased, the view a pixel lower at each footfall
MX, MY, MW, MH = 6, 0, 42, 30          # the moon's box (dark): it drifts 5 px right and back, a pixel in 6 s
MOON_DX, MOON_MS = (0, 1, 2, 3, 4, 5, 4, 3, 2, 1), 6000
POOL_W, POOL_Y = 25, 90                # each lantern's light on the ground (dark), under its 9 px foot
PINES, PY0, PY1 = (2, 150), 30, 78     # the two pines (lk-options' x), their crowns' rows: a strip each, swaying
TIERS = ((3, 30), (6, 40), (9, 52), (12, 66))   # each tier's half-width and top row, the crown's top first
SWAY = ((0, 0, 0, 0), (1, 0, 0, 0), (1, 1, 0, 0), (1, 1, 1, 0), (1, 1, 0, 0), (1, 0, 0, 0),
        (0, 0, 0, 0), (0, 0, 0, 0), (0, 0, 0, 0), (0, 0, 0, 0))   # a gust: the top bends a pixel first, then rests
SWAY_MS = (190, 230)                   # the two out of step
# r28 s79a (S79.1), the frame refined: a lacquer sheen down the bezel, its bevels (lit top and left, shaded
# bottom and right), the screen in a recess (a shaded lip top-left, a lit one bottom-right), the device's
# dithered shadow on the ground below; and over the screen at the screen's own pixels (lock-glass.png,
# 4 × the scene's): the dot-matrix's gaps, the recess's inner shadow, a faint dithered reflection band
FRAME = {"dark": dict(sheen="edge2", lit="hi", shade="lo", drop="lo", label="faint"),
         "light": dict(sheen="art_umber", lit="faint", shade="strong", drop="edge", label="faint")}
BX, BY, BW, BH = GX - 20, GY - 16, 200, 176   # the bezel (lk-options Dmg: one round corner, bottom right)
SHEEN = {"dark": (.5, .55), "light": (.28, .4)}   # its densest dither, at the top, and how far down it reaches
DROP = 6                               # its shadow's depth on the ground, in scene pixels
GRID_A, INNER_A, BAND_A = .16, (.34, .16), .12   # the gaps' light, the inner shadow's two rows, the band's
LAYX, LAYY = GX, GY + 144 + 5          # the layout's label (EN or ع, live): under the screen's left edge
# r28 s85b (S85.3), the wallpaper: almost nothing. The ground token at the edges (where the lock's own fill
# takes over on a screen of another size), lifted towards the middle by a very soft round vignette (VIG: the
# middle's lift in OKLab L), under a static grain; in the dark a fine lacquer grain drawn along (brushed),
# in the light faint washi fibres (FIBRES strokes, each FIBRE_L in L). No pattern, objects, text or motion.
VIG = {"dark": .018, "light": .022}
GRAIN = {"dark": .0024, "light": .0022}  # the grain's spread (sd) in OKLab L: peak to peak well under .02
FIBRES, FIBRE_L = 260, .007
LAYOUT = {"EN": ["333.3..3", "3...33.3", "33..3.33", "3...3..3", "333.3..3"],
          "ع": ["..33.", ".3...", "..33.", "3....", ".3333"]}   # (ʿayn, hand-drawn: the small head, the wider bowl)
LAYW = 8
# r28 s81 (S81, his: "bring back the dot on the left"): the power lamp in the bezel's left margin, ~30% down the
# scene, centred in the margin; lock-lamp.png three 17 × 17 cells (steady, dim: a wrong try, bright: the right one)
# baked over the lacquer; the same red in both modes. Socket ring 9 px (shaded top-left, lit bottom-right), the
# lens a 5-step dome (highlight up-left), a glint, a shade bottom-right, a two-step dithered glow on the lacquer
LAMP_R = 8                             # the cell is 2 R + 1 square
LAMP_X, LAMP_Y = BX + 9, SH * 3 // 10   # its centre pixel
LENS = (np.array([0xeb, 0x53, 0x24]), (1.14, 1.0, .78, .58, .38))   # the red (theme's, dark) and the dome's 5 steps
GLINT = np.array([0xf7, 0xc4, 0xa8])
LAMP_STATES = ("steady", "dim", "bright")   # lens scale, glow densities (near, far), glow strength
LAMP_LOOK = {"steady": (1.0, (.55, .22), .42), "dim": (.5, (.12, 0), .3), "bright": (1.12, (.8, .45), .5)}


def oklab(c):
    """sRGB 0-255 (n × 3) to OKLab (Björn Ottosson's matrices, bottosson.github.io/posts/oklab)"""
    c = c / 255
    c = np.where(c <= .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4)
    lms = np.cbrt(c @ np.array([[.4122214708, .5363325363, .0514459929], [.2119034982, .6806995451, .1073969566],
                                [.0883024619, .2817188376, .6299787005]]).T)
    return lms @ np.array([[.2104542553, .7936177850, -.0040720468], [1.9779984951, -2.4285922050, .4505937099],
                           [.0259040371, .7827717662, -.8086757660]]).T


def unlab(lab):
    """OKLab back to sRGB 0-255"""
    lms = (lab @ np.array([[1, .3963377774, .2158037573], [1, -.1055613458, -.0638541728],
                           [1, -.0894841775, -1.2914855480]]).T) ** 3
    c = lms @ np.array([[4.0767416621, -3.3077115913, .2309699292], [-1.2684380046, 2.6097574011, -.3413193965],
                        [-.0041960863, -.7034186147, 1.7076147010]]).T
    c = np.clip(c, 0, 1)
    return 255 * np.where(c <= .0031308, c * 12.92, 1.055 * c ** (1 / 2.4) - .055)


def rgba(pal, a, alpha):
    o = np.zeros(a.shape + (4,), np.uint8)
    o[..., :3] = pal[a]
    o[..., 3] = np.where(alpha, 255, 0)
    return o


class Lock(lk.Dmg):
    GB = (GX, GY)

    def __init__(self, mood):
        super().__init__(mood)
        t = {k: np.array(lk.rgb(_P[mood][v])) for k, v in FRAME[mood].items()}
        self.ink = t
        fr = self.frame0
        self.paper(fr)
        bez = lk.rrect(BW, BH, 3)
        bez[-14:, -14:] &= lk.ellipse(28, 28)[14:, 14:]
        yy, xx = np.mgrid[0:BH, 0:BW]
        b = lk.bayer(BH, BW)
        drop = np.zeros((BH + DROP, BW), bool)    # the shadow: straight down (the light above), a solid first
        db = lk.bayer(BH + DROP, BW)              # row where it meets the ground, then thinning out
        for k in range(1, DROP + 1):
            drop[k:k + BH] |= bez & ((k == 1) | ((1 - (k - 1) / DROP) * .7 > db[k:k + BH]))
        drop[:BH] &= ~bez
        fr[BY:BY + BH + DROP, BX:BX + BW][drop] = t["drop"]
        sheen = bez & ((1 - yy / (BH * SHEEN[mood][1])) * SHEEN[mood][0] > b)   # the lacquer: densest at the top
        sub = fr[BY:BY + BH, BX:BX + BW]
        sub[sheen] = t["sheen"]
        sub[bez & ~(lk.shift(bez, 0, 1) & lk.shift(bez, 1, 0))] = t["lit"]     # the bevels: an edge pixel with
        sub[bez & ~(lk.shift(bez, 0, -1) & lk.shift(bez, -1, 0))] = t["shade"]  # air above or left lit, below or right shaded
        fr[GY - 1, GX - 1:GX + 160] = t["shade"]             # the recess: its lip shaded top-left,
        fr[GY - 1:GY + 144, GX - 1] = t["shade"]
        fr[GY + 144, GX - 1:GX + 161] = t["lit"]             # lit bottom-right
        fr[GY - 1:GY + 145, GX + 160] = t["lit"]
        fr[GY - 1, GX + 160] = fr[GY + 144, GX - 1] = self.p["bezel"]   # (the two corners where they turn)

    def paper(self, fr):
        """the wallpaper (S85.3) wherever the canvas is the case: vignette, grain and (light) fibres"""
        bg = np.all(fr == self.p["case"], -1)
        lab = oklab(fr[bg].astype(float))
        yy, xx = np.mgrid[0:SH, 0:SW]
        r = np.hypot((xx + .5 - SW / 2) / (SW / 2), (yy + .5 - SH / 2) / (SH / 2)) / 2 ** .5
        lift = VIG[self.mood] * (1 - np.clip(r / .92, 0, 1)) ** 2 * (3 - 2 * (1 - np.clip(r / .92, 0, 1)))
        rng = np.random.default_rng(85)
        g = rng.normal(0, 1, (SH, SW + 4))
        if self.mood == "dark":                  # brushed: each grain drawn out along the row
            g = (g[:, :-4] + g[:, 1:-3] + g[:, 2:-2] + g[:, 3:-1] + g[:, 4:]) / 5 ** .5
        else:
            g = g[:, 2:-2]
        dl = lift + GRAIN[self.mood] * np.clip(g, -2.5, 2.5)
        if self.mood == "light":                 # the fibres: short, mostly along the sheet, some lighter
            for _ in range(FIBRES):
                x, y = rng.uniform(0, SW), rng.uniform(0, SH)
                a, n = rng.normal(0, .5), int(rng.integers(4, 14))
                sgn = 1 if rng.random() < .6 else -1
                for k in range(n):
                    px, py = int(x + k * np.cos(a)), int(y + k * np.sin(a) + 1.5 * np.sin(k / n * np.pi * rng.uniform(-1, 1)))
                    if 0 <= px < SW and 0 <= py < SH:
                        dl[py, px] += sgn * FIBRE_L
        lab[:, 0] += dl[bg]
        fr[bg] = np.clip(np.rint(unlab(lab)), 0, 255).astype(np.uint8)

    def glass(self):
        """the glass over the screen at 4 × the scene: the dot matrix's gaps in the lightest shade, the recess's
        inner shadow (two rows of pixels, top and left), a dithered band of light from the upper left"""
        h, w, n = 144, 160, 4
        lite, dark = self.pal[0], self.pal[3]
        a = np.zeros((h * n, w * n, 4), np.float64)
        yy, xx = np.mgrid[0:h, 0:w]
        u = xx * .42 + yy                       # the band: across the glass at a slant, soft at both edges
        band = np.clip(1 - np.abs(u - 46) / 14, 0, 1) * (1 - yy / h)
        lit = band * 1.4 > lk.bayer(h, w)
        sh = np.zeros((h, w))
        for i, al in enumerate(INNER_A):
            sh[i, :] = np.maximum(sh[i, :], al)
            sh[:, i] = np.maximum(sh[:, i], al)
        cell = np.where(sh > 0, 1, 0)
        def big(m):
            return m.repeat(n, 0).repeat(n, 1)
        col = np.where(big(cell)[..., None] == 1, dark, lite).astype(np.float64)
        al = np.where(big(cell) == 1, big(sh), np.where(big(lit), BAND_A, 0.0))
        gy, gx = np.mgrid[0:h * n, 0:w * n]
        gap = (gx % n == n - 1) | (gy % n == n - 1)
        col[gap & (al == 0)] = lite
        al = np.where(gap, np.maximum(al, GRID_A), al)
        a[..., :3] = col
        a[..., 3] = al
        return (a * [1, 1, 1, 255]).round().astype(np.uint8)

    def layout(self):
        """the label's cells: EN, ع, the bezel's ground round them (a strip, each LAYW × 5)"""
        out = []
        for g in LAYOUT.values():
            c = self.frame0[LAYY:LAYY + 5, LAYX:LAYX + LAYW].copy()
            for y, row in enumerate(g):
                for x, v in enumerate(row):
                    if v == "3":
                        c[y, x] = self.ink["label"]
            out.append(c)
        return np.concatenate(out, 1)

    def lamp(self):
        """the power lamp's three cells (LAMP_STATES), each the lacquer behind it and the lamp over it"""
        n = 2 * LAMP_R + 1
        yy, xx = np.mgrid[-LAMP_R:LAMP_R + 1, -LAMP_R:LAMP_R + 1]
        r = np.hypot(xx, yy)
        b = lk.bayer(n, n)
        red, steps = LENS
        out = []
        for name in LAMP_STATES:
            k, (d1, d2), mix = LAMP_LOOK[name]
            c = self.frame0[LAMP_Y - LAMP_R:LAMP_Y + LAMP_R + 1, LAMP_X - LAMP_R:LAMP_X + LAMP_R + 1].copy()
            base = c.astype(np.float64)
            glow = ((r > 4.5) & (r <= 6.5) & (d1 > b)) | ((r > 6.5) & (r <= LAMP_R + .5) & (d2 > b))
            c[glow] = (base[glow] * (1 - mix) + red * mix).round().astype(np.uint8)
            lit, shade = self.ink["lit"], self.ink["shade"]
            for y in range(n):
                for x in range(n):
                    dx, dy = x - LAMP_R, y - LAMP_R
                    if 3.5 < r[y, x] <= 4.5:                 # the socket: dark up-left, lit down-right
                        if dx + dy < 0:
                            c[y, x] = shade
                        elif dx + dy > 0:
                            c[y, x] = lit
                    elif r[y, x] <= 3.5:                     # the lens, the dome's light from up-left
                        d = np.hypot(dx + 1.2, dy + 1.2)
                        st = min(int(d / 1.5), 4)
                        c[y, x] = np.clip(red * steps[st] * k, 0, 255).round()
                        if dx + dy >= 3:                     # the shade inside the dome, down-right
                            c[y, x] = np.clip(red * steps[4] * k, 0, 255).round()
            for dx, dy in ((-2, -1), (-1, -2)):              # the glint, a crescent up-left
                c[LAMP_R + dy, LAMP_R + dx] = np.clip(GLINT * (.45 + .55 * k), 0, 255).round() if k < 1 else GLINT
            out.append(c)
        return np.concatenate(out, 1)

    def backdrop(self):
        """lk-options' scene, and in the dark the sky without the moon kept (self.sky): the moon a strip"""
        a = super().backdrop()
        if self.mood == "dark":
            yy, xx = np.mgrid[0:MH, 0:160]
            sky = np.where((yy - 8) / 46 > lk.bayer(MH, 160), 2, 3).astype(np.uint8)
            a[MY:MY + MH, MX:MX + MW] = sky[:, MX:MX + MW]
            self.sky = a.copy()
            a[:] = self.moon(0)
        self.bare = self.ground()
        for x in PINES:
            self.pine(a, x, SWAY[0])
            if self.mood == "dark":
                self.pine(self.sky, x, SWAY[0])
        return a

    def ground(self):
        """lk-options' sky, hill, field and tufts with no pine: what a swaying crown uncovers"""
        dark = self.mood == "dark"
        yy, xx = np.mgrid[0:144, 0:160]
        b = lk.bayer(144, 160)
        a = np.where((yy - 8) / 46 > b, 2, 3).astype(np.uint8) if dark else np.zeros((144, 160), np.uint8)
        hill = 50 + (np.sin(xx[0] / 9) * 4 + np.sin(xx[0] / 4.3 + 1) * 2).astype(int)
        a[yy >= hill[None, :]] = 3 if dark else 1
        a[yy >= 62] = 2 if dark else 0
        a[(b < .18) & (yy >= 62) & ((xx * 7 + yy * 3) % 11 < 2)] = 3 if dark else 1
        return a

    def pine(self, a, x, sway):
        """a pine's crown (lk-options' four tiers) with each tier sway[j] px downwind, on bare ground; in
        the dark its edge lit a shade where the night hill (the crown's own shade) is behind it"""
        a[PY0:PY1, max(x - 9, 0):x + 18] = self.bare[PY0:PY1, max(x - 9, 0):x + 18]
        crown = np.zeros((144, 160 + 18), bool)       # (room for the right pine's clipped side)
        for (w, y), dx in zip(TIERS, sway, strict=True):
            for r in range(12):
                hw = w * r // 12
                crown[y + r, max(x + 4 - hw + dx, 0):x + 5 + hw + dx] = True
        crown = crown[:, :160]
        a[crown] = 3
        if self.mood == "dark":                        # the edge against the night hill lit a shade
            bare3 = np.zeros((146, 162), bool)
            bare3[1:-1, 1:-1] = ~crown & (self.bare == 3)
            near = bare3[:-2, 1:-1] | bare3[2:, 1:-1] | bare3[1:-1, :-2] | bare3[1:-1, 2:]
            a[crown & near] = 2
        for (_, y), dx in zip(TIERS, sway, strict=True):
            lk.put(a, np.ones((1, 3), bool), x + 3 + dx, y + 3, 2)

    def moon(self, f):
        """the scene with the moon at frame f: its glow a dither of the sky's light shade round it, wider
        on the odd frames (it breathes), and the full moon with its two seas, MOON_DX[f] px right"""
        a = self.sky.copy()
        dx = MOON_DX[f]
        cx, cy, r = 25.5 + dx, 13.5, 11 + f % 2
        yy, xx = np.mgrid[0:MH, 0:160]
        d = np.hypot(xx + .5 - cx, yy + .5 - cy)
        lit = (d > 5.5) & ((d < 7) | ((1 - (d - 7) / (r - 7)) * .75 > lk.bayer(MH, 160)))
        sub = a[MY:MY + MH]
        sub[lit & (sub == 3)] = 2
        lk.put(a, lk.ellipse(11, 11), 20 + dx, 8, 0)
        lk.put(a, lk.ellipse(3, 3), 23 + dx, 11, 1)
        lk.put(a, lk.ellipse(2, 2), 27 + dx, 15, 1)
        return a

    def screen(self):
        """the Game Boy screen at rest: backdrop, the gate shut, the box and his line; no tanuki"""
        a = self.scene.copy()
        self.gate(a, 0)
        a[101:141, 3:157] = 3                  # the box: 3 px of air left, right and below; inside, 5 over the
        a[102:140, 4:156] = 0                  # words, left of them, between them and the hearts and under
        a[103:139, 5:155] = 3                  # the hearts (r28 s82a)
        a[104:138, 6:154] = 0
        lk.text(a, self.lines[0], 11, 107, 3)
        return a

    def opens(self):
        """the doors, frame i open by i pixels (the whole frame: drawn over the scene's shut doors)"""
        out = []
        for i in range(ON):
            a = self.scene.copy()
            self.gate(a, i)
            out.append(a[OY:OY + OH, OX:OX + OW])
        return out

    def walk(self):
        """the Game Boy screen once he has bowed and the doors are open (no box: the view walks), and above it
        what lies beyond, WALK_D rows: drawn WALK_D - k rows up as the view has walked k (Dmg.gbscreen's scroll)"""
        a = self.scene.copy()
        self.gate(a, ON - 1)
        for name, x, y, fr, _ in self.strips():
            m = fr[0 if name in ("moon", "pine0", "pine1") else 1]
            sub = a[y:y + m.shape[0], x:x + m.shape[1]]
            sub[m < 9] = m[m < 9]
        c = self.tanuki(**self.CELLS[12])     # (the right one's last pose)
        sub = a[CY:CY + CH, CX:CX + CW]
        sub[c < 9] = c[c < 9]
        top = np.where(np.arange(WALK_D)[:, None] % 6 == (-WALK_D) % 6, 1, 0).repeat(160, 1).astype(np.uint8)
        top[:, 50:53] = 1
        top[:, 107:110] = 1
        return np.concatenate([top, a])

    def says(self):
        """his lines, each the box's ground with its words: the module draws the one the state says"""
        out = []
        for t in self.lines:
            a = np.zeros((144, 160), np.uint8)
            lk.text(a, t, 11, 107, 3)
            out.append(a[LY:LY + LH, LX:LX + LW])
        return out

    def tanuki(self, perk=0, shake=0, bow=0, shut=False, tail=0, blink=False, staff=0, look=0, hat=0, yawn=0):
        """one cell: the tanuki over a see-through ground (a value 9 = nothing)"""
        a = np.full((CH, CW), 9, np.uint8)
        tx, ty = TX - CX, TY - CY
        pal = {"0": 0, "1": 1, "2": 2, "3": 3}
        lk.blit(a, lk.TTAIL[tail], tx - 5, ty + 15 + perk, pal)
        lk.blit(a, lk.sprite(lk.TANUKI[12:]), tx, ty + 12 + perk, pal)
        for y in range(ty - 6, ty + 26):
            a[y + perk + staff, tx + 19] = 3
        a[ty - 7 + perk + staff, tx + 18:tx + 21] = 3
        hy = ty + perk + bow
        lk.blit(a, lk.sprite(lk.TANUKI[:12]), tx + shake, hy, pal)
        if look:                               # his eyes to one side (the light in each eye a pixel over)
            for ex in (5, 14):
                a[hy + 8, tx + ex + shake] = 3
                a[hy + 8, tx + ex + look + shake] = 0
        if hat:                                # the ears push the hat up a row: two ear tips (fur) under the brim
            a[hy - 1:hy + 4, tx + shake:tx + shake + 20] = np.where(
                a[hy:hy + 5, tx + shake:tx + shake + 20] == 9, a[hy - 1:hy + 4, tx + shake:tx + shake + 20],
                a[hy:hy + 5, tx + shake:tx + shake + 20])
            a[hy + 4, tx + shake + 1:tx + shake + 19] = 9
            a[hy + 4, tx + shake + 3:tx + shake + 17] = 3
            for ex in (5, 13):
                a[hy + 4, tx + shake + ex:tx + shake + ex + 2] = 2
        if yawn:                               # eyes squeezed, the mouth a round dark O, a tongue at 2
            for ex in (4, 13):
                a[hy + 7, tx + ex + shake:tx + ex + 3 + shake] = 2
                a[hy + 8, tx + ex + shake:tx + ex + 3 + shake] = 3
            w = 2 if yawn == 1 else 4
            x0 = tx + 10 - w // 2 + shake
            a[hy + 10:hy + 10 + yawn, x0:x0 + w] = 3
            if yawn == 2:
                a[hy + 11, x0 + 1:x0 + 3] = 2
        if bow >= 3:
            a[hy + 8, tx + 5 + shake] = 3
            a[hy + 8, tx + 14 + shake] = 3
        if shut:
            a[hy + 7:hy + 9, tx + 4 + shake:tx + 7 + shake] = 3
            a[hy + 7:hy + 9, tx + 13 + shake:tx + 16 + shake] = 3
            a[hy + 8, tx + 5 + shake] = 2
            a[hy + 8, tx + 14 + shake] = 2
        elif blink:
            a[hy + 7:hy + 9, tx + 4 + shake:tx + 7 + shake] = 2
            a[hy + 8, tx + 4 + shake:tx + 7 + shake] = 3
            a[hy + 7:hy + 9, tx + 13 + shake:tx + 16 + shake] = 2
            a[hy + 8, tx + 13 + shake:tx + 16 + shake] = 3
        return a

    CELLS = [dict(), dict(tail=1), dict(blink=True), dict(tail=1, blink=True),              # 0-3 idle
             dict(perk=-1), dict(perk=-1, tail=1), dict(staff=1),                         # 4-6 start, key
             dict(shake=1), dict(shake=-1), dict(perk=-1, staff=1),                       # 7-9 keys
             dict(bow=1), dict(bow=2), dict(bow=3), dict(bow=3, tail=1),                  # 10-13 bow
             dict(shut=True), dict(shut=True, shake=1), dict(shut=True, shake=-1),        # 14-16 wrong
             dict(look=-1), dict(look=1), dict(hat=1), dict(hat=1, tail=1),               # 17-20 idle: looks, ears
             dict(yawn=1), dict(yawn=2, perk=-1), dict(yawn=2, perk=-1, tail=1),          # 21-23 idle: a yawn
             dict(bow=1, tail=1), dict(look=1, staff=1)]                                  # 24-25 keys: a nod, a glance
    STATES = ["idle loop 0:1100 1:1100 0:1100 1:900 2:110 0:700 1:1100 17:900 0:250 18:900 0:600 1:1100 "
              "19:80 0:90 20:80 1:1200 0:1100 2:110 0:900 21:220 22:700 23:500 22:300 21:180 2:110 0:900 1:1100",
              "start once 4:80 5:80 0:60",
              "ready loop 0:500 1:500",
              "key0 once 4:40 0:60",
              "key1 once 7:50 0:50",
              "key2 once 6:50 0:50",
              "key3 once 24:50 0:60",
              "key4 once 25:60 0:50",
              "delete once 8:80 9:60 0:60",
              "right once 10:60 11:60 12:420 13:300 12:200",
              "wrong once 14:80 15:80 16:80 15:80 16:80 14:500 2:120"]

    def strips(self):
        """name, its box in the Game Boy screen, frames, ms: what moves on its own"""
        dark = self.mood == "dark"
        out = []
        crowns = np.zeros((144, 160), bool)
        for i, x in enumerate(PINES):          # the pines in the wind: the crown's box, opaque where it moves
            x0, x1 = max(x - 9, 0), min(x + 18, 160)
            fr = []
            for sw in SWAY:
                a = self.scene.copy()
                self.pine(a, x, sw)
                fr.append(a[PY0:PY1, x0:x1])
            moves = np.any([m != fr[0] for m in fr], 0)
            crowns[PY0:PY1, x0:x1] |= moves | (fr[0] == 3)
            out.append((f"pine{i}", x0, PY0, [np.where(moves, m, 9).astype(np.uint8) for m in fr], SWAY_MS[i]))
        if dark:                               # the moon, then the stars twinkling (where the sky is dark,
            fr = [self.moon(f)[MY:MY + MH, MX:MX + MW] for f in range(len(MOON_DX))]   # not round the moon)
            sky = self.sky[MY:MY + MH, MX:MX + MW]
            near = np.zeros((40, 160), bool)
            near[MY:MY + MH, MX:MX + MW] = np.any([m != sky for m in fr], 0)
            out.append(("moon", MX, MY, [np.where(near[MY:MY + MH, MX:MX + MW], m, 9).astype(np.uint8) for m in fr],
                        MOON_MS))
            base = np.where(near | crowns[0:40], 0, self.scene[0:40])   # (no star on a crown)
            fr = []
            for f in range(8):
                m = np.full(base.shape, 9, np.uint8)
                for i, (x, y) in enumerate(self.stars):
                    if base[y, x] >= 2 and np.sin(f * .785 * 2 + i * 1.7) > -.3:
                        m[y, x] = 0 if i % 3 else 1
                fr.append(m)
            out.append(("stars", 0, 0, fr, 260))
        for i, x0 in enumerate((14, 137)):    # the lanterns' flames: the window's 3 × 2 lights
            fr = []
            for rows in ((0, 0, 0, 0, 0, 0), (0, 1, 0, 0, 0, 1), (1, 0, 0, 0, 1, 0), (0, 0, 1, 1, 0, 0)):
                m = np.array(rows, np.uint8).reshape(2, 3)
                lit = (0 if dark else 1)
                fr.append(np.where(m == 1, 2 if dark else 0, lit).astype(np.uint8))
            out.append((f"flame{i}", x0 + 3, 79 + 4, fr, 140 + 30 * i))
            if dark:                           # and its light on the ground, a dithered pool as wide as the
                yy, xx = np.mgrid[POOL_Y:POOL_Y + 6, x0 + 4 - POOL_W // 2:x0 + 5 + POOL_W // 2]  # flame is bright
                d = np.hypot((xx - x0 - 4) / (POOL_W / 2), (yy - POOL_Y - 1.5) / 3.2)
                g = self.scene[POOL_Y:POOL_Y + 6, xx[0, 0]:xx[0, -1] + 1]
                fr = []
                for k in (1.0, .82, .86, .74):  # each flame frame's strength (its lights lit)
                    m = np.where(((1 - d / k) * 1.3 > lk.bayer(POOL_Y + 6, 160)[POOL_Y:, xx[0, 0]:xx[0, -1] + 1]) & (d < k) & (g == 2), 1, 9)
                    fr.append(m.astype(np.uint8))
                out.append((f"pool{i}", int(xx[0, 0]), POOL_Y, fr, 140 + 30 * i))
        return out

    def write(self, d, look=False, pre="lock", says=SAYS):
        """the parts into D, each PRE-NAME (lock: the lock; greet: the login's twin, its own SAYS)"""
        d.mkdir(parents=True, exist_ok=True)
        self.lines = says
        pal = self.pal
        sc = self.frame0.copy()
        sc[GY:GY + 144, GX:GX + 160] = pal[self.screen()]
        Image.fromarray(sc).save(d / f"{pre}-scene.png")
        cells = [self.tanuki(**c) for c in self.CELLS]
        strip = np.concatenate([rgba(pal, np.minimum(c, 3), c < 9) for c in cells], 1)
        Image.fromarray(strip, "RGBA").save(d / f"{pre}-samurai.png")
        (d / f"{pre}-samurai.txt").write_text(f"cell {CW} {CH} {len(cells)}\n" + "\n".join(self.STATES) + "\n")
        h = lk.HEARTG
        hm = np.full((8, 8), 9, np.uint8)
        lk.blit(hm, h, 0, 0, {"0": 0, "2": 2, "3": 3})
        Image.fromarray(rgba(pal, np.minimum(hm, 3), hm < 9), "RGBA").save(d / f"{pre}-marks.png")
        lines = [f"# {pre}-scene.txt: LK-2 dmg (tools/build-lk2.py), in the scene's pixels: 480 × 270, 4× on 1080p",
                 f"size {SW} {SH}", f"ground {''.join(f'{v:02x}' for v in self.p['case'])}",
                 f"plate {GX + 80} {GY + 60} 0   # (no gate strip: a plate of no size)",
                 f"marks 8 8 1   # {pre}-marks.png: a heart", f"row {GX + 11 + 4} {GY + HEART_Y + 4} {PITCH} {NSIGHT}",
                 "mark {0} {0} {0}".format(''.join(f'{v:02x}' for v in pal[3])),
                 "caps {0}".format(''.join(f'{v:02x}' for v in pal[1])),
                 "caret {0}".format(''.join(f'{v:02x}' for v in pal[3])),
                 f"words {GY + 144 + 20} {GY + 144 + 34}", f"samurai {GX + CX} {GY + CY}",
                 f"says {GX + LX} {GY + LY} {LW} {LH} {len(says)}   # {pre}-says.png: who, caps, wrong, right"]
        Image.fromarray(np.concatenate([pal[m] for m in self.says()], 1)).save(d / f"{pre}-says.png")
        Image.fromarray(np.concatenate([pal[m] for m in self.opens()], 1)).save(d / f"{pre}-opens.png")
        Image.fromarray(pal[self.walk()]).save(d / f"{pre}-walk.png")
        lines += [f"opens {GX + OX} {GY + OY} {OW} {OH} {ON} {OPEN_MS} {OPEN_AT}   # {pre}-opens.png: the right one's doors",
                  f"walk {GX} {GY} 160 144 {WALK_D} {WALK_AT} {WALK_MS} {WALK_STEP}   # {pre}-walk.png: and the view through them",
                  f"glass {GX} {GY} 160 144   # {pre}-glass.png: over the screen, 4 × (the dot matrix, the recess, the band)",
                  f"lamp {LAMP_X - LAMP_R} {LAMP_Y - LAMP_R} {2 * LAMP_R + 1} {2 * LAMP_R + 1}   # {pre}-lamp.png: steady, dim (wrong), bright (right)",
                  f"layout {LAYX} {LAYY} {LAYW} 5   # {pre}-layout.png: EN, ع (the keyboard's direction, live)"]
        Image.fromarray(self.glass(), "RGBA").save(d / f"{pre}-glass.png")
        Image.fromarray(self.layout()).save(d / f"{pre}-layout.png")
        Image.fromarray(self.lamp()).save(d / f"{pre}-lamp.png")
        looks = []
        for name, x, y, fr, ms in self.strips():
            hgt, wid = fr[0].shape
            s = np.concatenate([rgba(pal, np.minimum(m, 3), m < 9) for m in fr], 1)
            Image.fromarray(s, "RGBA").save(d / f"{pre}-{name}.png")
            lines.append(f"anim {name} {GX + x} {GY + y} {wid} {hgt} {len(fr)} {ms}")
            looks.append((x, y, fr[1]))
        (d / f"{pre}-scene.txt").write_text("\n".join(lines) + "\n")
        if look:
            a = self.screen()
            for x, y, m in looks:
                h_, w_ = m.shape
                sub = a[y:y + h_, x:x + w_]
                sub[m < 9] = m[m < 9]
            c = cells[0]
            sub = a[CY:CY + CH, CX:CX + CW]
            sub[c < 9] = c[c < 9]
            for i in range(8):
                lk.blit(a, h, 11 + i * PITCH, HEART_Y, {"0": 0, "2": 2, "3": 3})
            sc[GY:GY + 144, GX:GX + 160] = pal[a]
            big = lk.up(sc, 4)
            sheet = np.concatenate([lk.up(rgba(pal, np.minimum(c, 3), c < 9)[..., :3], 4) for c in cells], 1)
            Image.fromarray(big).save(d.parent / f"{self.mood}-look.png")
            Image.fromarray(sheet).save(d.parent / f"{self.mood}-cells.png")


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    top = pathlib.Path(__file__).resolve().parent.parent
    out = pathlib.Path(args[0]) if args else top / "configs/home/.local/share/fedokawaii"
    greet = pathlib.Path(args[1]) if len(args) > 1 else out if args else top / "configs/setup/greeter"
    for mood in ("dark", "light"):
        Lock(mood).write(out / mood, "--look" in sys.argv)
        Lock(mood).write(greet / mood, pre="greet", says=GREET_SAYS)   # (the login's twin: its own lines)


if __name__ == "__main__":
    main()

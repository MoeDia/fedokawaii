#!/usr/bin/env python3
"""tools/palette-shots.py DIR [AREA/STATE…] — the palette check of a set of sheets (S203.2c, S207.2a): tools/sheets.sh's DIR
(THEME/AREA/STATE.png and _base.png), every pixel of what a state drew, and its bar, at 1:1. A colour is in the palette when it is a
token of that theme (its theme folder, the terminal's section of its mood, neovim's inks of its mood: `tokens`), one of
the few drawn inks named in INKS with their reason, on the states that draw them, or a step between a ground of the shot
(a token on 0.1 % of it or more, the desk, the small ones named in GROUNDS) and a token the shot holds (a letter's edge as a terminal's font draws it), or
a shade over a ground or the metal (a shadow's ink, half at most). Anything else is named with its count: the other
theme's ground, a retired design's ink, a plain grey (tests/content/test_palette_shots.sh plants all three). Excepted:
the surfaces that show pictures (PICTURES) and the 22 px squares at the changed part's corners (drawn metal).
One line a shot; exit 1 with any colour outside."""
import pathlib
import re
import sys

from PIL import Image, ImageChops

ROOT = pathlib.Path(__file__).resolve().parent.parent
PICTURES = {"wallpaper", "wallpaper-down", "browser", "browser-page", "browser-link", "files-choose", "files-choose-down", "books", "books-down",
            "launcher-query-down", "yazi", "clipboard", "clipboard-query"}   # (pictures, a page, firefox's logo)
CORNER = 22
NEAR = 3          # (a channel's rounding on a step between two colours)
# the drawn inks no theme file names: (the states that draw them, each ink, why)
INKS = {
    "dark": [(r"fetch", "485a58", "the penguin's body on the dark ground (bin/fetch ART_logo)")],
    "light": [(r"fetch", "fffbe8 c8401c", "the penguin's belly, its beak and feet (bin/fetch LOGO_LIGHT)")],
    "both": [(r"^lock-(roll|unroll)", "3f0b00 96493f 7f2622 742924 4a1713 200e0c e2b540", "the roll's rod (design-system, the lock comes)")],
}

# the grounds under 0.1 % of a shot that letters stand on: (the states, the token's name in panel.conf, why)
GROUNDS = [(r"^nvim", "edge2", "the status line's mode tile at rest, four cells of 1920 x 1080 (nvim/lua/plugins/colorscheme.lua)")]


APPS = {r"^chess": "share/fedokawaii/chess/inks.txt", r"^typing": "lib/fedokawaii/kawatype/inks.txt"}


def rgb(h):
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def section(text, head, tail):
    """the part of a file from one line to the next that begins a section"""
    m = re.search(rf"^{head}$(.*?)(?=^{tail}|\Z)", text, re.M | re.S)
    return m[1] if m else ""


def tokens(theme):
    """every colour the theme's own files name, the terminal's and neovim's of its mood, and a rod's lit and dark rows"""
    conf = ROOT / "configs/home/.config"
    files = [p for p in sorted((conf / f"fedokawaii/themes/{theme}").iterdir()) if p.suffix not in (".png", ".jpg")]
    text = "\n".join(p.read_text() for p in files)
    text += section((conf / "foot/foot.ini").read_text(), rf"\[colors-{theme}\]", r"\[")
    text += section((conf / "nvim/colors/kawa.lua").read_text(), rf"  {theme} = \{{", r"  \}")
    out = {rgb(m) for m in re.findall(r"(?<![0-9a-fA-F])([0-9a-fA-F]{6})(?:[0-9a-fA-F]{2})?(?![0-9a-fA-F])", text)}
    lacquer = rgb(re.search(r"^lacquer ([0-9a-f]{6})", (conf / f"fedokawaii/themes/{theme}/dwl.colors").read_text(), re.M)[1])
    return out | {tuple(min(255, int(v * by + 0.5)) for v in lacquer) for by in (1.5, 0.6)}


def drawn(theme, name):
    text = (ROOT / f"configs/home/.config/fedokawaii/themes/{theme}/dwl.colors").read_text()
    return [rgb(m) for m in re.findall(rf"^{name}\w* ([0-9a-f]{{6}})", text, re.M)]


def shadows(theme):
    """what a shade is drawn in: black (a panel's), dwl's own two"""
    return [(0, 0, 0), *drawn(theme, "shadow")]


def mix(a, b, f):
    return tuple(int(x + f * (y - x)) for x, y in zip(a, b, strict=True))


def inks(theme, state):
    """the drawn inks a state may hold: INKS; chess's and typing's own (their inks.txt, "token dark light")"""
    out = {rgb(h) for where, hexes, _ in INKS[theme] + INKS["both"] if re.search(where, state) for h in hexes.split()}
    for where, path in APPS.items():
        if re.search(where, state):
            rows = [r.split() for r in (ROOT / "configs/home/.local" / path).read_text().split("\n") if r and r[0] != "#"]
            out |= {rgb(r[1 if theme == "dark" else 2]) for r in rows if len(r) >= 3}
    return out


def small(theme, state):
    """the small grounds a state names: GROUNDS"""
    conf = (ROOT / f"configs/home/.config/fedokawaii/themes/{theme}/panel.conf").read_text()
    return [rgb(re.search(rf"^{k}=([0-9a-f]{{6}})", conf, re.M)[1]) for where, k, _ in GROUNDS if re.search(where, state)]


def sixel(c):
    """a colour as a sixel carries it: each channel a whole per cent"""
    return tuple(int(round(v * 100 / 255) * 255 / 100 + 0.5) for v in c)


def furin(theme, papers):
    """the sound's fūrin (kawa-panel furin_px): its glass, asagi over the row's paper or band, and the light on it"""
    conf = (ROOT / f"configs/home/.config/fedokawaii/themes/{theme}/panel.conf").read_text()
    asagi, strong = (rgb(re.search(rf"^{k}=([0-9a-f]{{6}})", conf, re.M)[1]) for k in ("asagi", "strong"))
    out = set()
    for paper in papers:
        for glass, lights in ((0.35, (0.9, 0.6)), (0.15, (0.5, 0.3))):
            g = mix(paper, asagi, glass)
            out |= {g, *(mix(g, strong, f) for f in lights)}
    return out


def near(c, toks):
    return any(max(abs(a - b) for a, b in zip(c, t, strict=True)) <= 1 for t in toks)


def step(c, grounds, toks, most=1):
    """c lies between a ground and a token (a letter's antialiased edge, a shade over the paper), `most` of the way at most"""
    for g in grounds:
        for t in toks:
            d = [b - a for a, b in zip(g, t, strict=True)]
            k = max(range(3), key=lambda i: abs(d[i]))
            if not d[k]:
                continue
            f = (c[k] - g[k]) / d[k]
            if 0 < f < most and all(abs(g[i] + f * d[i] - c[i]) <= NEAR for i in range(3)):
                return True
    return False


def ramp(theme):
    """btop's graphs: the pairs of its theme a graph runs between (start to mid, mid to end)"""
    text = (ROOT / f"configs/home/.config/fedokawaii/themes/{theme}/btop.theme").read_text()
    at = dict(re.findall(r'^theme\[(\w+)\]="#([0-9a-f]{6})"', text, re.M))
    return {(rgb(at[f"{k}_{a}"]), rgb(at[f"{k}_{b}"])) for k in {n.rpartition("_")[0] for n in at if n.endswith("_mid")}
            for a, b in (("start", "mid"), ("mid", "end"))}


def on_ramp(c, grounds, pairs):
    """c is a letter's edge (a step from a ground) in some colour of a ramp: in the triangle ground, start, end"""
    for g in grounds:
        for a, b in pairs:
            for k in range(101):
                r = mix(a, b, k / 100)     # (btop: a colour a per cent)
                if near(c, [r]) or step(c, [g], [r]):
                    return True
    return False


def outside(shot, theme, state, base):
    """the colours of a shot (its corners' metal out) that are no token, ink or step: [(pixels, colour)]"""
    toks = tokens(theme) | inks(theme, state)
    if re.search(r"^(chess|typing|lessons)", state):     # (drawn in sixels)
        toks |= {sixel(t) for t in toks}
    cols = sorted(shot.getcolors(1 << 24), reverse=True)
    few = shot.width * shot.height / 1000
    grounds = [c for k, c in cols if k >= few and near(c, toks)] + [base] + small(theme, state)
    held = [t for t in toks if any(near(c, [t]) for _, c in cols)]
    off = [(k, c) for k, c in cols
           if not near(c, toks | {(0, 0, 0)}) and not step(c, grounds, held) and not step(c, grounds + drawn(theme, "kanagu"), shadows(theme), 0.5)]
    if off and state == "btop":
        pairs = ramp(theme)
        off = [(k, c) for k, c in off if not on_ramp(c, grounds[:2], pairs)]
    if off and re.search(r"^(sound|quick|level|osd)", state):
        glass = furin(theme, [c for k, c in cols if k >= few])
        off = [(k, c) for k, c in off if not near(c, glass)]
    return off


def main():
    d = pathlib.Path(sys.argv[1])
    only = set(sys.argv[2:])
    bad = n = 0
    seen = set()            # (a set's bar, once)
    for theme in ("dark", "light"):
        for f in sorted((d / theme).glob("*/*.png")):
            area, state = f.parent.name, f.stem
            if state == "_base" or state in PICTURES or (only and f"{area}/{state}" not in only):
                continue
            im = Image.open(f).convert("RGB")
            base = Image.open(f.parent / "_base.png").convert("RGB")
            box = ImageChops.difference(im, base).crop((0, 34, *im.size)).getbbox()
            bars = outside(base.crop((0, 0, base.width, 34)), theme, "bar", base.getpixel((2, 1078))) if f.parent not in seen else []
            seen.add(f.parent)
            if bars:
                bad += 1
                print(f"OFF {theme} {area}: the bar: " + " ".join("%02x%02x%02x×%d" % (*c, k) for k, c in bars[:8]))
            if not box:
                continue
            shot = im.crop((box[0], box[1] + 34, box[2], box[3] + 34))
            ground = max(shot.getcolors(1 << 24))[1]
            for x in (0, shot.width - CORNER):
                for y in (0, shot.height - CORNER):
                    shot.paste(ground, (x, y, x + CORNER, y + CORNER))
            off = outside(shot, theme, state, base.getpixel((2, 1078)))
            n += 1
            if off:
                bad += 1
                print(f"OFF {theme} {area}/{state}: {sum(k for k, _ in off)} px in {len(off)} colours: "
                      + " ".join("%02x%02x%02x×%d" % (*c, k) for k, c in off[:8]))
    print(f"{n} shots, {bad} with a colour outside the palette")
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""tools/palette-shots.py DIR [AREA/STATE…] — the palette check of a set of sheets (S203.2c, S207.2a): tools/sheets.sh's DIR
(THEME/AREA/STATE.png and _base.png), every pixel of what a state drew, at 1:1. A colour is in the palette when it is
a token (the theme's files, the terminal's, dwl's; design-system's named inks; a rod's lit and dark row, the lacquer
times 1.5 and 0.6), or a step between one of the shot's grounds (its commonest tokens, the desk) and a token: a
letter's edge as a terminal's font draws it, a shade over the paper. Anything else is named with its count. Excepted:
the surfaces that show pictures (named below) and the metal in a frame's corners (14 px, drawn metal).
One line a shot; exit 1 with any colour outside."""
import pathlib
import re
import sys

from PIL import Image, ImageChops

ROOT = pathlib.Path(__file__).resolve().parent.parent
PICTURES = {"wallpaper", "wallpaper-down", "browser", "browser-page", "files-choose", "files-choose-down", "books", "books-down",
            "launcher-query-down", "yazi", "clipboard", "clipboard-query", "btop"}   # (pictures, a page, firefox's logo, btop's graphs: a ramp of two tokens)
CORNER = 14
NEAR = 3          # (a channel's rounding on a step between two colours)


def tokens(theme):
    """every colour the theme's own files, the terminal's and dwl's config name"""
    conf = ROOT / "configs/home/.config"
    files = [p for p in (conf / f"fedokawaii/themes/{theme}").iterdir() if p.suffix not in (".png", ".jpg")]
    files += [conf / "foot/foot.ini", ROOT / "src/dwl/config.h", ROOT / "src/dwl/dwl.patch", ROOT / "tools/build-themes.py", ROOT / "docs/design-system.md"]
    out = set()
    for f in files:
        for m in re.findall(r"(?<![0-9a-fA-F])([0-9a-fA-F]{6})(?:[0-9a-fA-F]{2})?(?![0-9a-fA-F])", f.read_text(errors="replace")):
            out.add(tuple(int(m[i:i + 2], 16) for i in (0, 2, 4)))
    lacquer = re.search(r"^lacquer ([0-9a-f]{6})", (conf / f"fedokawaii/themes/{theme}/dwl.colors").read_text(), re.M)[1]
    for by in (1.5, 0.6):
        out.add(tuple(min(255, int(int(lacquer[i:i + 2], 16) * by + 0.5)) for i in (0, 2, 4)))
    return out


def near(c, toks):
    return any(max(abs(a - b) for a, b in zip(c, t, strict=True)) <= 1 for t in toks)


def step(c, grounds, toks):
    """c lies between a ground and a token (a letter's antialiased edge, a shade over the paper)"""
    for g in grounds:
        for t in toks:
            d = [b - a for a, b in zip(g, t, strict=True)]
            k = max(range(3), key=lambda i: abs(d[i]))
            if not d[k]:
                continue
            f = (c[k] - g[k]) / d[k]
            if 0 < f < 1 and all(abs(g[i] + f * d[i] - c[i]) <= NEAR for i in range(3)):
                return True
    return False


def main():
    d = pathlib.Path(sys.argv[1])
    only = set(sys.argv[2:])
    bad = n = 0
    for theme in ("dark", "light"):
        toks = tokens(theme) | {(0, 0, 0)}                # (black: a shadow's ink)
        for f in sorted((d / theme).glob("*/*.png")):
            area, state = f.parent.name, f.stem
            if state == "_base" or state in PICTURES or (only and f"{area}/{state}" not in only) or state == "desktop":
                continue
            im = Image.open(f).convert("RGB")
            base = Image.open(f.parent / "_base.png").convert("RGB")
            box = ImageChops.difference(im, base).crop((0, 34, *im.size)).getbbox()
            if not box:
                continue
            shot = im.crop((box[0], box[1] + 34, box[2], box[3] + 34))
            ground = max(shot.getcolors(1 << 24))[1]
            for x in (0, shot.width - CORNER - 8):
                for y in (0, shot.height - CORNER - 8):
                    shot.paste(ground, (x, y, x + CORNER + 8, y + CORNER + 8))
            cols = sorted(shot.getcolors(1 << 24), reverse=True)
            grounds = [c for _, c in cols if near(c, toks)][:8] + [base.getpixel((2, 1078))]
            off = [(k, c) for k, c in cols if not near(c, toks) and not step(c, grounds, toks)]
            n += 1
            if off:
                bad += 1
                print(f"OFF {theme} {area}/{state}: {sum(k for k, _ in off)} px in {len(off)} colours: "
                      + " ".join("%02x%02x%02x×%d" % (*c, k) for k, c in off[:8]))
    print(f"{n} shots, {bad} with a colour outside the palette")
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()

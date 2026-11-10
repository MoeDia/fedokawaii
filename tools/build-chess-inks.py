#!/usr/bin/env python3
"""tools/build-chess-inks.py — the inks of the chess board and its men, for both moods: each a token of
the palette, a Wada colour, or a stated mix of two in OKLab (tools/wada-palette.py's own mix, as every
colour of the desktop; docs/design-system.md §1). Writes
configs/home/.local/share/fedokawaii/chess/inks.txt: NAME DARK LIGHT, a line each (hex).

  python3 -I tools/build-chess-inks.py [OUT]
"""
import importlib.util
import pathlib
import sys

HERE = pathlib.Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("wada", HERE / "wada-palette.py")
wada = importlib.util.module_from_spec(spec)
sys.dont_write_bytecode = True
spec.loader.exec_module(wada)
mix, W = wada.mix, wada.W


def over(top, under, a):
    """top at alpha a over under, as the frame's hairline and shadow lie on the panel's ground."""
    t = [int(top[i:i + 2], 16) for i in (0, 2, 4)]
    u = [int(under[i:i + 2], 16) for i in (0, 2, 4)]
    return "".join(f"{round(x * a + y * (1 - a)):02x}" for x, y in zip(t, u, strict=True))


def toward(base, ink, ratio):
    """base mixed toward ink, the least that reads ratio : 1 against base (a coordinate: quiet, never lost)."""
    for i in range(101):
        c = mix(base, ink, i / 100)
        if wada.contrast(c, base) >= ratio:
            return c
    raise SystemExit(f"build-chess-inks: {ink} never reaches {ratio}:1 on {base}")


def rim(base, ink, o):
    """base mixed toward ink, the least that reads 3:1 on the dark square and on its last-move wash."""
    for i in range(101):
        c = mix(base, ink, i / 100)
        if min(wada.contrast(c, o["sq_d"]), wada.contrast(c, o["ls_d"])) >= 3.0:
            return c
    raise SystemExit(f"build-chess-inks: {ink} never reaches 3:1 on the dark square")


def inks(p, mood):
    """p: the mood's palette (tools/wada-palette.py dark() or light())."""
    o = {}
    dark = mood == "dark"
    # the board (S91, 10 Nov 2026): no wood, our own grounds — black urushi with a muted stone square in the
    # dungeon, washi with a soft indigo-grey square by daylight; flat, one ink a square
    if dark:
        o["sq_l"] = mix("Neutral Gray", "Pale Raw Umber", 0.45)
        o["sq_d"] = mix("Black", "Vandyke Red", 0.18)
    else:
        o["sq_l"] = mix(p["view"], p["ground"], 0.35)
        o["sq_d"] = mix("Neutral Gray", "Olympic Blue", 0.22)
    # the year's scroll (home.py): its paper, fibres and lit fibres, the old board's light wood
    o["paper"] = mix("Ecru", "Light Brownish Olive", 0.35) if dark else mix("Ivory Buff", "Sulpher Yellow", 0.45)
    o["paper2"] = mix(o["paper"], "Pale Raw Umber", 0.14)
    o["paper3"] = mix(o["paper"], "Sulpher Yellow", 0.22)
    o["paper_ink"] = mix(o["paper"], "Black", 0.55)
    # the last move: the square washed with the accent, quietly
    o["ls_l"] = mix(o["sq_l"], p["accent"], 0.24)
    o["ls_d"] = mix(o["sq_d"], p["accent"], 0.24)
    # the picked-up man's line and the keyboard's corners: the accent, or its deep lacquer where the accent would
    # not read (the stone in the dark: the same lightness)
    for t in "ld":
        sq = o["sq_" + t]
        o["sel_" + t] = max((p["accent"], p["accent_lo"]), key=lambda c, sq=sq: wada.contrast(c, sq))
    # a square in check: the seal's red
    o["ck_l"] = mix(o["sq_l"], "Jasper Red", 0.72)
    o["ck_d"] = mix(o["sq_d"], "Jasper Red", 0.72)
    # marks on a square: a dot's ink; a coordinate the least mix toward the other square's
    # ink (dark) or the text (light: its squares are too near each other) that reads 3 : 1 on its own square
    o["dot_l"] = mix(o["sq_l"], o["sq_d"], 0.6)
    o["dot_d"] = mix(o["sq_d"], o["sq_l"], 0.45)
    o["co_l"] = toward(o["sq_l"], o["sq_d"] if dark else p["text"], 3.0)
    o["co_d"] = toward(o["sq_d"], o["sq_l"] if dark else p["text"], 3.0)
    o["accent"] = p["accent"]
    o["accent_hi"] = p["accent_hi"]
    o["select"] = p["select"]
    o["on_select"] = p["text_on_select"]
    o["asagi"] = p["asagi"]
    o["flame"] = p["flame"]
    o["gold"] = W["Isabella Color"] if dark else W["Yellow Ocher"]
    o["strong"] = p["strong"]
    o["muted"] = p["muted"]
    o["faint"] = p["faint"]
    o["edge2"] = p["edge2"]
    o["edge"] = p["edge"]
    # the frame (§4), over the ground it floats on
    if dark:
        o["hair"] = over(p["text"], p["ground"], 0.50)
        o["sh1"] = over(W["Black"], p["ground"], 0.67)
        o["sh2"] = over(W["Black"], p["ground"], 0.31)
    else:
        o["hair"] = over(p["strong"], p["ground"], 0.84)
        o["sh1"] = over(W["Pale Raw Umber"], p["ground"], 0.43)
        o["sh2"] = over(W["Pale Raw Umber"], p["ground"], 0.19)
    # the men (S91): a 1 px outline and three tones (l f d), lit from the top left — bone (dark) and porcelain
    # (light) against iron (dark) and indigo ink (light); t, the old trim, is the fill (home.py's ladder rod)
    if dark:
        o["w_o"] = mix("Black", "Vandyke Brown", 0.1)
        o["w_f"] = mix("Sulpher Yellow", "Isabella Color", 0.14)
        o["w_l"] = mix("Sulpher Yellow", "White", 0.5)
        o["w_d"] = mix("Isabella Color", "Pale Raw Umber", 0.3)
        o["b_o"] = mix("Black", "White", 0.0)
        o["b_f"] = mix("Black", "Pale Raw Umber", 0.62)
        o["b_l"] = mix("Pale Raw Umber", "Neutral Gray", 0.62)
        o["b_d"] = mix("Black", "Pale Raw Umber", 0.4)
        # the rims (S94): a man's outline where it lies on the urushi square (iron on urushi read 1.1:1, and the bone
        # queen's outline-only crown points with it): iron's fill lifted toward his light, bone's outline toward his
        # shade, the least that reads 3:1 on the square and on its last-move wash
        o["b_r"] = rim(o["b_f"], o["b_l"], o)
        o["w_r"] = rim(o["w_o"], o["w_d"], o)
    else:
        o["w_o"] = mix("Deep Slate Green", "Black", 0.5)
        o["w_f"] = mix("Sulpher Yellow", "White", 0.72)
        o["w_l"] = W["White"]
        o["w_d"] = mix("Neutral Gray", "Sulpher Yellow", 0.45)
        o["b_o"] = mix("Black", "White", 0.0)
        o["b_f"] = mix("Black", "Deep Slate Green", 0.55)
        o["b_l"] = mix("Deep Slate Green", "Neutral Gray", 0.45)
        o["b_d"] = mix("Black", "Deep Slate Green", 0.2)
        o["b_r"], o["w_r"] = o["b_o"], o["w_o"]
    o["w_t"], o["b_t"] = o["w_f"], o["b_l"]
    # the faces of the ladder (faces.txt): the same in both moods, they are the opponents, not the room
    o["face_o"] = mix("Black", "Vandyke Brown", 0.05)
    o["face_k"] = mix("Black", "Vandyke Brown", 0.1)
    o["face_w"] = mix("Sulpher Yellow", "Isabella Color", 0.14)
    o["face_l"] = mix("Sulpher Yellow", "White", 0.5)
    o["face_f"] = mix("Ecru", "Sulpher Yellow", 0.45)
    o["face_d"] = mix("Ecru", "Light Brownish Olive", 0.25)
    o["face_r"] = mix("Red Orange", "Vandyke Red", 0.25)
    o["face_e"] = W["Vandyke Red"]
    o["face_y"] = W["Isabella Color"]
    o["face_a"] = W["Jasper Red"]
    o["face_g"] = mix("Rainette Green", "Cossack Green", 0.35)
    o["face_h"] = mix("Cossack Green", "Black", 0.2)
    o["face_b"] = W["Olympic Blue"]
    o["face_n"] = mix("Black", "Olympic Blue", 0.5)
    o["face_u"] = mix("Vandyke Brown", "Pale Raw Umber", 0.5)
    o["face_i"] = mix("Rainette Green", "Sulpher Yellow", 0.2)
    return o


def main(argv):
    root = HERE.parent
    out = pathlib.Path(argv[1]) if len(argv) > 1 else root / "configs/home/.local/share/fedokawaii/chess/inks.txt"
    a, b = inks(wada.dark(), "dark"), inks(wada.light(), "light")
    lines = ["# the chess board's and men's inks, dark and light: tools/build-chess-inks.py writes this"]
    lines += [f"{k} {a[k]} {b[k]}" for k in a]
    out.write_text("\n".join(lines) + "\n", encoding="utf-8")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))

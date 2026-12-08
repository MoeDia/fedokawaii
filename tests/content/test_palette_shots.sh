#!/usr/bin/env bash
# tests/content/test_palette_shots.sh — tools/palette-shots.py (S203.2c, S207.2a, O94): a frame of the theme's own inks is
# in the palette; the other theme's ground, its desk, a retired design's ink (LK-2's indigo and green, the old gold) and a
# plain grey planted on it are each named.
. "$(dirname "$0")/lib.sh"
sandbox
for th in dark light; do
  while IFS=$'\t' read -r want name got; do
    case_ "$th: $name"
    eq "$got" "$want" "$name in $th"
  done < <(python3 -B - "$REPO" "$th" <<'P'
import importlib.util, sys
repo, th = sys.argv[1:3]
spec = importlib.util.spec_from_file_location("p", repo + "/tools/palette-shots.py"); p = importlib.util.module_from_spec(spec); spec.loader.exec_module(p)
from PIL import Image
paper, text, accent, desk = {"dark": ("181715", "ead5a8", "eb5324", "100e0d"), "light": ("e8e3c2", "122625", "a84222", "f1ebd7")}[th]
other, odesk = {"dark": ("e8e3c2", "f1ebd7"), "light": ("181715", "100e0d")}[th]
half = p.mix(p.rgb(paper), p.rgb(text), 0.5)
im = Image.new("RGB", (400, 300), p.rgb(paper))
im.paste(p.rgb(text), (20, 20, 120, 40)); im.paste(p.rgb(accent), (20, 60, 120, 80)); im.paste(half, (20, 100, 22, 110)); im.paste(p.mix(p.rgb(paper), (0, 0, 0), 0.3), (20, 120, 220, 121))
print("in", "the paper, words, an accent, a letter's edge and a shade", "OFF" if p.outside(im, th, "menu", p.rgb(desk)) else "in", sep="\t")
for name, c in (("the other theme's ground", other), ("the other theme's desk", odesk), ("LK-2's indigo", "464b8a"), ("LK-2's green", "98a47c"),
                ("the old gold", "aa7814"), ("a plain grey", "808080"), ("the penguin's orange off the fetch", "c8401c")):
    if th == "dark" and name.startswith("the penguin"):
        name, c = "the penguin's slate off the fetch", "485a58"
    q = im.copy(); q.paste(p.rgb(c), (200, 200, 220, 220))
    print("OFF", name, "OFF" if any(x == p.rgb(c) for _, x in p.outside(q, th, "menu", p.rgb(desk))) else "in", sep="\t")
a, b = sorted(p.ramp(th))[0]
edge = p.mix(p.rgb(paper), p.mix(a, b, 0.5), 0.6)        # (a letter's edge halfway up a graph of btop's)
q = im.copy(); q.paste(edge, (200, 200, 220, 220))
for state, want in (("btop", "in"), ("menu", "OFF")):
    print(want, f"a graph's ramp in {state}", "OFF" if any(x == edge for _, x in p.outside(q, th, state, p.rgb(desk))) else "in", sep="\t")
tile, ink = (p.rgb(c) for c in {"dark": ("3c2f22", "f5ecc2"), "light": ("d7bc8c", "121b1b")}[th])    # (edge2 on 0.06 % of the frame, a word's edge on it: a ground only where GROUNDS names it, O108)
edge = p.mix(tile, ink, 0.5)
q = im.copy(); q.paste(tile, (200, 200, 212, 206)); q.paste(ink, (202, 202, 206, 204)); q.putpixel((208, 203), edge)
for state, want in (("nvim", "in"), ("menu", "OFF")):
    if th == "dark" and state == "menu":
        continue   # (S225.15 lifted the dark word inks: this half-step of edge2 and strong now lies a step from muted, which a menu holds)
    print(want, f"a letter's edge on a tile of 0.06 % in {state}", "OFF" if any(x == edge for _, x in p.outside(q, th, state, p.rgb(desk))) else "in", sep="\t")
q = im.copy(); q.paste(p.rgb("464b8a"), (200, 200, 220, 220))
print("OFF", "LK-2's indigo in btop", "OFF" if p.outside(q, th, "btop", p.rgb(desk)) else "in", sep="\t")
P
)
done
done_

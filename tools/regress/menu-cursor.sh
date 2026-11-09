#!/usr/bin/env bash
# tools/regress/menu-cursor.sh — never again a cursor that leaves its ends behind (found 4 Nov in the review's
# highlight page: only the content was redrawn when the cursor moved, so the row it left kept two stubs): the timer's
# menu in the kit, the cursor walked down and up, both moods. Since sa15b the cursor has no band (select = the ground):
# yubi, the 6 × 9 pointer whose body is select_edge, 11 px left of the row (bobbing 0-2 px), centred on its 20 rows,
# and the row's ink lifted (text_on_select). Measured at each step: yubi whole (its 14 body px) and centred on the lit
# row, the lit ink on one 20 px row only, yubi's column the same on every row, none of either left anywhere else.
#   bash tools/regress/menu-cursor.sh [KIT OPTION…]
# Exit 0 held · 1 broken (said) · 2 the kit could not run
set -u
here=$(cd "$(dirname "$0")" && pwd)
out=$(mktemp -d /dev/shm/regress-cursor.XXXXXX)
[[ ${KEEP:-} == 1 ]] || trap 'rm -rf "$out"' EXIT
cat >"$out/play.sh" <<'PLAY'
panel; ready
say "lit $(sed -n 's/^text_on_select=//p' "$HOME/.config/fedokawaii/current/panel.conf")"
say "edge $(sed -n 's/^select_edge=//p' "$HOME/.config/fedokawaii/current/panel.conf")"
setsid -f kawa-timer; nap 1.5
shot s0
key Down; nap 0.4; shot s1
key Down; nap 0.4; shot s2
key Up; nap 0.4; shot s3
key Escape; nap 0.6
PLAY
for mood in dark light; do
  bash "$here/../kit.sh" --theme "$mood" --time 280 "$@" --out "$out/$mood" --play "$out/play.sh" play >"$out/$mood.log" 2>&1 \
    || { echo "menu-cursor: the kit failed ($mood): $(tail -n 2 "$out/$mood.log")" >&2; exit 2; }
done
python3 -I - "$out" <<'PY'
import sys
import numpy as np
from PIL import Image
out = sys.argv[1]
bad = []
for mood in ("dark", "light"):
    say = dict(ln.split() for ln in open(f"{out}/{mood}/play.log") if len(ln.split()) == 2)
    rgb = lambda h: np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)])
    lit, edge = rgb(say["lit"]), rgb(say["edge"])
    lefts, tops = [], []
    ims = [np.asarray(Image.open(f"{out}/{mood}/s{s}.png").convert("RGB")).astype(int) for s in range(4)]
    # the seal's red in every shot is the menu's own art (light's hourglass is drawn in it); yubi moves on s0 → s1 → s2
    art = np.logical_and.reduce([(im == edge).all(axis=2) for im in ims])
    for s, im in enumerate(ims):
        yb = (im == edge).all(axis=2) & ~art
        ink = (im == lit).all(axis=2)
        yb[:40] = False
        ink[:40] = False
        if not ink.any() or not yb.any():
            bad.append(f"{mood} s{s}: no cursor (lit ink {int(ink.sum())} px, yubi {int(yb.sum())} px)")
            continue
        ys, xs = np.nonzero(yb)
        # yubi: its body 14 px in a 9 × 6 box; no more of the seal's red anywhere (a pointer left behind)
        if yb.sum() != 14 or ys.max() - ys.min() + 1 != 7 or xs.max() - xs.min() + 1 != 4:
            bad.append(f"{mood} s{s}: yubi's body {int(yb.sum())} px in {xs.max() - xs.min() + 1} × {ys.max() - ys.min() + 1}, "
                       f"first at {int(xs[0])},{int(ys[0])}, not 14 in 4 × 7")
        top = int(ys.min()) - 1                  # (its rim's first row)
        iy, ix = np.nonzero(ink)
        # the lit ink: one row, its 20 px centred on yubi (the row's top 6 above yubi's), right of yubi's gutter
        row = top - 6
        if iy.min() < row or iy.max() >= row + 20:
            bad.append(f"{mood} s{s}: the lit ink on y {int(iy.min())}-{int(iy.max())}, off the 20 px row from {row} yubi points at")
        if ix.min() < xs.max() + 2:
            bad.append(f"{mood} s{s}: the lit ink from x {int(ix.min())}, inside yubi's gutter (yubi to {int(xs.max())})")
        lefts.append(int(xs.min()))
        tops.append(row)
    if lefts and max(lefts) - min(lefts) > 2:
        bad.append(f"{mood}: yubi's column moves between rows beyond its 2 px bob: {lefts}")
    if len(tops) == 4 and not (tops[0] < tops[1] < tops[2] and tops[3] == tops[1]
                               and tops[1] - tops[0] == tops[2] - tops[1] == 20):
        bad.append(f"{mood}: the cursor did not walk a row (20 px) at a time: {tops}")
print("menu-cursor: " + ("; ".join(bad) if bad else "held: yubi whole and centred on the lit row at every step, the row's ink lifted, nothing left behind"))
sys.exit(1 if bad else 0)
PY

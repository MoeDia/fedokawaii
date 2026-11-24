#!/usr/bin/env bash
# tools/regress/menu-cursor.sh — never again a cursor that leaves its ends behind (found 4 Nov in the review's
# highlight page: only the content was redrawn when the cursor moved, so the row it left kept two stubs): the timer's
# menu in the kit, the cursor walked down and up, both moods. Since 24 Nov (n05, v9-spec 4) the one cursor of every menu:
# its band (21 rows, a cell past the row either side), in it the one pointer (5 x 9, 25 px of select_edge) and the row's
# ink lifted (text_on_select). Measured at each step: one band, whole; the pointer whole, centred on it, its column the
# same on every row; the lit ink inside it; 24 px a step; none of the three left anywhere else.
#   bash tools/regress/menu-cursor.sh [KIT OPTION…]
# Exit 0 held · 1 broken (said) · 2 the kit could not run
set -u
here=$(cd "$(dirname "$0")" && pwd)
out=$(mktemp -d /dev/shm/regress-cursor.XXXXXX)
[[ ${KEEP:-} == 1 ]] || trap 'rm -rf "$out"' EXIT
cat >"$out/play.sh" <<'PLAY'
panel; ready
say "lit $(sed -n 's/^text_on_select=//p' "$HOME/.config/fedokawaii/current/panel.conf")"
say "band $(sed -n 's/^band=//p' "$HOME/.config/fedokawaii/current/panel.conf")"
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
    lit, edge, band = rgb(say["lit"]), rgb(say["edge"]), rgb(say["band"])
    lefts, tops, spans = [], [], []
    ims = [np.asarray(Image.open(f"{out}/{mood}/s{s}.png").convert("RGB")).astype(int) for s in range(4)]
    # the seal's red in every shot is the menu's own art (light's hourglass is drawn in it)
    art = np.logical_and.reduce([(im == edge).all(axis=2) for im in ims])
    for s, im in enumerate(ims):
        yb = (im == edge).all(axis=2) & ~art
        ink = (im == lit).all(axis=2)
        bd = (im == band).all(axis=2)
        for a in (yb, ink, bd):
            a[:40] = False
        if not (ink.any() and yb.any() and bd.any()):
            bad.append(f"{mood} s{s}: no cursor (lit ink {int(ink.sum())} px, pointer {int(yb.sum())} px, band {int(bd.sum())} px)")
            continue
        by, bx = np.nonzero(bd)
        top, foot, left, right = int(by.min()), int(by.max()), int(bx.min()), int(bx.max())
        if foot - top != 20:
            bad.append(f"{mood} s{s}: the band on y {top}-{foot}, not 21 rows (an end left behind)")
        ys, xs = np.nonzero(yb)
        if yb.sum() != 25 or ys.max() - ys.min() != 8 or xs.max() - xs.min() != 4:
            bad.append(f"{mood} s{s}: the pointer {int(yb.sum())} px in {xs.max() - xs.min() + 1} x {ys.max() - ys.min() + 1}, not 25 in 5 x 9")
        if int(ys.min()) - top != 6 or int(xs.min()) - left != 6:
            bad.append(f"{mood} s{s}: the pointer {int(xs.min()) - left} px in, {int(ys.min()) - top} down its band, not 6 and 6")
        iy, ix = np.nonzero(ink)
        if iy.min() < top or iy.max() > foot or ix.min() <= xs.max() or ix.max() > right:
            bad.append(f"{mood} s{s}: the lit ink on x {int(ix.min())}-{int(ix.max())} y {int(iy.min())}-{int(iy.max())}, off its band")
        lefts.append(int(xs.min()))
        tops.append(top)
        spans.append((left, right))
    if len(set(lefts)) > 1 or len(set(spans)) > 1:
        bad.append(f"{mood}: the cursor's columns move between rows: pointer {lefts}, band {spans}")
    if len(tops) == 4 and not (tops[0] < tops[1] < tops[2] and tops[3] == tops[1]
                               and tops[1] - tops[0] == tops[2] - tops[1] == 24):
        bad.append(f"{mood}: the cursor did not walk a row (24 px) at a time: {tops}")
print("menu-cursor: " + ("; ".join(bad) if bad else "held: one band, the pointer whole in it at every step, the row's ink lifted, nothing left behind"))
sys.exit(1 if bad else 0)
PY

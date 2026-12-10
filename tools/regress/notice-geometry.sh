#!/usr/bin/env bash
# tools/regress/notice-geometry.sh — never again (r28 s45c: the pixel audit; another app's notice,
# its title with no icon of ours, stood in the icon column with its words 21 px right of it, and a
# critical one sealed its first letter): the kit's two notices (a critical one, then a plain one,
# their titles without an icon, as other apps send them) rendered from the tree (tools/kit.sh
# --tree, the real GPU, both themes) and measured against docs/design-system.md §9 to the pixel —
#   · the frame: hairlines on x 1478 and x 1911 (434 wide: the sound panel's, S232.2), the first from y 42, the next one
#     8 rows under the one before; the fixed frame of the bar and every window (S232): the corner
#     pixels drawn in the hairline's ink, dwl's stair a pixel inside each corner, no shadow beside
#     or under it
#   · the critical one: a 3 px bar inside its left hairline (x 1479–1481) between the two stairs,
#     a pixel of ground clear of each (rows 7 to h − 8), the seal 18 × 18 on
#     x 1506–1523, centred on the title's row (y 63–82: the hairline, 20 of pad)
#   · in both, an icon before the title (the bell, ICON_BELL, for an app that sends none) and
#     every line's words from x 1531 (53 from the hairline, §9): the title's after the icon, the body's under them
#   bash tools/regress/notice-geometry.sh [KIT OPTION…]   (default --tree ~/.cache/r28/kit-tree:
#   bash tools/kit-tree.sh makes it)
# Exit 0 held · 1 broken (said) · 2 the kit could not run
set -u
here=$(cd "$(dirname "$0")" && pwd)
(($#)) || set -- --tree "$HOME/.cache/r28/kit-tree"
out=$(mktemp -d /dev/shm/regress-notice.XXXXXX)
[[ ${KEEP:-} == 1 ]] || trap 'rm -rf "$out"' EXIT
fail=0
for th in dark light; do
  bash "$here/../kit.sh" --theme "$th" "$@" --out "$out/$th" notice >"$out/kit-$th.log" 2>&1 \
    || { echo "notice-geometry: the kit failed: $(tail -n 2 "$out/kit-$th.log")" >&2; exit 2; }
  python3 -I - "$out/$th/notice.png" "$th" <<'PYEOF' || fail=1
import sys
from PIL import Image
im = Image.open(sys.argv[1]).convert("RGB"); px = im.load(); th = sys.argv[2]
OX, OY = 1380, 30                      # the kit's shot: x 1380–1919, y 30–359
def P(x, y): return px[x - OX, y - OY]
bad = []
def no(what): bad.append(what)
X0, X1, Y0 = 1478, 1911, 42
screen = P(1450, 200)
g = P(1700, Y0 + 26)                   # surface, in the pad
# each notice's top and bottom hairline down x 1700: runs that are not the screen
spans, y = [], Y0 - 2
while y < OY + im.height - 1 and len(spans) < 2:
    if P(1700, y) != screen and P(1700, y) != P(1700, Y0 - 3) and P(1700, y + 1) == g:
        top = y
        bot = next(b for b in range(top + 2, OY + im.height - 1) if P(1700, b) != g and P(1700, b + 1) != g)
        spans.append((top, bot)); y = bot + 2
    y += 1
if len(spans) != 2:
    no(f"two notices wanted down x 1700, found {spans}")
else:
    if spans[0][0] != Y0:
        no(f"the first notice's top hairline on y {spans[0][0]}, want {Y0}")
    if spans[1][0] != spans[0][1] + 9:
        no(f"the second notice's top on y {spans[1][0]}, want 8 rows under the first's bottom {spans[0][1]}")
for (top, bot), crit in zip(spans, (True, False)):
    mid = (top + bot) // 2
    if P(X0 - 1, mid) != screen or P(X0, mid) == screen or P(X1, mid) == screen:
        no(f"notice at y {top}: hairlines not on x {X0} and {X1}")
    if P(X1 + 1, mid) != screen or P(X1 + 1, bot + 1) != screen or P(1700, bot + 1) != screen or P(1700, bot + 2) != screen:
        no(f"notice at y {top}: a shadow beside or under it (x {X1 + 1}, y {bot + 1}–{bot + 2})")
    hair = P(X0, mid)
    for cx, cy, sx, sy in ((X0, top, 1, 1), (X1, top, -1, 1), (X0, bot, 1, -1), (X1, bot, -1, -1)):
        if P(cx, cy) != hair:
            no(f"notice at y {top}: corner ({cx}, {cy}) {P(cx, cy)}, not the hairline's {hair}")
        art = ("......", "......", "..yyyy", "..yyy.", "..yy..", "..y...")
        stair = {P(cx + sx * i, cy + sy * j) for j in range(6) for i in range(6) if art[j][i] == "y"}
        rest = {P(cx + sx * i, cy + sy * j) for j in range(1, 6) for i in range(1, 6) if art[j][i] == "."}
        if len(stair) != 1 or stair & {g, hair, screen}:
            no(f"notice at y {top}: the stair at ({cx}, {cy}): {stair}")
        if rest != {g}:
            no(f"notice at y {top}: ink beside the stair at ({cx}, {cy}): {rest}")
    bar = [P(x, mid) != g for x in range(X0 + 1, X0 + 6)]
    if crit and bar != [True, True, True, False, False]:
        no(f"the critical notice's left bar: {bar} on x {X0 + 1}–{X0 + 5}, want 3 px")
    if crit and [P(X0 + 1, y) != g for y in (top + 6, top + 7, bot - 7, bot - 6)] != [False, True, True, False]:
        no(f"the critical notice's left bar: not on rows {top + 7}–{bot - 7}, a pixel clear of each stair")
    if not crit and any(bar):
        no(f"the plain notice has ink inside its left hairline: {bar}")
    r0 = top + 21                      # the title's row: hairline, 20 of pad
    def ink(x0, x1, y0, y1):
        pts = [(x, y) for x in range(x0, x1) for y in range(y0, y1) if P(x, y) != g]
        return (min(p[0] for p in pts), max(p[0] for p in pts), min(p[1] for p in pts), max(p[1] for p in pts)) if pts else None
    icon = ink(X0 + 6, 1526, r0, r0 + 20)
    if crit:
        if icon != (1506, 1523, r0 + 1, r0 + 18):
            no(f"the seal: {icon}, want x 1506–1523, y {r0 + 1}–{r0 + 18}")
    elif icon is None or (icon[0], icon[1]) != (1509, 1520):
        no(f"the plain notice's title icon: {icon}, want its 12 px on x 1509–1520")
    words = ink(1524, X1 - 28, r0, r0 + 20)
    if words is None or words[0] != 1531:
        no(f"notice at y {top}: the title's words from x {words and words[0]}, want 1531")
    body = ink(X0 + 6, X1 - 28, r0 + 20, r0 + 40)
    if body is None or body[0] < 1531 or body[0] > 1533:
        no(f"notice at y {top}: the body's first line from x {body and body[0]}, not under the title's words (1531)")
for b in bad:
    print(f"notice-geometry ({th}): {b}", file=sys.stderr)
sys.exit(1 if bad else 0)
PYEOF
done
((fail)) || echo "notice-geometry: held (both themes)"
exit "$fail"

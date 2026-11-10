#!/usr/bin/env bash
# tools/regress/menu-geometry.sh — never again (r28 s45c: the pixel audit; "1 px off"): Super+U
# (ichimai, the menus' grid) rendered headless (tools/kit.sh, the real GPU, both themes) and
# measured against docs/design-system.md, "The menus' grid", to the pixel —
#   · the window 88 × 15 cells: 723 × 320 with its shadow (a column right, two rows under), a
#     hairline round it
#   · the ink inside: the tab icons from y 31, the last row to y 287; the cursor's fill from
#     x 17, the pane's rule to x 696
#   bash tools/regress/menu-geometry.sh [KIT OPTION…]   (--bin bin --repo-art: the repository's
#   popup in kawa-warm's size; without it the installed one: older on this PC in round 28, 100 × 18)
# Exit 0 held · 1 broken (said) · 2 the kit could not run
set -u
here=$(cd "$(dirname "$0")" && pwd)
out=$(mktemp -d /dev/shm/regress-menu.XXXXXX)
[[ ${KEEP:-} == 1 ]] || trap 'rm -rf "$out"' EXIT
fail=0
for th in dark light; do
  bash "$here/../kit.sh" --theme "$th" "$@" --out "$out/$th" system >"$out/kit-$th.log" 2>&1 \
    || { echo "menu-geometry: the kit failed: $(tail -n 2 "$out/kit-$th.log")" >&2; exit 2; }
  python3 -I - "$out/$th/system.png" "$th" <<'PYEOF' || fail=1
import sys
from PIL import Image
im = Image.open(sys.argv[1]).convert("RGB"); px = im.load(); th = sys.argv[2]
W, H = im.size
bad = []
def no(what): bad.append(what)
outside = px[W - 1, H - 1]
# the window: the first colour that is not the screen on the middle row, under the bar
my = 560
xs = [x for x in range(W) if px[x, my] != outside]
if not xs:
    no("no window on the screen")
else:
    x0, x1 = xs[0], xs[-1]
    hair = px[x0, my]
    ys = [y for y in range(60, H) if px[x0 + 300, y] != outside]
    y0, y1 = ys[0], ys[-1]
    if (x1 - x0 + 1, y1 - y0 + 1) != (723, 320):
        no(f"the window {x1 - x0 + 1} × {y1 - y0 + 1} (with its shadow), want 723 × 320")
    for x, y, what in ((x0, y0 + 100, "left"), (x0 + 721, y0 + 100, "right"),
                       (x0 + 300, y0, "top"), (x0 + 300, y0 + 317, "bottom")):
        if px[x, y] != hair:
            no(f"the {what} hairline: {px[x, y]} at ({x - x0},{y - y0}), want {hair}")
    ground = px[x0 + 360, y0 + 300]
    ink = [(x, y) for x in range(x0 + 2, x0 + 720) for y in range(y0 + 2, y0 + 316)
           if px[x, y] != ground]
    if not ink:
        no("the window is empty")
    else:
        got = (min(p[0] for p in ink) - x0, max(p[0] for p in ink) - x0,
               min(p[1] for p in ink) - y0, max(p[1] for p in ink) - y0)
        for (g, w, what) in zip(got, (17, 696, 31, 287),
                                ("the cursor's fill from x", "the pane's rule to x",
                                 "the tab icons' ink from y", "the last row's ink to y")):
            if g != w:
                no(f"{what} {g}, want {w}")
for b in bad:
    print(f"menu-geometry ({th}): {b}", file=sys.stderr)
sys.exit(1 if bad else 0)
PYEOF
done
((fail)) || echo "menu-geometry: held (both themes)"
exit "$fail"

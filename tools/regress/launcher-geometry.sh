#!/usr/bin/env bash
# tools/regress/launcher-geometry.sh — never again (r28 s45c: the pixel audit; "1 px off", the
# panel that jumps while you type): the launcher rendered headless (tools/kit.sh, the real GPU,
# both themes) and measured against docs/design-system.md §3, §4 and §6 to the pixel —
#   · centred on the screen: its hairlines on x 755 and x 1164, y 389 and y 690 (410 × 302),
#     two rows of shadow (x 1165, y 691–692)
#   · 16 px of pad: the heading's scroll from y 406, the content 376 wide (x 772–1147)
#   · the heading's rule on its row's row 10 (y 416), ending on the content's right edge
#   · the line you type on: 20 high, the content's width, 8 px under the heading (y 434–453)
#   · ten entries 20 apart (it never jumps while you type), each icon in the icon column
#     (centred in x 780–795 by its ink), its row's cursor at the band's left
#   bash tools/regress/launcher-geometry.sh [KIT OPTION…]   (e.g. --bin bin --repo-art before an apply)
# Exit 0 held · 1 broken (said) · 2 the kit could not run
set -u
here=$(cd "$(dirname "$0")" && pwd)
out=$(mktemp -d /dev/shm/regress-launcher.XXXXXX)
[[ ${KEEP:-} == 1 ]] || trap 'rm -rf "$out"' EXIT
fail=0
for th in dark light; do
  bash "$here/../kit.sh" --theme "$th" "$@" --out "$out/$th" launcher >"$out/kit-$th.log" 2>&1 \
    || { echo "launcher-geometry: the kit failed: $(tail -n 2 "$out/kit-$th.log")" >&2; exit 2; }
  python3 -I - "$out/$th/launcher.png" "$th" <<'PYEOF' || fail=1
import sys
from PIL import Image
im = Image.open(sys.argv[1]).convert("RGB"); px = im.load(); th = sys.argv[2]
bad = []
def no(what): bad.append(what)
X0, Y0, X1, Y1 = 755, 389, 1164, 690
ground = px[X0 + 200, Y0 + 80]
hair = px[X0 + 200, Y0]
# the frame: hairlines on all four sides, ground outside them, two rows/one column of shadow
for x, y, want, what in ((X0 + 200, Y0, hair, "top hairline"), (X0 + 200, Y1, hair, "bottom hairline"),
                         (X0, Y0 + 150, hair, "left hairline"), (X1, Y0 + 150, hair, "right hairline"),
                         (X0 + 1, Y0 + 150, ground, "pad inside the left hairline"),
                         (X1 - 1, Y0 + 150, ground, "pad inside the right hairline"),
                         (X0 + 200, Y0 + 1, ground, "pad under the top hairline"),
                         (X0 + 200, Y1 - 1, ground, "pad over the bottom hairline")):
    if px[x, y] != want:
        no(f"{what}: {px[x, y]} at ({x},{y}), want {want}")
outside = px[X0 + 200, Y0 - 2]
for x, y, what in ((X0 - 1, Y0 + 150, "left of the panel"), (X0 + 200, Y0 - 1, "above the panel"),
                   (X1 + 2, Y0 + 150, "right of its shadow"), (X0 + 200, Y1 + 3, "under its shadow")):
    if px[x, y] != outside:
        no(f"{what} is not the screen: {px[x, y]} at ({x},{y})")
for x, y, what in ((X1 + 1, Y0 + 150, "the right shadow"), (X0 + 200, Y1 + 1, "the shadow's first row"),
                   (X0 + 200, Y1 + 2, "the shadow's second row")):
    if px[x, y] in (ground, outside, hair):
        no(f"{what} missing at ({x},{y})")
C0, C1 = X0 + 17, X1 - 17              # the content: 376 px
def run(y, a=X0 + 2, b=X1 - 1):
    xs = [x for x in range(a, b) if px[x, y] != ground]
    return (min(xs), max(xs)) if xs else None
def rows(a, b, x0, x1):
    ys = [y for y in range(a, b) if any(px[x, y] != ground for x in range(x0, x1))]
    return (min(ys), max(ys)) if ys else None
# the heading: scroll (12 px, accent) in the icon column, the rule on y 416 to the content's edge
tor = rows(Y0 + 2, Y0 + 40, C0, C0 + 16)
if tor is None or tor[0] < Y0 + 17 or tor[1] > Y0 + 36:
    no(f"the heading's scroll on rows {tor}, not inside its row ({Y0 + 17}–{Y0 + 36})")
rule = [x for x in range(C0 + 100, X1) if px[x, Y0 + 27] != ground]
if not rule or max(rule) != C1:
    no(f"the heading's rule ends on x {max(rule) if rule else None}, not the content's edge {C1}")
if px[C0 + 300, Y0 + 26] != ground and px[C0 + 300, Y0 + 28] != ground and px[C0 + 300, Y0 + 27] == ground:
    no("the rule is not on its row's row 10")
# the line you type on: its box x C0..C1, y 434..453
box = px[C0 + 200, Y0 + 45]
for x, y, what in ((C0, Y0 + 50, "its left edge"), (C1, Y0 + 50, "its right edge"),
                   (C0 + 200, Y0 + 45, "its top"), (C0 + 200, Y0 + 64, "its bottom")):
    if px[x, y] == ground:
        no(f"the typing line: {what} not drawn at ({x},{y})")
for x, y, what in ((C0 - 1, Y0 + 50, "left of it"), (C1 + 1, Y0 + 50, "right of it"),
                   (C0 + 200, Y0 + 44, "above it"), (C0 + 200, Y0 + 65, "under it")):
    if px[x, y] != ground:
        no(f"the typing line runs {what} ({x},{y}): not 376 × 20 on the content")
# ten entries 20 apart from y 474: each icon's ink centred in the icon column (x 780–795)
# and its row (12–16 px of ink: centre within a pixel), nothing past the content's bottom
for i in range(10):
    r0 = Y0 + 85 + 20 * i
    ink = rows(r0, r0 + 20, C0 + 8, C0 + 24)
    if ink is None:
        no(f"entry {i + 1}: no icon in the icon column (rows {r0}–{r0 + 19})"); continue
    cols = [x for x in range(C0 + 8, C0 + 24) for y in range(r0, r0 + 20) if px[x, y] != ground]
    cx2, cy2 = min(cols) + max(cols) - (2 * C0 + 31), ink[0] + ink[1] - (2 * r0 + 19)
    if abs(cx2) > 1 or abs(cy2) > 1:          # (within half a pixel)
        no(f"entry {i + 1}: its icon off centre by {cx2 / 2:+} x, {cy2 / 2:+} y "
           f"(ink x {min(cols)}–{max(cols)}, y {ink[0]}–{ink[1]})")
if rows(Y0 + 285, Y1, C0, C1) is not None:
    no(f"ink under the tenth entry, in the bottom pad: rows {rows(Y0 + 285, Y1, C0, C1)}")
# the cursor on the first entry: in the left pad, centred on its row
cur = rows(Y0 + 85, Y0 + 105, X0 + 2, C0)
if cur is None or abs(cur[0] + cur[1] - (2 * (Y0 + 85) + 19)) > 1:
    no(f"the cursor's mark on rows {cur}, not centred on the first entry's row ({Y0 + 85}–{Y0 + 104})")
for b in bad:
    print(f"launcher-geometry ({th}): {b}", file=sys.stderr)
sys.exit(1 if bad else 0)
PYEOF
done
((fail)) || echo "launcher-geometry: held (both themes)"
exit "$fail"

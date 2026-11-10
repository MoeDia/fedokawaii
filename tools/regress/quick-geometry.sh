#!/usr/bin/env bash
# tools/regress/quick-geometry.sh — never again (r28 s45c: the pixel audit; "1 px off"): quick
# settings (Super+X) rendered headless (tools/kit.sh, the real GPU, both themes) and measured
# against docs/design-system.md §3, §4 and §6 to the pixel —
#   · under the right end: its hairlines on x 1502 and x 1911 (410 wide), the top on y 44 (the
#     windows' tops), one column and two rows of shadow
#   · every row's key cap (14 high) centred on its 24 px row (S87), its right edge on one column (x 1886)
#   · every value right-aligned on one column (x 1832), never into the marks' column
#   · every row's picture centred by its ink in the icon column (x 1527–1542) and on its row
#     (within half a pixel)
#   bash tools/regress/quick-geometry.sh [KIT OPTION…]   (e.g. --bin bin --repo-art before an apply)
# Exit 0 held · 1 broken (said) · 2 the kit could not run
set -u
here=$(cd "$(dirname "$0")" && pwd)
out=$(mktemp -d /dev/shm/regress-quick.XXXXXX)
[[ ${KEEP:-} == 1 ]] || trap 'rm -rf "$out"' EXIT
fail=0
for th in dark light; do
  bash "$here/../kit.sh" --theme "$th" "$@" --out "$out/$th" quick >"$out/kit-$th.log" 2>&1 \
    || { echo "quick-geometry: the kit failed: $(tail -n 2 "$out/kit-$th.log")" >&2; exit 2; }
  python3 -I - "$out/$th/quick.png" "$th" <<'PYEOF' || fail=1
import sys
from PIL import Image
im = Image.open(sys.argv[1]).convert("RGB"); px = im.load(); th = sys.argv[2]
bad = []
def no(what): bad.append(what)
X0, Y0, X1 = 1502, 44, 1911
ground = px[X0 + 4, 300]                       # (the pad left of the rows: the paper, S87 moved every row)
hair = px[X0 + 200, Y0]
outside = px[1919, 900]
for x, y, what in ((X0, 300, "left hairline"), (X1, 300, "right hairline")):
    if px[x, y] != hair:
        no(f"{what}: {px[x, y]} at ({x},{y}), want {hair}")
for x, y, what in ((X0 - 1, 300, "left of the panel"), (X1 + 2, 300, "right of its shadow"),
                   (X0 + 200, Y0 - 1, "above the panel")):
    if px[x, y] not in (outside,):
        no(f"{what} is not the screen: {px[x, y]} at ({x},{y})")
if px[X1 + 1, 300] in (ground, outside, hair):
    no(f"the right shadow missing at ({X1 + 1},300)")
Y1 = next((y for y in range(Y0 + 100, 1080) if px[X0 + 200, y] == hair), None)
if Y1 is None:
    no("no bottom hairline")
else:
    for y in (Y1 + 1, Y1 + 2):
        if px[X0 + 200, y] in (ground, outside, hair):
            no(f"the shadow's row {y - Y1} missing at y {y}")
    if px[X0 + 200, Y1 + 3] != outside:
        no(f"the screen not under the shadow's two rows (y {Y1 + 3})")
# the rows: found by their key caps (14 high) on the marks' right column
ys = [y for y in range(Y0 + 100, (Y1 or 1080)) if px[1886, y] != ground]
runs, s = [], None
for y in ys:
    if s is None or y != p + 1:
        if s is not None: runs.append((s, p))
        s = y
    p = y
if s is not None: runs.append((s, p))
caps = [r for r in runs if r[1] - r[0] == 13]      # (the levels' meters end on it too: 10 high)
if len(caps) < 12:
    no(f"only {len(caps)} key caps on x 1886: the marks' column moved")
for a, b in caps:
    r0 = a - 5                                   # its row: 24 px (S87), the cap centred on it
    if px[1887, a + 7] != ground:
        no(f"the row at y {r0}: ink right of the marks' column (x 1887)")
    # its picture: ink in the icon column, centred within half a pixel
    pts = [(x, y) for x in range(1515, 1548) for y in range(r0, r0 + 24) if px[x, y] != ground]
    if not pts:
        no(f"the row at y {r0}: no picture in the icon column"); continue
    xs = [q[0] for q in pts]; yy = [q[1] for q in pts]
    if min(xs) < 1527 or max(xs) > 1542:
        no(f"the row at y {r0}: its picture on x {min(xs)}–{max(xs)}, out of the icon column 1527–1542")
    cx2, cy2 = min(xs) + max(xs) - (1527 + 1542), min(yy) + max(yy) - (2 * r0 + 23)
    if abs(cx2) > 1 or abs(cy2) > 1:
        no(f"the row at y {r0}: its picture off centre by {cx2 / 2:+} x, {cy2 / 2:+} y")
    # its value: nothing between the value column's edge and the marks' column
    if any(px[x, y] != ground for x in range(1833, 1840) for y in range(r0 + 4, r0 + 20)):
        no(f"the row at y {r0}: its value runs past x 1832")
# the values' right edge: every row with a value ends on x 1832
ends = set()
for a, b in caps:
    r0 = a - 5
    ink = [x for x in range(1700, 1840) if any(px[x, y] != ground for y in range(r0 + 4, r0 + 20))]
    if ink: ends.add(max(ink))
if ends and ends != {1832}:
    no(f"the values end on x {sorted(ends)}, not one column (1832)")
for b in bad:
    print(f"quick-geometry ({th}): {b}", file=sys.stderr)
sys.exit(1 if bad else 0)
PYEOF
done
((fail)) || echo "quick-geometry: held (both themes)"
exit "$fail"

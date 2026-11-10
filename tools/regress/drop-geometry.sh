#!/usr/bin/env bash
# tools/regress/drop-geometry.sh — never again (r28 s45c: the pixel audit; "1 px off"): the bar's
# dropdowns rendered headless (tools/kit.sh --play, the real GPU, both themes) and measured
# against docs/design-system.md §3 and §6 to the pixel —
#   · do not disturb (a right-hand one, from a key): its right hairline on x 1911, its top on y 44,
#     one column and two rows of shadow; the heading's ink from x 19 (its icon centred in the
#     16 px column after the 16 px pad), its rule to 17 from the right; the four rows on a 20 px
#     pitch after the heading's 8 px of air; the chosen dot ending at the right inset
#   · the calendar (--middle): 362 wide, centred on the screen (x 779–1140), top on y 44; its
#     seven columns on a 48 px pitch, each two-digit date centred on 36 + 48 n (within half a pixel)
#   bash tools/regress/drop-geometry.sh [KIT OPTION…]   (e.g. --bin bin --repo-art before an apply)
# Exit 0 held · 1 broken (said) · 2 the kit could not run
set -u
here=$(cd "$(dirname "$0")" && pwd)
out=$(mktemp -d /dev/shm/regress-drop.XXXXXX)
[[ ${KEEP:-} == 1 ]] || trap 'rm -rf "$out"' EXIT
cat >"$out/drop.play" <<'PLAY'
panel
ready
kawa-quick dnd >/dev/null 2>&1 &
nap 1.5
shot dnd
key Escape
nap 0.8
kawa-calendar >/dev/null 2>&1 &
nap 1.5
shot cal
key Escape
nap 0.5
PLAY
fail=0
for th in dark light; do
  bash "$here/../kit.sh" --theme "$th" "$@" --play "$out/drop.play" --out "$out/$th" --time 90 play >"$out/kit-$th.log" 2>&1 \
    || { echo "drop-geometry: the kit failed: $(tail -n 2 "$out/kit-$th.log")" >&2; exit 2; }
  python3 -I - "$out/$th" "$th" <<'PYEOF' || fail=1
import sys
from PIL import Image
d, th = sys.argv[1], sys.argv[2]
bad = []
def no(what): bad.append(what)
def load(n):
    im = Image.open(f"{d}/{n}.png").convert("RGB"); return im, im.load()
def box(im, px):
    W, H = im.size; outside = px[W - 1, H - 1]
    pts = [(x, y) for y in range(41, H) for x in range(W) if px[x, y] != outside]
    if not pts: return None
    return (min(p[0] for p in pts), min(p[1] for p in pts), max(p[0] for p in pts), max(p[1] for p in pts))
def runs(vals, gap=1):
    vals = sorted(set(vals)); out = []; s = p = vals[0]
    for v in vals[1:]:
        if v > p + gap: out.append((s, p)); s = v
        p = v
    return out + [(s, p)]
# do not disturb
im, px = load("dnd"); b = box(im, px)
if not b: no("do not disturb: nothing open")
else:
    x0, y0, x1, y1 = b[0], b[1], b[2] - 1, b[3] - 2      # (the hairlines: inside the shadow)
    if (x1, y0) != (1911, 44): no(f"do not disturb: right hairline x {x1}, top y {y0}, want 1911, 44")
    g = px[x0 + 40, y1 - 5]; hair = px[x0 + 100, y0]
    if px[x1, y0 + 60] != hair or px[x0, y0 + 60] != hair or px[x0 + 100, y1] != hair:
        no("do not disturb: the hairline is not round it")
    ink = [(x, y) for x in range(x0 + 14, x1 - 13) for y in range(y0 + 14, y1 - 13) if px[x, y] != g]   # (inside the corners)
    if min(x for x, _ in ink) - x0 != 19: no(f"do not disturb: heading ink from x {min(x for x, _ in ink) - x0}, want 19")
    if x1 - max(x for x, _ in ink) != 17: no(f"do not disturb: the rule ends {x1 - max(x for x, _ in ink)} from the right, want 17")
    rows = runs([y - y0 for _, y in ink])
    tops = [r[0] for r in rows]
    if tops != [21, 49, 69, 89, 109]: no(f"do not disturb: rows' ink from y {tops}, want [21, 49, 69, 89, 109]")
    if y1 - y0 - rows[-1][1] != 20: no(f"do not disturb: {y1 - y0 - rows[-1][1]} px under the last row's ink, want 20")
    dot = [x for x in range(x1 - 60, x1 - 1) for y in range(y0 + 50, y0 + 62) if px[x, y] != g]
    if not dot or x1 - max(dot) != 25: no(f"do not disturb: the chosen dot ends {x1 - max(dot) if dot else '-'} from the hairline, want 25")
# the calendar
im, px = load("cal"); b = box(im, px)
if not b: no("the calendar: nothing open")
else:
    x0, y0, x1, y1 = b[0], b[1], b[2] - 1, b[3] - 2
    if (x0, x1, y0) != (779, 1140, 44): no(f"the calendar: x {x0}–{x1}, top {y0}, want 779–1140, 44")
    g = px[x0 + 40, y1 - 5]
    for ry in (130, 150):     # (the third and fourth weeks: two digits every day)
        cols = runs([x for x in range(x0 + 14, x1 - 13) for y in range(y0 + ry, y0 + ry + 10) if px[x, y] != g], 6)
        c = [(s + p) / 2 - x0 for s, p in cols]
        want = [36 + 48 * n for n in range(7)]
        if len(c) != 7 or any(abs(a - w) > 0.5 for a, w in zip(c, want)):
            no(f"the calendar: dates centred on {c} (row y {ry}), want {want} within half a pixel")
for m in bad:
    print(f"drop-geometry ({th}): {m}", file=sys.stderr)
sys.exit(1 if bad else 0)
PYEOF
done
((fail)) || echo "drop-geometry: held (both themes)"
exit "$fail"

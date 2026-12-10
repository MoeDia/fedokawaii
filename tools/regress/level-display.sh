#!/usr/bin/env bash
# tools/regress/level-display.sh — never again (r27-15c: the level display drawn apart from quick
# settings' meters): the volume key's level shown by the panel's own window, headless
# (tools/kit.sh, the real GPU, both themes), measured against docs/design-system.md §9 —
#   · its frame 258 × 58 (16 px of pad, a row of 24, the hairline), centred, its foot 72 px above the
#     screen's bottom edge; the shadow under it and at its right
#   · its meter (§4 Meter, S229.2: quick settings' pips at length): 32 pips 3 × 9 every 5 px at
#     40 px into the content, 47 % → 15 lit (half up) in one ink, the 17 after them a dot at the
#     heart in another, the air between them the panel's ground
#   · gone 1.2 s after the last key (not there 1.6 s later)
#   bash tools/regress/level-display.sh [KIT OPTION…]   (e.g. --bin bin --repo-art before an apply)
# Exit 0 held · 1 broken (said) · 2 the kit could not run
set -u
here=$(cd "$(dirname "$0")" && pwd)
out=$(mktemp -d /dev/shm/regress-level.XXXXXX)
[[ ${KEEP:-} == 1 ]] || trap 'rm -rf "$out"' EXIT
cat >"$out/play.sh" <<'PLAY'
panel; nap 1.5
. "$HOME/.config/fedokawaii/icons.sh"
kawa-osd "$ICON_VOL_2" volume 47; nap 0.5; shot shown
nap 1.6; shot gone
PLAY
fail=0
no() { echo "level-display ($th): $*" >&2; fail=1; }
for th in dark light; do
  bash "$here/../kit.sh" --theme "$th" "$@" --out "$out/$th" --play "$out/play.sh" play >"$out/kit-$th.log" 2>&1 \
    || { echo "level-display: the kit failed: $(tail -n 2 "$out/kit-$th.log")" >&2; exit 2; }
  m=$(python3 -I - "$out/$th/shown.png" "$out/$th/gone.png" <<'EOF'
import sys
from PIL import Image
im = Image.open(sys.argv[1]).convert("RGB"); g = Image.open(sys.argv[2]).convert("RGB")
W, H = im.size; ground = im.getpixel((5, H - 5))
# the frame: the box of what is not the ground in the screen's lower third
pts = [(x, y) for y in range(H * 2 // 3, H) for x in range(W) if im.getpixel((x, y)) != ground]
if not pts:
    print("none"); sys.exit()
xs = [p[0] for p in pts]; ys = [p[1] for p in pts]
x0, x1, y0, y1 = min(xs), max(xs), min(ys), max(ys)
# the frame is the box less its shadow (a column right, two rows under)
fw, fh = x1 - x0, y1 - y0 - 1
foot = H - 1 - (y1 - 2)
centre2 = x0 + (x1 - 1)                                   # (twice the frame's middle)
# the meter: 32 pips from the content's x 24 (16 px of pad, the frame's 1), 24 rows down
sx, sy = x0 + 1 + 16 + 24, y0 + 24
air = im.getpixel((sx + 3, sy + 4))                      # (between the first two pips)
ink, dot = im.getpixel((sx + 1, sy + 4)), im.getpixel((sx + 5 * 31 + 1, sy + 4))
def pip(i):                                              # "l" lit (the whole 3 × 9 the ink), "d" a dot alone, "?"
    x = sx + 5 * i
    box = {im.getpixel((x + a, sy + b)) for a in range(3) for b in range(9)}
    if box == {ink}:
        return "l"
    rest = {im.getpixel((x + a, sy + b)) for a in range(3) for b in range(9) if (a, b) != (1, 4)}
    return "d" if rest == {air} and im.getpixel((x + 1, sy + 4)) == dot else "?"
pips = "".join(pip(i) for i in range(32))
gaps = all(im.getpixel((sx + 5 * i + 3 + a, sy + b)) == air for i in range(31) for a in range(2) for b in range(9))
gone = any(g.getpixel((x, yy)) != ground for yy in range(y0, y1 + 1, 3) for x in range(x0, x1 + 1, 3))
print(fw, fh, foot, centre2, pips, int(gaps), int(ink != dot != air), int(gone))
EOF
)
  [[ $m != none ]] || { no "nothing shown"; continue; }
  read -r fw fh foot c2 pips gaps inks gone <<<"$m"
  ((fw == 258 && fh == 58)) || no "the frame $fw × $fh, not 258 × 58"
  ((foot == 72)) || no "its foot $foot px above the screen's edge, not 72"
  ((c2 >= 1918 && c2 <= 1920)) || no "not centred: the frame's middle ×2 is $c2 (1919 on a 1920 px screen)"
  [[ $pips == lllllllllllllllddddddddddddddddd ]] || no "the pips $pips, not 15 lit and 17 dots (47 % of 32, half up)"
  ((gaps == 1)) || no "the air between the pips not the ground"
  ((inks == 1)) || no "the lit pips, the dots and the ground not three inks"
  ((gone == 0)) || no "still there 1.6 s after the key"
done
((fail)) && exit 1
echo "level-display: held — 258 × 58, centred, 72 px above the edge, the meter 47 % as 15 of 32 pips, gone in time, both themes"

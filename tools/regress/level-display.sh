#!/usr/bin/env bash
# tools/regress/level-display.sh — never again (r27-15c: the level display drawn apart from quick
# settings' meters): the volume key's level shown by the panel's own window, headless
# (tools/kit.sh, the real GPU, both themes), measured against docs/design-system.md §9 —
#   · its frame 258 × 54 (16 px of pad, a row, the hairline), centred, its foot 72 px above the
#     screen's bottom edge; the shadow under it and at its right
#   · its meter (tairyoku, §4 Meter; sa15e): 158 × 10 at 40 px into the content, the brass 3 px at
#     each end, 47 % → 71 px of the 152 lit (half up), its front column the top row's ink, the
#     first quarter's notch passed (the trough's ink), the other two unlit (the rim's)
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
# the meter: 158 × 10 from the content's x 24 (16 px of pad, the frame's 1), 22 rows down
sx, sy = x0 + 1 + 16 + 24, y0 + 22
rim = im.getpixel((sx + 100, sy)); trough = im.getpixel((sx + 154, sy + 5))
brass = all(im.getpixel((sx + k, sy + j)) == im.getpixel((sx + 157 - k, sy + j)) != trough
            for k in range(3) for j in range(10)) and im.getpixel((sx - 1, sy + 5)) != im.getpixel((sx, sy + 5))
row = [im.getpixel((x, sy + 5)) for x in range(sx + 3, sx + 155)]
lit = next((i for i, c in enumerate(row) if c == trough), 152)
front = lit > 1 and all(im.getpixel((sx + 2 + lit, sy + j)) == im.getpixel((sx + 3, sy + 1)) for j in range(1, 9))
notch = "".join("p" if im.getpixel((sx + 3 + 38 * q, sy + 1)) == trough else "u" if im.getpixel((sx + 3 + 38 * q, sy + 1)) == rim else "?"
                for q in (1, 2, 3))
gone = any(g.getpixel((x, yy)) != ground for yy in range(y0, y1 + 1, 3) for x in range(x0, x1 + 1, 3))
print(fw, fh, foot, centre2, int(brass), lit, int(front), notch, int(gone))
EOF
)
  [[ $m != none ]] || { no "nothing shown"; continue; }
  read -r fw fh foot c2 brass lit front notch gone <<<"$m"
  ((fw == 258 && fh == 54)) || no "the frame $fw × $fh, not 258 × 54"
  ((foot == 72)) || no "its foot $foot px above the screen's edge, not 72"
  ((c2 >= 1918 && c2 <= 1920)) || no "not centred: the frame's middle ×2 is $c2 (1919 on a 1920 px screen)"
  ((brass == 1)) || no "the meter's brass not 3 px at both ends of 158"
  ((lit == 71)) || no "the fill $lit px, not 71 (47 % of the 152, half up)"
  ((front == 1)) || no "the fill's front column not the top row's ink"
  [[ $notch == puu ]] || no "the quarter notches $notch, not puu (the first passed, two unlit)"
  ((gone == 0)) || no "still there 1.6 s after the key"
done
((fail)) && exit 1
echo "level-display: held — 258 × 54, centred, 72 px above the edge, the meter 47 % as 71 px of 152 in its brass, gone in time, both themes"

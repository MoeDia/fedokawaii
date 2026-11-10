#!/usr/bin/env bash
# tests/static/test_single_border.sh — one border per surface (S91.5, owner 10 Nov: "quick settings has 2
# borders"). What floats hangs with its right hairline on a window's border (8 px in): a see-through
# hairline let that border draw a second line. The hairlines of the panels (quick settings, every menu,
# the power dialog) and of the notices are opaque, and tools/border-check.py fails a picture with a double.
. "$(dirname "$0")/../lib/harness.sh"
T="$REPO/configs/home/.config/fedokawaii/themes"

case_ "the hairline of what floats is opaque in both moods: panels and notices"
for m in dark light; do
  grep -qE '^hair=[0-9a-f]{6}ff$' "$T/$m/panel.conf" && _ok || _no "$m panel.conf: hair is see-through: $(grep '^hair=' "$T/$m/panel.conf")"
  b=$(sed -n '0,/^\[/{s/^border-color=#//p}' "$T/$m/mako")
  [[ $b =~ ^[0-9a-f]{6}(ff)?$ ]] && _ok || _no "$m mako: the notice's border is see-through: #$b"
done

case_ "border-check: one border passes, a line showing through or a second line inside fails"
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
python3 -B - "$d" <<'TSB_PY'
import sys
from PIL import Image, ImageDraw
d = sys.argv[1]
def panel(name, bleed=False, inner=False, tick=False, window=False):
    im = Image.new("RGB", (300, 200), (0x18, 0x17, 0x15))
    g = ImageDraw.Draw(im)
    g.rectangle((50, 20, 249, 179), outline=(0x80, 0x73, 0x5b))
    if bleed:
        g.line((249, 21, 249, 178), fill=(0xe9, 0x91, 0x63))
    if inner:
        g.rectangle((52, 22, 247, 177), outline=(0x2d, 0x25, 0x1e))
    if tick or window:      # S94.2: a window's border under the frame's top and right, cut 14 px out or running on
        run = 14 if tick else 45
        g.line((50 - run, 20, 50, 20), fill=(0xeb, 0x53, 0x24))
        g.line((249, 179, 249, 179 + run), fill=(0xeb, 0x53, 0x24))
    g.line((51, 180, 250, 180), fill=(0x14, 0x14, 0x14)); g.line((250, 21, 250, 180), fill=(0x14, 0x14, 0x14))
    im.save(f"{d}/{name}.png")
panel("one"); panel("bleed", bleed=True); panel("inner", inner=True)
panel("tick", tick=True); panel("window", window=True)
TSB_PY
python3 -B "$REPO/tools/border-check.py" "$d/one.png" --find 80735b >/dev/null && _ok || _no "a single border failed"
python3 -B "$REPO/tools/border-check.py" "$d/bleed.png" 50 20 200 160 >/dev/null; [[ $? == 1 ]] && _ok || _no "a border showing through passed"
python3 -B "$REPO/tools/border-check.py" "$d/inner.png" --find 80735b >/dev/null; [[ $? == 1 ]] && _ok || _no "a second line inside passed"

case_ "border-check: a tick out of a corner fails, the window's border running on and the shadow pass"
python3 -B "$REPO/tools/border-check.py" "$d/tick.png" 50 20 200 160 >"$d/out"; [[ $? == 1 ]] && [[ $(grep -c 'tick 14 px' "$d/out") == 2 ]] \
  && _ok || _no "a corner tick passed: $(cat "$d/out")"
python3 -B "$REPO/tools/border-check.py" "$d/window.png" 50 20 200 160 >/dev/null && _ok || _no "a window's border running on failed"
python3 -B "$REPO/tools/border-check.py" "$d/one.png" 50 20 200 160 >/dev/null && _ok || _no "the frame's shadow read as a tick"

done_

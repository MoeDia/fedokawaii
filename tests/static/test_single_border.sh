#!/usr/bin/env bash
# tests/static/test_single_border.sh — one border per surface (S91.5, owner 10 Nov: "quick settings has 2
# borders"). What floats hangs with its right hairline on a window's border (8 px in): a see-through
# hairline let that border draw a second line. The hairlines of the panels (quick settings, every menu,
# the power dialog) and of the notices are opaque, and tools/border-check.py fails a picture with a double.
. "$(dirname "$0")/../lib/harness.sh"
T="$REPO/configs/home/.config/fedokawaii/themes"

case_ "the hairline of what floats is opaque in both moods: panels and notices"
for m in dark light; do
  grep -qE '^hair=[0-9a-f]{6}(ff)?$' "$T/$m/panel.conf" && _ok || _no "$m panel.conf: hair is see-through: $(grep '^hair=' "$T/$m/panel.conf")"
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

case_ "border-check: no --rods mode (S232: dwl hangs nothing on rods; one frame everywhere)"
python3 -B "$REPO/tools/border-check.py" "$d/one.png" --rods 82241f >/dev/null 2>&1; [[ $? == 2 ]] && _ok || _no "--rods still read"

case_ "border-check --windows: app windows' frames (§12; S221, S222: the bar's frame, tiled or floating) pass, closed too (12 rows, the two stairs one on the other); a second line, a shadow under a window, the brass in a corner (the frame before S222), a misshapen stair, a stray line of the frame's ink, a frame under the closed 12 rows fail"
python3 -B - "$d" <<'TSB_PY'
import sys
from PIL import Image, ImageDraw
d = sys.argv[1]
desk, paper, rule, focus, s1, s2 = (0x10, 0x0e, 0x0d), (0x17, 0x16, 0x14), (0x60, 0x28, 0x1e), (0xeb, 0x53, 0x24), (0x01, 0x01, 0x01), (0x08, 0x07, 0x06)
yellow, brass = (0xe2, 0xb5, 0x40), (0xc5, 0xa5, 0x6e)
STAIR = ("......", "......", "..yyyy", "..yyy.", "..yy..", "..y...")
def frame(g, x0, y0, x1, y1, ink, art=STAIR, shadow=False, kanagu=False):
    g.rectangle((x0, y0, x1, y1), fill=paper, outline=ink)        # (the corner pixels drawn: square)
    for cx, cy, sx, sy in ((x0, y0, 1, 1), (x1, y0, -1, 1), (x0, y1, 1, -1), (x1, y1, -1, -1)):
        for j, row in enumerate(art):
            for i, ch in enumerate(row):
                if ch == "y":
                    g.point((cx + sx * i, cy + sy * j), fill=yellow)
        if kanagu:      # (over the corner and its hairline, as dwl drew it until S222; the corner pixel left out)
            g.point((cx, cy), fill=desk)
            for i in range(1, 11):
                for k in (0, 1):
                    g.point((cx + sx * i, cy + sy * k), fill=brass); g.point((cx + sx * k, cy + sy * i), fill=brass)
    if shadow:
        g.line((x0 + 1, y1 + 1, x1, y1 + 1), fill=s1); g.line((x0 + 2, y1 + 2, x1 + 1, y1 + 2), fill=s2)
        g.line((x1 + 1, y0 + 2, x1 + 1, y1), fill=s2)
def desk_(name, second=False, shadow=False, kanagu=False, wrong=False, stray=False, short=False, closed=False):
    im = Image.new("RGB", (400, 300), desk)
    g = ImageDraw.Draw(im)
    foot = 53 if closed else 50 if short else 250
    art = ("......", "......", "..yyy.", "..yyy.", "..yy..", "..y...") if wrong else STAIR
    frame(g, 20, 42, 199, foot, rule, art=art, kanagu=kanagu)
    frame(g, 208, 42, 379, 250, focus, shadow=shadow)
    if second:      # (an old border left drawn under the new one)
        g.line((209, 44, 378, 44), fill=(0x2d, 0x25, 0x1e))
    if stray:       # (a frame's hairline left on the desk)
        g.line((30, 280, 180, 280), fill=rule)
    im.save(f"{d}/{name}.png")
desk_("win"); desk_("closed", closed=True); desk_("second", second=True); desk_("shadow", shadow=True)
desk_("kanagu", kanagu=True); desk_("wrong", wrong=True); desk_("stray", stray=True); desk_("short", short=True)
TSB_PY
w() { python3 -B "$REPO/tools/border-check.py" "$d/$1.png" --windows 60281e,eb5324 --like "$d/win.png" --moving >"$d/out"; }
w win && [[ $(grep -c 'one frame$' "$d/out") == 2 ]] && _ok || _no "two windows' frames failed: $(cat "$d/out")"
w closed && _ok || _no "a window closed (12 rows, its stairs one on the other) failed: $(cat "$d/out")"
w second; [[ $? == 1 ]] && grep -q 'second line under the top hairline' "$d/out" && _ok || _no "a second line inside a window's frame passed: $(cat "$d/out")"
w shadow; [[ $? == 1 ]] && grep -q "a shadow under it" "$d/out" && _ok || _no "a shadow under a window passed: $(cat "$d/out")"
w kanagu; [[ $? == 1 ]] && grep -q 'stair is not' "$d/out" && _ok || _no "the brass in a window's corner passed: $(cat "$d/out")"
w wrong; [[ $? == 1 ]] && grep -q 'stair is not' "$d/out" && _ok || _no "a stair unlike the reference passed: $(cat "$d/out")"
w stray; [[ $? == 1 ]] && grep -q 'with no frame' "$d/out" && _ok || _no "a stray line of the frame's ink passed: $(cat "$d/out")"
w short; [[ $? == 1 ]] && grep -q 'under the closed frame' "$d/out" && _ok || _no "a frame under 12 rows passed: $(cat "$d/out")"
done_

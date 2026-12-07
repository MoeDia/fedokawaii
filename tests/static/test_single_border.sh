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

case_ "border-check --rods: a scroll's frame passes, closed too (--moving); rods unlike, a shade on a rod, a second line under a rod, a broken silk fail"
python3 -B - "$d" <<'TSB_PY'
import sys
from PIL import Image, ImageDraw
d = sys.argv[1]
desk, paper, hair, shade = (0x10, 0x0e, 0x0d), (0x17, 0x16, 0x14), (0x80, 0x73, 0x5b), ((0x13, 0x14, 0x14), (0x15, 0x15, 0x14))
lit, lac, dark, ink = (0xc3, 0x36, 0x2e), (0x82, 0x24, 0x1f), (0x4e, 0x16, 0x13), (0x11, 0x13, 0x14)
def scroll(name, silk_over_top=False, second=False, gap=False, red=False, foot=200, shade_closed=False, band=False):
    # dwl's scrollrods(): the surface x 60..259 (its hairlines), the rods' tops at 30 and 200
    im = Image.new("RGB", (320, 260), desk)
    g = ImageDraw.Draw(im)
    x, w, top = 60, 200, 30
    room = foot - top - 6       # the paper's rows between the rods: a shade row only over paper (x02)
    g.rectangle((x, top, x + w - 1, foot + 5), fill=paper)
    g.line((x, top, x, foot + 5), fill=hair); g.line((x + w - 1, top, x + w - 1, foot + 5), fill=hair)
    def rod(at, side):
        for r, c in ((0, lit), (1, lac), (2, lac), (3, lac), (4, dark), (5, ink)):
            g.line((x - 2, at + r, x + w + 1, at + r), fill=c)
        g.rectangle((x - 6, at - 1, x - 3, at + 6), fill=dark); g.rectangle((x + w + 2, at - 1, x + w + 5, at + 6), fill=dark)
        g.line((x - 5, at, x - 4, at), fill=lit); g.line((x + w + 3, at, x + w + 4, at), fill=lit)
        for k in (0, 1) if room > 3 or shade_closed else ():
            j = at + 6 + k if side > 0 else at - 1 - k
            g.line((x, j, x + w - 1, j), fill=shade[k])
    rod(top, 1); rod(foot, -1)
    g.line((x + 2, foot + 6, x + w + 1, foot + 6), fill=(0x10, 0x11, 0x11)); g.line((x + 2, foot + 7, x + w + 1, foot + 7), fill=(0x10, 0x0f, 0x0f))
    s0 = top if silk_over_top else top + 6       # the silk: between the rods (the slip: from the top rod's first row)
    if foot > s0:
        g.rectangle((x - 2, s0, x - 1, foot - 1), fill=dark); g.rectangle((x + w, s0, x + w + 1, foot - 1), fill=dark)
    if second:
        g.line((x, top + 10, x + w - 1, top + 10), fill=(0x2d, 0x25, 0x1e))
    if gap:
        g.line((x - 2, 110, x - 1, 110), fill=desk)
    if band:     # the power dialog's chosen row, a band from hairline to hairline, filling most of a paper half open
        g.rectangle((x + 1, 50, x + w - 2, 75), fill=(0x24, 0x23, 0x21))
    if red:      # a line of the lacquer's red in what the paper shows (the launcher's chosen row): not a rod
        g.line((x + 20, 120, x + w - 21, 120), fill=lac)
    im.save(f"{d}/{name}.png")
scroll("scroll"); scroll("red", red=True); scroll("closed", foot=36); scroll("shaded", foot=36, shade_closed=True); scroll("band", foot=86, band=True); scroll("cut", silk_over_top=True); scroll("under", second=True); scroll("gap", gap=True)
TSB_PY
python3 -B "$REPO/tools/border-check.py" "$d/scroll.png" --rods 82241f >"$d/out" && _ok || _no "a scroll's frame failed: $(cat "$d/out")"
python3 -B "$REPO/tools/border-check.py" "$d/red.png" --rods 82241f >"$d/out" && _ok || _no "a red line on the paper was taken for a rod: $(cat "$d/out")"
python3 -B "$REPO/tools/border-check.py" "$d/closed.png" --rods 82241f --moving >"$d/out" && _ok || _no "the rods closed (an unroll's first frame) failed: $(cat "$d/out")"
python3 -B "$REPO/tools/border-check.py" "$d/band.png" --rods 82241f --moving >"$d/out" && _ok || _no "a band of the picture filling a half-open paper read as second lines: $(cat "$d/out")"
python3 -B "$REPO/tools/border-check.py" "$d/shaded.png" --rods 82241f --moving >"$d/out"; [[ $? == 1 ]] && grep -q 'rods are not alike' "$d/out" \
  && _ok || _no "the lower rod's shade on the closed upper rod passed: $(cat "$d/out")"
python3 -B "$REPO/tools/border-check.py" "$d/cut.png" --rods 82241f >"$d/out"; [[ $? == 1 ]] && grep -q 'rods are not alike' "$d/out" \
  && _ok || _no "the silk over the top rod's ends passed: $(cat "$d/out")"
python3 -B "$REPO/tools/border-check.py" "$d/under.png" --rods 82241f >"$d/out"; [[ $? == 1 ]] && grep -q 'second line under the top rod' "$d/out" \
  && _ok || _no "a second line under the top rod passed: $(cat "$d/out")"
python3 -B "$REPO/tools/border-check.py" "$d/gap.png" --rods 82241f >"$d/out"; [[ $? == 1 ]] && grep -q "silk's column" "$d/out" \
  && _ok || _no "a broken silk passed: $(cat "$d/out")"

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

#!/usr/bin/env bash
# tools/regress/grub-geometry.sh — never again (r28 s45c: the pixel audit; the boot menu's box held
# four rows and a dead strip of 22 px under them: 16 px of air over its rows, 38 under (1080p); the
# countdown's trough stood 7 px under the box, not 8; the hint line's ink sat 1 px left of the middle):
# theme.sh's own theme.txt for 1080p (×2) and 4K (×3), laid out by GRUB 2.12's rules (grub-core/gfxmenu/gui_list.c draw_menu,
# get_num_shown_items, gui_label.c label_paint) with the art/grub/sumi-N.pf2 the menu uses, measured
# by ink —
#   · the box centred on the screen; four rows shown (two kernels during an update, the snapshots,
#     the firmware's settings) and none cut: item_padding of air above the first and under the last
#   · each row's words centred on the row by their capitals within half a pixel; 4·GS px of the
#     vermilion before their ink
#   · the torii centred on the middle column, 16·GS px above the box; the countdown's trough as
#     wide as the box, 4·GS px under it; the hint line centred, below the trough's box
#   bash tools/regress/grub-geometry.sh
# Exit 0 held · 1 broken (said)
set -u
here=$(cd "$(dirname "$0")" && pwd)
repo=$here/../..
bad=0
for mode in 1920x1080 3840x2160; do
  MH=${mode#*x}
  GS=$((MH / 720)); ((GS < 2)) && GS=2; ((GS > 4)) && GS=4
  # shellcheck disable=SC2034  # read by the eval of theme.sh's lines below
  FS=$((14 * GS)) PH=$((14 * GS)) MODE=$mode GT=$(mktemp -d)
  # shellcheck disable=SC2034  # (the INK_ values are read by the theme.sh lines it runs)
  INK_GROUND=000000 INK_TEXT=111111 INK_STRONG=222222 INK_FAINT=333333
  # the lines of theme.sh that size the box and write theme.txt, run as they are
  eval "$(sed -n '/^  BW=\$((560 \* GS))/,/^  } >"\$GT\/theme.txt"/p' "$repo/theme.sh")"
  python3 -I -B - "$GT/theme.txt" "$repo/art/grub/sumi-$FS.pf2" "$repo/art/grub/torii.xpm" "$mode" "$GS" <<'PYEOF' || bad=1
import re, struct, sys
theme, pf2, xpm, mode, GS = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4], int(sys.argv[5])
W, H = map(int, mode.split("x"))
t = open(theme).read()
bad = []
def font(path):
    b = open(path, "rb").read(); i = 0; s = {}
    while True:
        n = b[i:i + 4].decode(); l = struct.unpack(">I", b[i + 4:i + 8])[0]
        if n == "DATA": break
        s[n] = b[i + 8:i + 8 + l]; i += 8 + l
    g = {}
    for j in range(0, len(s["CHIX"]), 9):
        code, _, off = struct.unpack(">IBI", s["CHIX"][j:j + 9])
        w, h, xo, yo, dw = struct.unpack(">HHhhh", b[off:off + 10])
        bits = b[off + 10:off + 10 + (w * h + 7) // 8]
        g[code] = (h, xo, yo, dw, [(x, y) for y in range(h) for x in range(w) if bits[(y * w + x) // 8] >> (7 - (y * w + x) % 8) & 1])
    return struct.unpack(">H", s["ASCE"])[0], struct.unpack(">H", s["DESC"])[0], g
asc, desc, G = font(pf2)
def ink(text, base):   # (left, right, top, bottom, advance) of text drawn from x 0, baseline on row base
    x = 0; xs = []; ys = []
    for ch in text:
        h, xo, yo, dw, on = G[ord(ch)]
        for px, py in on: xs.append(x + xo + px); ys.append(base - yo - h + py)
        x += dw
    return min(xs), max(xs), min(ys), max(ys), x
def block(kind):
    return re.search(r"^\+ " + kind + r" \{(.*?)^\}", t, re.M | re.S)[1]
def num(b, key, whole):
    v = re.search(rf"\b{key} = (\S+)", b)[1]
    m = re.fullmatch(r"(\d+)%([+-]\d+)?", v)
    return whole * int(m[1]) // 100 + int(m[2] or 0) if m else int(v)
mid_x = (W - 1) / 2
# the box
m = block("boot_menu")
bx, by, bw, bh = num(m, "left", W), num(m, "top", H), num(m, "width", W), num(m, "height", H)
ih, pad, sp = num(m, "item_height", 0), num(m, "item_padding", 0), num(m, "item_spacing", 0)
if abs(bx + (bw - 1) / 2 - mid_x) > 0.5 or abs(by + (bh - 1) / 2 - (H - 1) / 2) > 0.5:
    bad.append(f"the box {bw} × {bh} at {bx},{by}: not centred")
border, sel_w = 1, 4 * GS                      # menu_*.png 1 px; select_w.png 4·GS (theme.sh)
shown = (bh + sp - 2 * pad - 2 * border) // (ih + sp)
if shown != 4: bad.append(f"the box shows {shown} rows, want 4")
under = bh - 2 * border - 2 * pad - shown * ih - (shown - 1) * sp
if under: bad.append(f"the box: {pad} px of air over the first row, {pad + under} under the last (want {pad} both)")
# a row's words: baseline as draw_menu sets it, their capitals centred on the row
base = (ih - (asc + desc)) // 2 + asc
_, _, top, bottom, _ = ink("FEDORA LINUX", base)
if abs((top + bottom) / 2 - (ih - 1) / 2) > 0.5:
    bad.append(f"a row's words: capitals on rows {top}–{bottom} of {ih}, not centred")
left = ink("Fedora Linux", base)[0]
if sel_w + left != 4 * GS: bad.append(f"a row's words: {sel_w + left} px of vermilion before their ink, want {4 * GS}")
# the torii
img = block("image")
tx, ty = num(img, "left", W), num(img, "top", H)
rows = [l for l in re.findall(r'^"(.*)",?$', open(xpm).read(), re.M)]
tw, th = map(int, rows[0].split()[:2]); n = int(rows[0].split()[2]); art = rows[1 + n:1 + n + th]
k = 4 * GS
cols = [x for r in art for x, c in enumerate(r) if c != "."]; lines = [y for y, r in enumerate(art) if r.strip(".")]
if abs(tx + (min(cols) * k + (max(cols) + 1) * k - 1) / 2 - mid_x) > 0.5: bad.append("the torii: not on the middle column")
if by - (ty + (max(lines) + 1) * k) != 16 * GS: bad.append(f"the torii: {by - (ty + (max(lines) + 1) * k)} px over the box, want {16 * GS}")
# the countdown's trough (its top row) and the hint line
p = block("progress_bar")
px_, py_, pw, ph = num(p, "left", W), num(p, "top", H), num(p, "width", W), num(p, "height", H)
if (px_, pw) != (bx, bw): bad.append("the trough: not as wide as the box")
if py_ - (by + bh) != 4 * GS: bad.append(f"the trough: {py_ - (by + bh)} px under the box, want {4 * GS}")
lb = block("label")
ly = num(lb, "top", H); text = re.search(r'text = "(.*)"', lb)[1]
a, b, _, _, adv = ink(text, asc)
lx = (W - adv) // 2
if abs(num(lb, "left", W) + lx + (a + b) / 2 - mid_x) > 0.5: bad.append("the hint line: not centred")
if ly < py_ + ph: bad.append("the hint line: inside the trough's box")
for msg in dict.fromkeys(bad):
    print(f"grub-geometry ({mode}): {msg}", file=sys.stderr)
sys.exit(1 if bad else 0)
PYEOF
  rm -rf "$GT"
done
((bad)) && exit 1
echo "grub-geometry: held"

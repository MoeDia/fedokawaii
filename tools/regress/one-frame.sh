#!/usr/bin/env bash
# tools/regress/one-frame.sh — never again (S232, 10 Dec 2026: "same everywhere ... FULLY unified"): one frame on
# everything, the bar's. A headless kit (tools/kit.sh, the real GPU, both themes) shows the bar, a notice and the level
# display on the bare desk, then quick settings, then two tiled windows; every frame on screen is found by the stair in
# its top-left corner and measured against design-system §4 "Frame":
#   · a 1 px hairline on all four edges, its corner pixels drawn (square), one ink: the bar's `rule` — the accent on
#     what holds the keys (the focused window, a panel)
#   · in each corner, a pixel inside the hairline, the stair: rows of 4, 3, 2 and 1 px in `yellow`, mirrored
#   · nothing round it: the row under its bottom hairline and the column past its right one are the desk (no shadow,
#     no rods, no brass) — where it stands on the bare desk
#   · the corners of every frame the same, pixel for pixel, once the hairline's ink is named: each frame's four 8 × 8
#     corners read from the shot and compared across the bar, the notice, the level display, the windows and the panel (s232c)
#   · two tiled windows' outer hairlines on x 8 and 1911 (the bar's), 8 px between them (r27-15, the 1 px off gaps)
#   bash tools/regress/one-frame.sh [KIT OPTION…]   (e.g. --bin bin --repo-art before an apply)
# Exit 0 held · 1 broken (said) · 2 the kit could not run
set -u
here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/../.." && pwd)
out=$(mktemp -d /dev/shm/regress-oneframe.XXXXXX)
[[ ${KEEP:-} == 1 ]] || trap 'rm -rf "$out"' EXIT
cat >"$out/play.sh" <<'PLAY'
panel; ready
. "$HOME/.config/fedokawaii/icons.sh"
notify-send "one frame" "the same everywhere"; nap 1.2
kawa-osd "$ICON_VOL_2" volume 47; nap 0.4; shot float
nap 2.5
chord logo x; nap 1.2; shot panel
key Escape; nap 0.8
foot -e sleep 60 >/dev/null 2>&1 &
nap 1.2
foot -e sleep 60 >/dev/null 2>&1 &
nap 1.5
at 1400 600
nap 0.6
shot windows
PLAY
fail=0
for th in dark light; do
  bash "$here/../kit.sh" --theme "$th" --time 90 "$@" --out "$out/$th" --play "$out/play.sh" play >"$out/kit-$th.log" 2>&1 \
    || { echo "one-frame: the kit failed: $(tail -n 2 "$out/kit-$th.log")" >&2; exit 2; }
  python3 -I - "$out/$th" "$repo/configs/home/.config/fedokawaii/themes/$th/waybar.css" "$th" <<'PYEOF' || fail=1
import re
import sys
from PIL import Image

d, css, th = sys.argv[1:4]
tok = dict(re.findall(r"@define-color (\S+) +#([0-9a-f]{6});", open(css).read()))
RULE, ACCENT, STAIR = (tuple(bytes.fromhex(tok[k])) for k in ("rule", "accent", "yellow"))
NAME = {RULE: "rule", ACCENT: "accent"}
bad = []


def frames(f):
    """Every frame in the shot: (x0, y0, x1, y1, hairline ink), found by its top-left stair."""
    im = Image.open(f).convert("RGB")
    px, (W, H) = im.load(), im.size
    s = lambda x, y: 0 <= x < W and 0 <= y < H and px[x, y] == STAIR
    found = []
    for y in range(2, H - 4):
        for x in range(2, W - 4):
            if not (s(x, y) and not s(x - 1, y) and not s(x, y - 1)):
                continue
            if not all(s(x + i, y + j) for j, n in enumerate((4, 3, 2, 1)) for i in range(n)):
                continue
            x0, y0 = x - 2, y - 2
            hair = px[x0, y0]
            x1 = x0
            while x1 + 1 < W and px[x1 + 1, y0] == hair:
                x1 += 1
            y1 = y0
            while y1 + 1 < H and px[x0, y1 + 1] == hair:
                y1 += 1
            found.append((x0, y0, x1, y1, hair))
    return im, found


def corner(px, x0, y0, x1, y1, hair, cx, cy):
    """A corner's 6 × 6, turned to the top-left's place: H the hairline's ink, S the stair's, . anything else."""
    rows = []
    for j in range(6):
        r = ""
        for i in range(6):
            p = px[x1 - i if cx else x0 + i, y1 - j if cy else y0 + j]
            r += "H" if p == hair else "S" if p == STAIR else "."
        rows.append(r)
    return rows


WANT = ["HHHHHH", "H.....", "H.SSSS", "H.SSS.", "H.SS..", "H.S..."]
want = {"float": ["rule"] * 3, "panel": ["accent", "rule"], "windows": ["accent", "rule", "rule"]}
for shot, inks in want.items():
    im, fs = frames(f"{d}/{shot}.png")
    px = im.load()
    got = sorted(NAME.get(f[4], "#%02x%02x%02x" % f[4]) for f in fs)
    if got != sorted(inks):
        bad.append(f"{shot}: frames {got}, wanted {sorted(inks)}: {[f[:4] for f in fs]}")
    desk = px[5, im.size[1] - 5]
    for x0, y0, x1, y1, hair in fs:
        where = f"{shot} {x0},{y0}–{x1},{y1}"
        for cx in (0, 1):
            for cy in (0, 1):
                c = corner(px, x0, y0, x1, y1, hair, cx, cy)
                if c != WANT:
                    bad.append(f"{where}: corner {'BT'[cy]}{'LR'[cx]} {'/'.join(c)}, not {'/'.join(WANT)}")
        edges = [(x, y) for x in range(x0, x1 + 1) for y in (y0, y1)] + [(x, y) for y in range(y0, y1 + 1) for x in (x0, x1)]
        off = [e for e in edges if px[e] != hair]
        if off:
            bad.append(f"{where}: {len(off)} hairline pixels not its ink, the first {off[0]}")
        if shot != "windows":     # (on the bare desk: nothing round it)
            ring = [(x, y1 + k) for x in range(x0 + 1, x1 + 3) for k in (1, 2) if y1 + k < im.size[1]] + \
                   [(x1 + 1, y) for y in range(y0 + 1, y1 + 1) if x1 + 1 < im.size[0]]
            near = [e for e in ring if px[e] != desk]
            if near:
                bad.append(f"{where}: {len(near)} pixels round it not the desk (a shadow?), the first {near[0]} {px[near[0]]}")
    if shot == "windows":         # (r27-15's 1 px off gaps: the windows' outer edges the bar's, 8 px between them)
        ws = sorted(f for f in fs if f[1] > 30)
        if len(ws) == 2 and not (ws[0][0] == 8 and ws[1][2] == 1911 and ws[1][0] - ws[0][2] - 1 == 8):
            bad.append(f"windows: hairlines on x {ws[0][0]}, {ws[0][2]} | {ws[1][0]}, {ws[1][2]}: not 8 and 1911, 8 px apart")
# (S232.3, s232c: one frame, pixel for pixel — every frame's four 8 × 8 corners, the real pixels, compared across the
# bar, the notice, the level display, the windows and the panel: those of one hairline ink identical, and the accent's
# and the rule's the same pixels but for the hairline's own)
def corners(f, x0, y0, x1, y1):
    im = Image.open(f).convert("RGB")
    out = []
    for cx in (0, 1):
        for cy in (0, 1):
            out.append(tuple(im.getpixel((x1 - i if cx else x0 + i, y1 - j if cy else y0 + j)) for j in range(8) for i in range(8)))
    return out
seen = {}
for shot in want:
    _, fs = frames(f"{d}/{shot}.png")
    for x0, y0, x1, y1, hair in fs:
        if x1 - x0 < 20 or y1 - y0 < 20:
            continue
        c = corners(f"{d}/{shot}.png", x0, y0, x1, y1)
        flat = [tuple("H" if p == hair else p for p in k) for k in c]   # (the hairline's ink named: accent and rule compared)
        # (inside the stair the frame's own ground: a window's, a notice's, a panel's may differ — only H and the stair)
        flat = [tuple(p if p == "H" or p == STAIR else "." for p in k) for k in flat]
        seen.setdefault(tuple(flat), []).append(f"{shot} {x0},{y0} {NAME.get(hair, hair)}")
if len(seen) != 1:
    bad.append("the frames' corners differ pixel for pixel: " + " | ".join("; ".join(v) for v in seen.values()))
if bad:
    print("\n".join(f"one-frame ({th}): {b}" for b in bad), file=sys.stderr)
    sys.exit(1)
PYEOF
done
((fail)) && exit 1
echo "one-frame: held — the bar, the windows (focused: the accent), a notice, the level display and quick settings (the accent) in one frame: square hairline, the stair 4 3 2 1 in every corner, nothing round it; the windows on x 8 and 1911, 8 px apart; both themes"

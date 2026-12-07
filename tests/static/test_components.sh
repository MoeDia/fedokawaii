#!/usr/bin/env bash
# tests/static/test_components.sh — S220.1 (row cp1): tools/components.py reads the parts that repeat off the gallery's
# shots by script. Here on pictures drawn to known numbers, in both themes' inks: the bar's frame (its corner pixels
# drawn, the 4-3-2-1 stair a pixel inside, no shadow), a window's (corners left out, the 12 x 12 fitting, two shadow
# rows and a column: the frame before S221/S222, which the --same cases must tell apart), a floating one's (S222), a
# keycap's parts; a shot missing is exit 2.
. "$(dirname "$0")/../lib/harness.sh"
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
tool="$REPO/tools/components.py"

python3 -B - "$d" "$REPO" <<'TC_PY'
import pathlib, re, sys
from PIL import Image, ImageDraw
d, repo = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
for t in ("dark", "light"):
    th = repo / "configs/home/.config/fedokawaii/themes" / t
    bar = dict(re.findall(r"@define-color\s+([\w-]+)\s+#([0-9a-f]{6})", (th / "waybar.css").read_text()))
    dwl = dict(re.findall(r"^(\w+) ([0-9a-f]{6})", (th / "dwl.colors").read_text(), re.M))
    pan = dict(re.findall(r"^(\w+)=([0-9a-f]{6})", (th / "panel.conf").read_text(), re.M))
    rgb = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))
    desk = (0x10, 0x0e, 0x0d) if t == "dark" else (0xf1, 0xeb, 0xd7)
    # the bar: 8,8 1904 x 26, its border, the stair at 2 px from each corner
    im = Image.new("RGB", (1920, 1080), desk); g = ImageDraw.Draw(im)
    g.rectangle((8, 8, 1911, 33), fill=rgb(bar["ground"]), outline=rgb(bar["rule"]))
    for k, n in enumerate((4, 3, 2, 1)):
        g.line((10, 10 + k, 10 + n - 1, 10 + k), fill=rgb(bar["yellow"]))
    (d / t / "desktop").mkdir(parents=True)
    im.save(d / t / "desktop/desktop.png")
    # two windows: the focused one right, the corners left out, a 12 x 12 fitting, the shadow
    im = Image.new("RGB", (1920, 1080), desk); g = ImageDraw.Draw(im)
    for x0, x1, ink in ((8, 954, dwl["border"]), (962, 1911, dwl["focus"])):
        g.rectangle((x0, 42, x1, 1071), fill=rgb(bar["ground"]), outline=rgb(ink))
        g.line((x0 + 1, 1072, x1, 1072), fill=(0, 0, 0)); g.line((x0 + 2, 1073, x1 + 1, 1073), fill=(1, 1, 1))
        g.line((x1 + 1, 44, x1 + 1, 1073), fill=(1, 1, 1))
        for cx, cy in ((x0, 42), (x1, 42), (x0, 1071), (x1, 1071)):
            im.putpixel((cx, cy), desk)
        g.rectangle((x0 + 1, 43, x0 + 11, 53), fill=rgb(pan["kanagu"]))
    im.save(d / t / "desktop/tiles-2.png")
    # a keycap in the help: key paper, an edge2 frame 64 x 17 (the lip its last row), at 616,225
    im = Image.new("RGB", (1920, 1080), rgb(bar["ground"])); g = ImageDraw.Draw(im)
    g.rectangle((616, 225, 679, 241), fill=rgb(pan["key"]), outline=rgb(pan["edge2"]))
    (d / t / "menus").mkdir(parents=True)
    im.save(d / t / "menus/help.png")
TC_PY

case_ "the bar's frame: the border's ink, its corner pixels drawn, the stair 4 3 2 1 a pixel inside, no shadow"
out=$(python3 -B "$tool" "$d" --only bar-frame); r=$?
eq "$r" 0
has "$out" "hairline top: 60281e (border, rule)"
has "$out" "hairline top: b07864 (border, rule)"
has "$out" "corner pixels: tl the hairline, tr the hairline, bl the hairline, br the hairline"
has "$out" "fitting (top left): 4 x 4 from 2,2 of the corner; pixels a row [4, 3, 2, 1]"
has "$out" "row 1 under: the ground"

case_ "the windows found by their inks: the focused one, corners left out, the 12 x 12 fitting, the shadow's rows and column"
out=$(python3 -B "$tool" "$d" --only window-frame,window-frame-focus); r=$?
eq "$r" 0
has "$out" "dark: box 962,42 950 x 1030"
has "$out" "dark: box 8,42 947 x 1030"
has "$out" "corner pixels: tl left out"
has "$out" "fitting (top left): 11 x 11 from 1,1 of the corner"
has "$out" "row 1 under: 000000 (no name) x 1..949"
has "$out" "row 2 under: 010101 (no name) x 2..950"
has "$out" "column 1 right: 010101 (no name)"

case_ "a part: its paper, and each ink's box in it (the keycap's frame 64 x 17)"
out=$(python3 -B "$tool" "$d" --only keycap); r=$?
eq "$r" 0
has "$out" "paper: 221e1a (key)"
has "$out" "3c2f22 (edge2, hp_rim) ×"
has "$out" ": 2,2 64 x 17"

case_ "the crops: each theme at 1:1 and both at 4x"
python3 -B "$tool" "$d" --only bar-frame --crops "$d/crops" >/dev/null
[[ -s $d/crops/bar-frame-dark.png && -s $d/crops/bar-frame-light.png && -s $d/crops/bar-frame-4x.png ]] && _ok || _no "crops: $(ls "$d/crops")"

case_ "--same: the bar's frame against a window's, pixel by pixel: today's three differences said, exit 1"
out=$(python3 -B "$tool" "$d" --same bar-frame,window-frame); r=$?
eq "$r" 1
has "$out" "dark: corner tl: bar-frame ≠ window-frame"
has "$out" "light: row 1 under: bar-frame none | window-frame"
has "$out" "column right: bar-frame none"

case_ "--same: windows drawn as the bar (square corners, the stair, no shadow) are the same frame, focused or not"
python3 -B - "$d" <<'TC_PY'
import sys, pathlib
from PIL import Image, ImageDraw
d = pathlib.Path(sys.argv[1])
for t in ("dark", "light"):
    bar = Image.open(d / t / "desktop/desktop.png")
    im = Image.open(d / t / "desktop/tiles-2.png").convert("RGB"); g = ImageDraw.Draw(im)
    desk = bar.getpixel((2, 1078)); ground = bar.getpixel((400, 20))
    for x0, x1 in ((8, 954), (962, 1911)):
        hair = im.getpixel((x0, 500))
        g.rectangle((x0, 42, x1 + 1, 1073), fill=desk); g.rectangle((x0, 42, x1, 1071), fill=ground, outline=hair)
        for k, n in enumerate((4, 3, 2, 1)):
            g.line((x0 + 2, 44 + k, x0 + 2 + n - 1, 44 + k), fill=bar.getpixel((10, 10)))   # (as the drawn bar: its top left)
    im.save(d / t / "desktop/tiles-2.png")
TC_PY
out=$(python3 -B "$tool" "$d" --same bar-frame,window-frame); r=$?
eq "$r" 0 "$out"
has "$out" "light: bar-frame and window-frame: the same corners, rows under and column right"
rc 0 python3 -B "$tool" "$d" --same bar-frame,window-frame-focus

case_ "S222: a floating app window (btop over the desk, focused, anywhere): found by its focus ink; with the kanagu and the shadow it is not the bar's frame (exit 1), drawn as the bar it is (exit 0)"
python3 -B - "$d" <<'TC_PY'
import sys, pathlib
from PIL import Image, ImageDraw
d = pathlib.Path(sys.argv[1])
for t in ("dark", "light"):
    bar = Image.open(d / t / "desktop/desktop.png").convert("RGB")
    tiles = Image.open(d / t / "desktop/tiles-2.png").convert("RGB")
    desk, ground, yellow = bar.getpixel((2, 1078)), bar.getpixel((400, 20)), bar.getpixel((10, 10))
    focus, brass = tiles.getpixel((962, 500)), (0xc5, 0xa5, 0x6e)   # (the brass body, as a kanagu)
    (d / t / "apps").mkdir(parents=True, exist_ok=True)
    for name, stair in (("btop", 0), ("btop-a", 1)):
        im = Image.new("RGB", (1920, 1080), desk); g = ImageDraw.Draw(im)
        x0, y0, x1, y1 = 247, 134, 1672, 979
        g.rectangle((x0, y0, x1, y1), fill=ground, outline=focus)
        if stair:
            for k, n in enumerate((4, 3, 2, 1)):
                g.line((x0 + 2, y0 + 2 + k, x0 + 2 + n - 1, y0 + 2 + k), fill=yellow)
        else:
            g.line((x0 + 1, y1 + 1, x1, y1 + 1), fill=(0, 0, 0)); g.line((x0 + 2, y1 + 2, x1 + 1, y1 + 2), fill=(1, 1, 1))
            g.line((x1 + 1, y0 + 2, x1 + 1, y1 + 2), fill=(1, 1, 1))
            for cx, cy in ((x0, y0), (x1, y0), (x0, y1), (x1, y1)):
                im.putpixel((cx, cy), desk)
            g.rectangle((x0 + 1, y0 + 1, x0 + 11, y0 + 11), fill=brass)
        im.save(d / t / f"apps/{name}.png")
TC_PY
out=$(python3 -B "$tool" "$d" --only window-frame-float); r=$?
eq "$r" 0 "$out"
has "$out" "dark: box 247,134 1426 x 846"
has "$out" "corner pixels: tl left out"
out=$(python3 -B "$tool" "$d" --same bar-frame,window-frame-float); r=$?
eq "$r" 1
has "$out" "dark: corner tl: bar-frame ≠ window-frame-float"
has "$out" "light: column right: bar-frame none | window-frame-float"
for t in dark light; do mv "$d/$t/apps/btop-a.png" "$d/$t/apps/btop.png"; done
out=$(python3 -B "$tool" "$d" --same bar-frame,window-frame-float); r=$?
eq "$r" 0 "$out"
has "$out" "dark: bar-frame and window-frame-float: the same corners, rows under and column right"
has "$out" "light: bar-frame and window-frame-float: the same corners, rows under and column right"

case_ "a shot missing: said, exit 2"
rm "$d/light/menus/help.png"
out=$(python3 -B "$tool" "$d" --only keycap); r=$?
eq "$r" 2
has "$out" "light: no shot"

done_

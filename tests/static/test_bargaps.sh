#!/usr/bin/env bash
# tests/static/test_bargaps.sh — the bar's spacing, worked out from the drawings and the style,
# to the pixel (the numbers style.css's header promises, and the bar measures on screen; the design
# of 16 Nov 2026, refined S169):
#   · a sign before a value (icons.sh's ICON_BAR_*): exactly 7 px from it to the value (16 from its left edge)
#   · every module with a sign and a value draws it with ICON_BAR_*, never "icon value"
#   · no module holds a fixed width but the two beside the clock
#   · the bar is a window (S172): 26 rows, the letters on 16–25, the windows' tops on y 42; the first box on x 21,
#     the arrow's last column its mirror; the clock on the screen's middle, 16 px to the date and to the sky
#   · the face: a letter 6 px, 8 px on; every letter's ink from the pen to 2 px before the next, every sign's to its end
. "$(dirname "$0")/../lib/harness.sh"

case_ "ICON_BAR_*: each icon's ink from the pen, 6 px from it to the value's (S172)"
out=$(python3 -I - "$REPO" 2>&1 <<'EOF'
import re, sys
root = sys.argv[1]
src = open(root + "/tools/build-icons.py").read().split("if __name__")[0]
g = {"__name__": "bi", "__file__": root + "/tools/build-icons.py"}
exec(compile(src, "build-icons", "exec"), g)
icons = g["twins"](g["parse"](open(root + "/art/icons.txt").read()))
by_cp = {ic["code"]: ic for ic in icons}   # (each its own code: FIRST + its place, a twin TWIN + it)
bad, n = [], 0
for line in open(root + "/configs/home/.config/fedokawaii/icons.sh"):
    m = re.match(r"ICON_BAR_(\w+)=\$'(.*)'$", line.strip())
    if not m:
        continue
    n += 1
    text = bytes(int(h, 16) for h in m.group(2).split("\\x")[1:]).decode()
    if any(ord(ch) not in by_cp for ch in text):
        continue                              # (the bar's own signs, as wide as drawn: the last case)
    x, ink, first = 0, None, None
    for ch in text:
        ic = by_cp[ord(ch)]
        cols = [i for r in ic["rows"] for i, c in enumerate(r) if c == "#"]
        if cols:
            ink = (x + ic["x"] + min(cols), x + ic["x"] + max(cols))
            first = ink[0] if first is None else first
        x += ic["adv"]
    name = m.group(1).lower()
    if first != 0:
        bad.append(f"{name}: its ink starts {first} px from the pen")
    if x - ink[1] - 1 != g["BAR_GAP"] or g["BAR_GAP"] != 6:
        bad.append(f"{name}: {x - ink[1] - 1} px to the value")
if n < 40:
    bad.append(f"only {n} ICON_BAR_* found")
print("\n".join(bad))
EOF
)
[[ -z $out ]] && _ok || _no "$out"

case_ "an icon appended moves no other icon and no twin (a session on its old font never draws a wrong icon)"
out=$(python3 -I - "$REPO" 2>&1 <<'PYAPPEND'
import sys
root = sys.argv[1]
src = open(root + "/tools/build-icons.py").read().split("if __name__")[0]
g = {"__name__": "bi", "__file__": root + "/tools/build-icons.py"}
exec(compile(src, "build-icons", "exec"), g)
text = open(root + "/art/icons.txt").read()
before = {ic["name"]: ic["code"] for ic in g["twins"](g["parse"](text))}
grown = g["twins"](g["parse"](text + "\n@zz-new\n" + "#." * 6 + "\n" + ".#" * 6 + "\n"))
after = {ic["name"]: ic["code"] for ic in grown}
moved = [n for n in before if after[n] != before[n]]
codes = list(after.values())
print("moved:", moved[:5], "twice:", len(codes) - len(set(codes)),
      "ranges:", all(g["FIRST"] <= ic["code"] < g["TWIN"] for ic in grown if not ic.get("twin")),   # (a cell's own code, as a twin's: past the numbered ones)
      all(ic["code"] >= g["TWIN"] for ic in grown if ic.get("twin")))
PYAPPEND
)
eq "$out" "moved: [] twice: 0 ranges: True True"
case_ "the modules draw an icon before a value with ICON_BAR_* (no space between)"
bad=$(grep -nE '\$ICON_(VOL_[0-4]|VOL_MUTE|BRI_[0-4]|MEMORY|USB|HOURGLASS)\b[^"]* (\$|%|<span)|"%s %s<span|"%s %d' \
  "$REPO/bin/kawa-volume" "$REPO/bin/kawa-brightness" "$REPO/bin/kawa-mem" "$REPO/bin/kawa-drives" "$REPO/bin/kawa-timer" \
  | grep -vE ':[0-9]+:\s*#|notify-send|line (row|on)')
[[ -z $bad ]] && _ok || _no "$bad"
for f in kawa-volume kawa-brightness kawa-mem kawa-drives kawa-timer; do
  grep -q 'ICON_BAR_' "$REPO/bin/$f" || _no "$f draws no ICON_BAR_"
done
grep -q 'ic[f"bar_dl_{frame}"]' "$REPO/bin/kawa-downloads" && _ok || _no "kawa-downloads draws its icon with a space"

CSS=$REPO/configs/home/.config/waybar/style.css
case_ "no module of the bar holds a fixed width — but the date's part and the sky's, as wide as each other: the clock between them never moves"
bad=$(grep -nE 'min-width: *[0-9]+px' "$CSS" | grep -vE 'min-width: *(0|1)px|^[0-9]+:#custom-(date|weather) \{ min-width')
[[ -z $bad ]] && _ok || _no "$bad"

case_ "the bar is a window (S172), from the style and the face: its box 8 px from the top and the sides, 26 rows (the border, 7, the letters' 10, 7, the border), the windows' tops on y 42; its ground the windows', its border the thin rule's, a yellow stair in each corner; the boxes on x 21, 37, 53, the arrow's end on x 1898; the clock's ink on the screen's middle, the date 16 px before it and the sky 16 px after; no keyline, no tick"
out=$(python3 -I - "$REPO" 2>&1 <<'EOF'
import json, re, sys
from PIL import Image, ImageDraw, ImageFont
root = sys.argv[1]
css = re.sub(r"/\*.*?\*/|@import[^;]*;", "", open(root + "/configs/home/.config/waybar/style.css").read(), flags=re.S)
rules = {}
for sel, body in re.findall(r"([^{}]+)\{([^{}]*)\}", css):
    for one in sel.split(","):
        rules.setdefault(one.strip(), {}).update(
            {k.strip(): v.strip() for k, v in (d.split(":", 1) for d in body.split(";") if ":" in d)})
def px(sel, prop):
    return int(rules[sel][prop].removesuffix("px"))
conf = json.loads(re.sub(r"^\s*//.*$", "", open(root + "/configs/home/.config/waybar/config.jsonc").read(), flags=re.M))
bad = []
def want(what, got, exp):
    if got != exp:
        bad.append(f"{what}: {got}, not {exp}")
font = ImageFont.truetype(root + "/configs/home/.local/share/fonts/SumiBar.ttf", px("*", "font-size"))
def ink(text):
    im = Image.new("1", (80, 30), 0)
    ImageDraw.Draw(im).text((10, 5), text, font=font, fill=1)
    b = im.getbbox()
    return b[0] - 10, b[1] - 5, b[2] - 10, b[3] - 5
line = sum(font.getmetrics())
want("the face's line", line, 12)
want("a letter's rows", ink("M")[1::2], (0, 10))
want("a letter's width and its advance", (ink("M")[2] - ink("M")[0], {font.getlength(c) for c in "AMWabz0189"}), (6, {8.0}))
want("a space, a colon", (font.getlength(" "), font.getlength(":")), (4.0, 4.0))
sh = open(root + "/configs/home/.config/fedokawaii/icons.sh").read()
def sign(name):
    m = re.search(rf"^{name}=\$'([^']*)'", sh, re.M)
    return bytes(int(h, 16) for h in m.group(1).split("\\x")[1:]).decode()
want("a sign's rows and width", (ink(sign("ICON_WS_BOX_BAR"))[1::2], font.getlength(sign("ICON_WS_BOX_BAR")), font.getlength(sign("ICON_SUN_BAR"))), ((0, 10), 10.0, 10.0))
want("the arrow: 10 x 6 on the letters' middle", (ink(sign("ICON_ARROW_DOWN_BAR"))[1::2], font.getlength(sign("ICON_ARROW_DOWN_BAR"))), ((2, 8), 10.0))
# the box: waybar's margins and height; GTK lays the modules over the box's border and padding
box = rules["window#waybar"]
want("the box's place", (conf["margin-top"], conf["margin-left"], conf["margin-right"], conf["height"], "margin-bottom" in conf), (8, 8, 8, 26, False))
want("its ground, border and padding", (box["background-color"], box["border"], box["padding"], box["background-origin"]), ("@ground", "1px solid @rule", "1px", "content-box"))
sizes = [t.strip() for t in box["background-size"].split(",")]
places = [t.strip() for t in box["background-position"].split(",")]
want("the corners: four stairs of 4, 3, 2, 1", sizes, ["4px 1px", "3px 2px", "2px 3px", "1px 4px"] * 4)
want("each in its corner", places, ["0% 0%"] * 4 + ["100% 0%"] * 4 + ["0% 100%"] * 4 + ["100% 100%"] * 4)
want("all yellow", box["background-image"].count("linear-gradient(@yellow, @yellow)"), 16)
top, bottom = px("label", "padding-top"), px("label", "padding-bottom")
want("the rows: 8 to the letters (the border, 7 of air), their 10, 2 under the baseline and 6", (top, line, bottom, top + line + bottom), (8, 12, 6, 26))
want("the letters' rows on the screen", (conf["margin-top"] + top, conf["margin-top"] + top + 9), (16, 25))
want("the windows' tops (the margin, the height, dwl's 8 px gap)", conf["margin-top"] + conf["height"] + 8, 42)
want("the first box", conf["margin-left"] + px("#custom-tag1", "margin-left"), 21)
want("box to box", 10 + px(".tag", "padding-right"), 16)
want("the arrow's last column", 1920 - conf["margin-right"] - px("#custom-menu", "margin-right") - 1, 1898)
want("the arrow's end the first box's mirror", 1919 - 1898, 21)
# the middle: the group is the date's cell, the clock's, the sky's; its middle the box's (x 960)
dw, ww = px("#custom-date", "min-width"), px("#custom-weather", "min-width")
pl, pr = px("#custom-time", "padding-left"), px("#custom-time", "padding-right")
gap = sign("ICON_GAP")
clock = font.getlength("07:23:05") + 2 * font.getlength(gap) + font.getlength("PM")
left = 960 - (dw + pl + clock + pr + ww) / 2 + dw + pl          # the clock's first column
want("the clock's ink", (left, left + clock - 2 - 1), (923, 996))
want("its middle the screen's", (left + left + clock - 2) / 2, 960)
want("figures to AM/PM, ink to ink", 2 + 2 * font.getlength(gap), 6)
want("the date: ten characters, its ink's end 24 px before the clock (S234.8)", (font.getlength("MON 16 NOV"), dw, left - (left - pl - 2)), (72.0, 72, 24))
want("the sky: its sign 24 px after the clock's ink (S234.8)", (left + clock + pr) - (left + clock - 2), 24)
# the layout's tag on the clock's middle in both states (S234.8): capitals rows 0-10 of the line, small letters 4-10
kb, kc = rules["#custom-kb"], rules["#custom-kb.caps"]
small, cap = ink("\ue061\ue072")[1::2], ink("AR")[1::2]
mid = lambda pad, rows: conf["margin-top"] + int(pad.rstrip("px")) + (rows[0] + rows[1] - 1) / 2
want("the layout's rows add up to the bar's", {int(kb["padding-top"][:-2]) + line + int(kb["padding-bottom"][:-2]), int(kc["padding-top"][:-2]) + line + int(kc["padding-bottom"][:-2])}, {26})
want("the layout's ink on the clock's middle, Caps Lock off and on", (mid(kb["padding-top"], small), mid(kc["padding-top"], cap)), (20.5, 20.5))
want("the date to the right, the sky to the left", (conf["custom/date"]["align"], conf["custom/weather"]["align"]), (1, 0))
want("the date and the degrees muted (words: 7 : 1, S206.3b)", (rules["#custom-date"]["color"], rules["#custom-weather"]["color"]), ("@muted", "@muted"))
# what runs: 16 px from its ink to the next's (S185.2a: the layout 16 px before the arrow) — a module
# ending in a letter or a figure has the letter's 2 px of air after its ink (advance 8, ink 6), one
# ending in a sign none (advance 10, ink 10): the padding is 14 after a letter, 16 after a sign
air = font.getlength("M") - (ink("M")[2] - ink("M")[0])
ends_letter = ("#custom-nowplaying", "#custom-timer", "#custom-record", "#custom-drives.count", "#custom-downloads", "#custom-kb", "#custom-mem", "#custom-volume")
ends_sign = ("#custom-mode", "#custom-drives", "#custom-downloads.bare")
want("what runs: 16 px from its ink to the next's", {air + px(m, "padding-right") for m in ends_letter} | {px(m, "padding-right") for m in ends_sign}, {16})
want("no keyline, no tick in the style", ("text-shadow" in css.split("tooltip")[0], "bar-key" in css, "bar-hair" in css, "background-position: 10px" in css), (False, False, False, False))
print("\n".join(bad))
EOF
)
[[ -z $out ]] && _ok || _no "$out"

case_ "every bar sign but the volume's ends where its ink does (§8: 16 px from ink to ink; x03)"
out=$(python3 -I - "$REPO" 2>&1 <<'EOF'
import sys
from fontTools.ttLib import TTFont
root = sys.argv[1]
src = open(root + "/tools/build-icons.py").read().split("if __name__")[0]
g = {"__name__": "bi", "__file__": root + "/tools/build-icons.py"}
exec(compile(src, "build-icons.py", "exec"), g)
f = TTFont(root + "/configs/home/.local/share/fonts/SumiFace.ttf")
for ic in g["parse"](g["BAR_SRC"].read_text(), "icons-bar.txt", even=False):
    if ic["name"].startswith("vol-"):
        continue
    cols = [c for c in range(ic["w"]) if any(r[c] == "#" for r in ic["rows"])]
    want = (cols[-1] - cols[0] + 1) * 100
    n = "i_" + ic["name"].replace("-", "_")
    if n in f["hmtx"].metrics:
        if f["hmtx"][n][0] != want:
            print(f"{n}: advance {f['hmtx'][n][0]}, its ink {want}")
EOF
)
[[ -z $out ]] && _ok || _no "$out"

case_ "every letter and figure of Sumi Bar begins at the pen and ends 2 px before the next: the layout's last letter too (\"ar\" stood 2 px short of the arrow's 16)"
out=$(python3 -I - "$REPO" 2>/dev/null <<'EOF'
import sys
from fontTools.ttLib import TTFont
from fontTools.pens.boundsPen import BoundsPen
f = TTFont(sys.argv[1] + "/configs/home/.local/share/fonts/SumiBar.ttf")
gs, cm, n = f.getGlyphSet(), f.getBestCmap(), 0
for cp in [*range(0x30, 0x3A), *range(0x41, 0x5B), *(c for c in cm if 0xE000 <= c < 0xE080)]:
    b = BoundsPen(gs)
    gs[cm[cp]].draw(b)
    n += 1
    if b.bounds[0] != 0 or f["hmtx"][cm[cp]][0] != b.bounds[2] + 200:
        print(f"{cp:x}: advance {f['hmtx'][cm[cp]][0]}, its ink {b.bounds[0]}..{b.bounds[2]}")
if n < 40:
    print(f"only {n}")
EOF
)
[[ -z $out ]] && _ok || _no "$out"

case_ "every sign of Sumi Bar but the volume's ends where its ink does (the moon began 2 px in; x03)"
out=$(python3 -I - "$REPO" 2>/dev/null <<'EOF'
import sys
from fontTools.ttLib import TTFont
from fontTools.pens.boundsPen import BoundsPen
f = TTFont(sys.argv[1] + "/configs/home/.local/share/fonts/SumiBar.ttf")
gs = f.getGlyphSet()
for cp, n in sorted(f.getBestCmap().items()):
    if cp < 0xF0000 or n.startswith("i_vol_"):
        continue
    b = BoundsPen(gs)
    gs[n].draw(b)
    if b.bounds and (b.bounds[0] != 0 or f["hmtx"][n][0] != b.bounds[2]):
        print(f"{n}: advance {f['hmtx'][n][0]}, its ink {b.bounds[0]}..{b.bounds[2]}")
EOF
)
[[ -z $out ]] && _ok || _no "$out"

done_

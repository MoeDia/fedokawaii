#!/usr/bin/env bash
# tests/static/test_bargaps.sh — the bar's spacing, worked out from the drawings and the style,
# to the pixel (the numbers style.css's header promises, and the bar measures on screen; the design
# of 16 Nov 2026, refined S169):
#   · a sign before a value (icons.sh's ICON_BAR_*): exactly 6 px from it to the value
#   · every module with a sign and a value draws it with ICON_BAR_*, never "icon value"
#   · no module holds a fixed width
#   · the rows: 23 — 6 of air, the capitals' 11, 6 of air; the windows' tops on y 23
#   · across: the first box on x 8, the boxes 16 px apart, the arrow's end on x 1912; a hairline
#     12 px from the ink either side; the keyline the 8 places a pixel round
#   · the face: a capital on the line's rows 0–10, a sign on 1–9, every digit as wide
. "$(dirname "$0")/../lib/harness.sh"

case_ "ICON_BAR_*: each icon's ink from the pen, 6 px from it to the value's"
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
case_ "no module of the bar holds a fixed width"
bad=$(grep -nE 'min-width: *[0-9]+px' "$CSS" | grep -vE 'min-width: *(0|1)px')
[[ -z $bad ]] && _ok || _no "$bad"

case_ "the bar, from the style and the face: 23 rows (6, the capitals' 11, 6), the windows' tops on y 23, the first box on x 8, the boxes 16 apart, the arrow's end on x 1912, a hairline 12 px from the ink either side, the keyline 8 places round"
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
want("the face's line", line, 14)
want("a capital's rows", ink("M")[1::2], (0, 11))
sh = open(root + "/configs/home/.config/fedokawaii/icons.sh").read()
def sign(name):
    m = re.search(rf"^{name}=\$'([^']*)'", sh, re.M)
    return bytes(int(h, 16) for h in m.group(1).split("\\x")[1:]).decode()
want("a sign's rows", ink(sign("ICON_WS_BOX_BAR"))[1::2], (1, 10))
want("a box's width", font.getlength(sign("ICON_WS_BOX_BAR")), 9)
want("the digits' widths", {font.getlength(d) for d in "0123456789"}, {6.0})
top, bottom = px("label", "padding-top"), px("label", "padding-bottom")
want("the air over the capitals", top, 6)
want("the bar's rows", top + line + bottom, 23)
want("waybar's height", conf["height"], 23)
want("the air under the capitals", conf["height"] - top - 11, 6)
want("the windows' tops (the zone and dwl's 8 px gap)", conf["height"] + conf["margin-bottom"] + 8, 23)
want("the first box", px("#custom-tag1", "margin-left"), 8)
want("box to box", 9 + px(".tag", "padding-right"), 16)
want("the arrow's end from the screen's", px("#custom-menu", "margin-right"), 8)
# a hairline before: the last ink ends a pixel before the label (a letter's air); the line, then the ink
x_line = int(rules["#custom-time"]["background-position"].split()[0].removesuffix("px"))
want("ink to a hairline before", 1 + x_line, 12)
want("a hairline before to the ink", px("#custom-time", "padding-left") - x_line - 1, 12)
# after: the 3 px block at the padding's right end, the line its middle column
pr, mr = px("#custom-timer", "padding-right"), px("#custom-timer", "margin-right")
want("ink to a hairline after", 1 + pr - 2, 12)
want("a hairline after to the ink", 1 + mr, 12)
offs = set(re.findall(r"(-?\d+)px (-?\d+)px @bar-key", rules["label"]["text-shadow"]))
want("the keyline's places", offs, {(str(x), str(y)) for x in (-1, 0, 1) for y in (-1, 0, 1)} - {("0", "0")})
print("\n".join(bad))
EOF
)
[[ -z $out ]] && _ok || _no "$out"

done_

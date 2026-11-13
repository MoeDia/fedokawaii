#!/usr/bin/env bash
# tests/static/test_bargaps.sh — the bar's spacing, worked out from the drawings and the style,
# to the pixel (the numbers style.css's header promises, and the bar measures on screen):
#   · an icon before a value (icons.sh's ICON_BAR_*): its ink from the module's edge (no air
#     before it), exactly 10 px from its ink to the value's, whatever the icon's own air
#   · every module with an icon and a value draws it with ICON_BAR_*, never "icon value"
#   · no module holds a fixed width (which would put cloth after the value)
#   · the tiles (紙 kami): each a border-image of its theme's picture (kami-tile, kami-red at
#     the two ends, kami-scroll round the clock) sliced as drawn — §4's frame on 39 rows (the
#     jikusaki bar): air 0–3, the hairline on 4 and 35 (corners left out), the paper 5–34, the
#     shadow 36–37 — the 20-row line on the paper's rows 5–24
#   · 8 px from the paper's edge to the ink both sides inside a tile (each glyph's air
#     counted); 4 px hairline to hairline within a group, 12 between groups, the outer
#     hairlines on x 8 and x 1911
#   · the layout's mark and the window's name one tile; the stamp's seal centred on its
#     numeral; the clock's date and time in one scroll, two spaces apart
# (tools/regress/bar-geometry.sh measures the same on a real bar, headless.)
. "$(dirname "$0")/../lib/harness.sh"

case_ "ICON_BAR_*: each icon's ink from the pen, 10 px from it to the value's"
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
    if x - ink[1] - 1 != g["BAR_GAP"] or g["BAR_GAP"] != 10:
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

case_ "the tiles, from the style and the drawings: 39 rows (the frame of §4), 8 px paper to ink, 4 / 12 px hairline to hairline, the outer hairlines on x 8 and x 1911, the stamp's numeral inside its seal, the clock's words 10 px from its bands"
out=$(python3 -I - "$REPO" 2>&1 <<'EOF'
import re, sys
from PIL import Image, ImageFont, ImageDraw
root = sys.argv[1]
css = re.sub(r"/\*.*?\*/", "", open(root + "/configs/home/.config/waybar/style.css").read(), flags=re.S)
rules = []
for sel, body in re.findall(r"([^{}]+)\{([^}]*)\}", css):
    props = dict((k.strip(), v.strip()) for k, v in (p.split(":", 1) for p in body.split(";") if ":" in p))
    rules.append(([x.strip() for x in sel.split(",")], props))
def px(v): return int(v.strip().rstrip("px"))
def four(v):
    n = [px(x) for x in v.split()]
    return n * 4 if len(n) == 1 else n * 2 if len(n) == 2 else n + [n[1]] if len(n) == 3 else n
def matches(sel, x):
    want = set(re.findall(r"[#.][\w-]+", sel))
    if any(w.startswith("#custom-tag") for w in want): want.add(".tag")
    have = re.findall(r"[#.][\w-]+", x)
    return bool(have) and ":" not in x and set(have) <= want
def box(sel):
    """padding, margin, border-width (top right bottom left) and the rest of one element"""
    b = {"padding": [0] * 4, "margin": [0] * 4, "border-width": [0] * 4}
    other = {}
    for sels, p in rules:
        if not any(matches(sel, x) for x in sels): continue
        for k, v in p.items():
            if k in b: b[k] = four(v)
            elif re.match(r"(padding|margin)-(top|right|bottom|left)$|border-(top|right|bottom|left)-width$", k):
                kind = "border-width" if k.startswith("border") else k.split("-")[0]
                side = next(s_ for s_ in ("top", "right", "bottom", "left") if s_ in k)
                b[kind][("top", "right", "bottom", "left").index(side)] = px(v)
            else: other[k] = v
    return b["padding"], b["margin"], b["border-width"], other
bad = []
def want(what, got, n):
    if got != n: bad.append(f"{what}: {got}, not {n}")
src = open(root + "/tools/build-icons.py").read().split("if __name__")[0]
g = {"__name__": "bi", "__file__": root + "/tools/build-icons.py"}
exec(compile(src, "build-icons", "exec"), g)
ic = {i["name"]: i for i in g["parse"](open(root + "/art/icons.txt").read())}
SUMI = ImageFont.truetype(root + "/configs/home/.local/share/fonts/SumiUI16-Bold.ttf", 16)   # (the bar's words: Bold since sb12)
SUMIR = ImageFont.truetype(root + "/configs/setup/fonts/SumiUI.ttf", 14)                       # (the clock's date and time: the lock's letters, S73)
# what the bar draws of an icon: its 20 px drawing (art/icons-bar.txt, ink from the pen: no air) where
# there is one and the module prints its twin, else the icon with its own air
BAR = {i["name"] for i in g["bar_icons"](g["twins"](g["parse"](open(root + "/art/icons.txt").read())))}
IL = lambda n: 0 if n in BAR else g["left_air"](ic[n]); IR = lambda n: 0 if n in BAR else g["right_air"](ic[n])
PAD, PARTS = 10, 18   # (paper to ink in a tile; the clock's parts apart)
def air(ch, face=None):
    face = face or SUMI
    im = Image.new("L", (64, 28)); ImageDraw.Draw(im).text((8, 0), ch, font=face, fill=255)
    xs = [x for x in range(64) for y in range(28) if im.getpixel((x, y)) > 128]
    return min(xs) - 8, int(face.getlength(ch)) - (max(xs) - 8) - 1
airr = lambda ch: air(ch, SUMIR)
T = root + "/configs/home/.config/fedokawaii/themes/"
cfg = re.sub(r"^\s*//.*$", "", open(root + "/configs/home/.config/waybar/config.jsonc").read(), flags=re.M)
height = int(re.search(r'"height":\s*(\d+)', cfg).group(1)); want("the bar's height (33: 39 until S114.1, too tall)", height, 33)
want("its margin under it (the exclusive zone ends on the lower hairline)", int(re.search(r'"margin-bottom":\s*(-?\d+)', cfg).group(1)), -3)
# the pictures (§4's frame): air on rows 0–3, the hairline on 4 and 29 (its corners left out),
# the paper 5–28, the shadow 30–31 a pixel further right each, a column at the right from row 6
for th in ("dark", "light"):
    for n in ("kami-tile.png", "kami-red.png", "kami-red-lit.png"):
        im = Image.open(T + th + "/" + n).convert("RGBA"); a = lambda x, y: im.getpixel((x, y)); w = im.size[0]
        want(f"{th}/{n}: its height", im.size[1], height)
        hair = a(0, 10)
        if any(a(x, y)[3] for x in range(w) for y in (0, 1, 2, 3, 32)): bad.append(f"{th}/{n}: ink in the air above the hairline or under the shadow")
        if not (a(7, 4) == hair == a(7, 29) == a(w - 2, 10) and not a(0, 4)[3] and not a(w - 2, 4)[3] and not a(0, 29)[3]):
            bad.append(f"{th}/{n}: the hairline not on rows 4 and 29, columns 0 and {w - 2}, its corners left out")
        fill = a(1, 10)
        if not all(a(1, y) == fill for y in range(11, 23)) or any(a(x, y)[3] for x in range(2, w - 2) for y in range(11, 23)):
            bad.append(f"{th}/{n}: more than the paper's one column inside the hairline (the background paints the rest)")
        if not (a(0, 4)[3] == 0 and a(1, 4) == a(w - 3, 4) != hair and a(5, 4)[3] and a(1, 5)[3] and a(5, 5)[3] and a(3, 6)[3] and a(2, 7)[3]):
            bad.append(f"{th}/{n}: the brass fitting (6 px) not in the corner")
        s1, s2 = a(1, 30), a(2, 31)
        if not (s1[3] and s2[3] and not a(1, 31)[3] and a(w - 2, 30) == s1 and not a(w - 1, 30)[3] and a(w - 1, 31) == s2
                and a(w - 1, 6) == s2 and not a(w - 1, 5)[3]):
            bad.append(f"{th}/{n}: not §4's shadow (two rows, the second a pixel further right; the column from the hairline's second row)")
    seal = Image.open(T + th + "/kami-seal.png").convert("RGBA")
    want(f"{th}/kami-seal.png: its size", seal.size, (20, 20))
    thump = Image.open(T + th + "/kami-seal-thump.png").convert("RGBA")
    want(f"{th}/kami-seal-thump.png: a pixel larger all round", thump.size, (22, 22))
    lit = Image.open(T + th + "/kami-red-lit.png").convert("RGBA").getpixel((1, 10))   # (accent_hi: the lit tile's fill)
    want(f"{th}/kami-seal-thump.png: one ink, the lit vermilion", sorted(c for _, c in thump.getcolors() if c[3]), [lit])
    for old in ("kami-seal-narrow.png", "washi.png", "hems.png", "seam.png", "cell-bare-36.png", "clock.png", "stitch.png", "hem.png"):
        if __import__("os").path.exists(T + th + "/" + old): bad.append(f"{th}/{old}: still there")
    sc = Image.open(T + th + "/kami-scroll.png").convert("RGBA")
    want(f"{th}/kami-scroll.png: its height", sc.size[1], height)
tiles = ["#focused"] + [f"#custom-tag{k}" for k in range(1, 10)] + \
        ["#custom-nowplaying", "#custom-timer", "#custom-record", "#custom-mode", "#custom-drives", "#custom-downloads",
         "#custom-kb", "#custom-mem", "#custom-volume", "#custom-weather"]
for sel in tiles:
    p_, m_, b_, o = box(sel)
    kind = "kami-tile.png"
    bi = o.get("border-image", "")
    if kind not in bi or not bi.split(")")[1].strip().startswith("10 7 9 6 / 10px 7px 9px 6px"): bad.append(f"{sel}: border-image {bi}")
    want(f"{sel}: its border (the air, the hairline, the shadow)", b_, [5, 2, 4, 2])
    inner = sel == "#focused"
    # (what plays, whatever face draws it: a height, not padding round a line a fallback face makes taller)
    if sel == "#custom-nowplaying": want(f"{sel}: the line's 20 rows on the paper's middle", (p_[0], p_[2], box(sel)[3].get("min-height")), (2, 2, "20px"))
    elif not inner: want(f"{sel}: the 20-row line on the paper's middle (2 rows above and below)", (p_[0], p_[2]), (2, 2))
want("#custom-layout (inside one tile): its line", (box("#custom-layout")[0][0], box("#custom-layout")[0][2]), (2, 2))
want("#custom-title (inside one tile): its line's 20 rows", (box("#custom-title")[0][0], box("#custom-title")[0][2], box("#custom-title")[3].get("min-height")), (2, 2, "20px"))
for sel in ("#custom-layout", "#custom-title"):
    want(f"{sel} (inside one tile): no frame of its own", box(sel)[2], [0, 0, 0, 0])
# 8 px from the paper's edge to the ink: the paper's first column is in the picture (the left
# slice: the hairline and one column), so the padding is 7 less the first glyph's air; on the
# right the padding is 8 less the last glyph's air (the right slice: the hairline, the shadow)
L = lambda s, ink: 1 + box(s)[0][3] + ink
R = lambda s, ink: ink + box(s)[0][1]
for sel, l, r in (("#custom-tag1", IL("ws-1"), IR("ws-1")), ("#custom-tag3", IL("ws-3"), IR("ws-3")),
                  ("#custom-volume", 0, air("%")[1]), ("#custom-mem", 0, air("G")[1]),
                  ("#custom-kb.l0.r1", air("u")[0], air("s")[1]), ("#custom-kb.l0.r1", air("U")[0], air("S")[1]),   # (us, and US with Caps Lock:
                  ("#custom-kb.l0.r1", air("a")[0], air("r")[1]), ("#custom-kb.l2.r1", air("i")[0], air("r")[1]),  #  their air, width.sh's classes)
                  ("#custom-timer", 0, air("5")[1]), ("#custom-mode", 0, 0)):
    want(f"{sel}: the paper → its ink", L(sel, l), PAD)
    want(f"{sel}: its ink → the paper", R(sel, r), PAD)
# the weather (S91.4): its sky a glyph of Sumi Icons Bar, ink from the pen, 10 px from the paper's edge;
# the temperature 10 px after it (kawa-weather's gap: test_weather), 10 to the paper's end
want("#custom-weather: the paper → its sky", L("#custom-weather", 0), PAD)
want("#custom-weather: its ink → the paper", R("#custom-weather", air("°")[1]), PAD)
want("#custom-weather: no picture of its own", re.findall(r"sky-[a-z-]+\.png", css), [])
# the layout's mark and the window's name in one tile: the mark 8 from the paper, the name 8
# after the mark (less its first letter's air: the classes l1–l3), 8 to the paper's end
want("#custom-layout: the paper → the mark", 1 + box("#custom-layout")[0][3] + IL("spiral"), PAD)
want("#custom-layout.alone: the mark → the paper", IR("spiral") + box("#custom-layout.alone")[0][1], PAD)
want("the mark → the name", IR("spiral") + box("#custom-layout")[0][1] + box("#custom-title")[0][3], PAD)
for n in (1, 2, 3):
    want(f"#custom-title.l{n}: the mark → its ink", IR("spiral") + box("#custom-layout")[0][1] + box(f"#custom-title.l{n}")[0][3] + n, PAD)
    want(f"#custom-title.r{n}: its ink → the paper", n + box(f"#custom-title.r{n}")[0][1], PAD)
# the stamp: its seal 26 px laid 4 2 into the padding box — centred on the numeral's 16 × 16
# (the numeral 10 px into the paper: the padding box starts one column in), on the paper's
# middle (2 rows above and below it)
p_ = box("#custom-tag1")[0]
sp = box(".tag.selected")[3].get("background-position", "").split(",")[0].split()
sx, sy = px(sp[0]), px(sp[1])
want("the seal across: centred on the numeral (its 20 px: 10 to its middle)", (1 + sx) + 10, 1 + p_[3] + IL("ws-1") + 8)
want("the seal down: rows 7–26 (2 of paper above and below it)", 5 + sy, 7)
# its thump as it lands (§11 the stamp): 22 px laid a pixel up and left — the same middle, rows 6–27
kf = re.search(r"@keyframes kawa-stamp \{\s*from\s+\{([^}]*)\}\s*to\s+\{([^}]*)\}", css)
fr = kf and re.search(r"background-position: *([0-9]+)px ([0-9]+)px", kf.group(1))
want("the thump: kami-seal-thump.png, a pixel up and left of the seal", bool(kf) and "kami-seal-thump.png" in kf.group(1)
     and (px(fr.group(1) + "px"), px(fr.group(2) + "px")) == (sx - 1, sy - 1) and "kami-seal.png" in kf.group(2), True)
want("the thump held 60 ms, then the seal (GTK 3's steps(1, start): two frames, nothing between)",
     box(".tag.selected")[3].get("animation"), "kawa-stamp 60ms steps(1, start)")
# hairline to hairline: a tile's box ends with the shadow's column, so the margin is the gap less 1
gap = lambda s: 1 + box(s)[1][3]
for sel in [f"#custom-tag{k}" for k in range(2, 10)] + ["#custom-timer", "#custom-volume", "#custom-weather"]:
    want(f"→ {sel} (within a group)", gap(sel), 4)
want("→ #focused (between groups)", gap("#focused"), 12)
# quick settings (S109.3b): the lantern hanging free, no tile — lantern.png, 12 frames of 28 × 36 (the
# lantern 24 wide, 2 px either side for its sway); at rest 11 px after the weather's tile (its shadow's
# column the box's last), 10 px from the screen's right edge
o = box("#custom-menu")[3]
want("#custom-menu: no tile (no border), the frame's width its padding", (box("#custom-menu")[2], box("#custom-menu")[0], "kami-" in o.get("border-image", "")), ([0, 0, 0, 0], [0, 0, 0, 30], False))
want("#custom-menu: its first frame, 0 0, the strip's size, once", o.get("background"), 'url("../fedokawaii/current/lantern.png") 0 0 / 360px 33px no-repeat')
want("the weather's tile → the lantern at rest (11 px)", box("#custom-menu")[1][3] + 3, 11)
want("the lantern at rest → the screen's right edge (10 px: x 1909 its last)", box("#custom-menu")[1][1] + 3, 10)
for i in range(1, 12):
    want(f"#custom-menu.f{i}: its frame", box(f"#custom-menu.f{i}")[3].get("background-position"), f"-{30 * i}px 0")
want("lit: lantern-lit.png", box("#custom-menu:hover, #custom-menu.active")[3].get("background-image"), 'url("../fedokawaii/current/lantern-lit.png")')
SWAY = (0, 1, 2, 2, 2, 1, 0, -1, -2, -2, -2, -1)
for th in ("dark", "light"):
    for n in ("lantern.png", "lantern-lit.png"):
        im = Image.open(T + th + "/" + n).convert("RGBA")
        # (S123.2: the lantern hangs on the wallpaper, any wallpaper: its outermost ring is a keyline in the
        # theme's ground, the outline inside it 9:1 or more against it — so whatever lies behind, one of the
        # two stands 3:1 or more against it. Held on every frame (rows 0–34: under row 35 is the bar's
        # edge, no room for a keyline); the cord's stripes and the caps, small parts in red and gold, 3:1)
        def _l(c):
            f = lambda v: v / 255 / 12.92 if v / 255 <= 0.03928 else ((v / 255 + 0.055) / 1.055) ** 2.4
            return 0.2126 * f(c[0]) + 0.7152 * f(c[1]) + 0.0722 * f(c[2])
        def _cr(a_, b_): return (max(_l(a_), _l(b_)) + 0.05) / (min(_l(a_), _l(b_)) + 0.05)
        W_ = im.size[0] // 12; weak = 0; ring = set()
        line = {"dark": (0xfb, 0xe6, 0xa0) if "lit" in n else (0xe2, 0xb5, 0x40), "light": (0x12, 0x26, 0x25)}[th]
        for f_ in range(12):
            def at(x, y): return im.getpixel((x, y)) if f_ * W_ <= x < (f_ + 1) * W_ and 0 <= y < im.size[1] else (0, 0, 0, 0)
            for y in range(im.size[1] - 1):
                for x in range(f_ * W_, (f_ + 1) * W_):
                    c = at(x, y)
                    near = [at(x + dx, y + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)) if 0 <= y + dy <= im.size[1] - 2]   # (the screen's top edge and the bar's last row: nothing beyond)
                    if not c[3] or all(q[3] for q in near): continue          # (clear, or inside)
                    ring.add(c[:3])                                           # (an outermost pixel: the keyline's)
                    inks = [q for q in near if q[3] and q[:3] != c[:3]]       # (what it runs along)
                    if not inks or any(_cr(c, q) < (9 if q[:3] == line else 3) for q in inks): weak += 1
        want(f"{th}/{n}: a keyline round every frame, one colour, the outline inside it 9:1 against it (cord and caps 3:1)", (weak, len(ring)), (0, 1))
        want(f"{th}/{n}: 12 frames of 30 × 33", im.size, (360, 33))
        for f_, d in enumerate(SWAY):
            cols = [x for x in range(30) for y in range(9, 33) if im.getpixel((f_ * 30 + x, y))[3]]
            rows = [y for y in range(33) for x in range(30) if im.getpixel((f_ * 30 + x, y))[3]]
            want(f"{th}/{n} f{f_}: the lantern on columns {3 + d}–{26 + d} inside its keyline ({2 + d}–{27 + d}), rows 0–32 (its cord from the top)", (min(cols), max(cols), min(rows), max(rows)), (2 + d, 27 + d, 0, 32))
            want(f"{th}/{n} f{f_}: the cord's knot over the lantern at rest, a keyline either side", [x for x in range(30) if im.getpixel((f_ * 30 + x, 0))[3]], [13, 14, 15, 16])
# the launcher (S109.3a): the hanging scroll standing free, no tile — kakejiku.png (28 × 33: 14 × 16 at
# 2× under one row of keyline) on x 10–37, the scroll on the bar's rows 4–35 (the tiles' hairline to
# hairline), 8 px before the first tile
o = box("#custom-launcher")[3]
want("#custom-launcher: no tile (no border), the picture's width its padding", (box("#custom-launcher")[2], box("#custom-launcher")[0], "kami-" in o.get("border-image", "")), ([0, 0, 0, 0], [0, 0, 0, 28], False))
want("#custom-launcher: its picture at rest, 0 0 (its keyline's row, then the scroll on rows 1–32: hanging from the top edge), its size, once", o.get("background"), 'url("../fedokawaii/current/kakejiku.png") 0 0 / 28px 33px no-repeat')
want("the screen's left edge → the scroll (x 10)", box("#custom-launcher")[1][3], 10)
want("the scroll → the first tile's hairline (8 px: x 46)", box("#custom-launcher")[1][3] + box("#custom-launcher")[0][3] + box("#custom-tag1")[1][3], 46)
want("lit: kakejiku-lit.png", box("#custom-launcher:hover, #custom-launcher.active")[3].get("background-image"), 'url("../fedokawaii/current/kakejiku-lit.png")')
for th in ("dark", "light"):
    for n in ("kakejiku.png", "kakejiku-lit.png"):
        im = Image.open(T + th + "/" + n).convert("RGBA")
        want(f"{th}/{n}: 28 × 33", im.size, (28, 33))
        # (S123.2, as the lantern: a keyline round it — but under its last row, the bar's edge —, the frame
        # inside it 9:1 or more against it at rest, 4.5:1 lit; the rods' ends and the feet, small parts, 3:1)
        frame = {("dark", False): (0xca, 0xb5, 0x96), ("dark", True): (0xe2, 0xb5, 0x40), ("light", False): (0x12, 0x26, 0x25), ("light", True): (0xa8, 0x42, 0x22)}[th, "lit" in n]
        def at(x, y): return im.getpixel((x, y)) if 0 <= x < im.size[0] and 0 <= y < im.size[1] else (0, 0, 0, 0)
        weak = 0; ring = set()
        for y in range(32):
            for x in range(28):
                c = at(x, y)
                near = [at(x + dx, y + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)) if y + dy <= 31]
                if not c[3] or all(q[3] for q in near): continue
                ring.add(c[:3])
                inks = [q for q in near if q[3] and q[:3] != c[:3]]
                if not inks or any(_cr(c, q) < ((4.5 if "lit" in n else 9) if q[:3] == frame else 3) for q in inks): weak += 1
        want(f"{th}/{n}: a keyline round it, one colour, the frame inside it 9:1 against it (lit 4.5:1)", (weak, len(ring)), (0, 1))
        want(f"{th}/{n}: lit without teal", [c for c in {im.getpixel((x, y))[:3] for x in range(im.size[0]) for y in range(im.size[1]) if im.getpixel((x, y))[3]} if c[1] > c[0] + 20 and c[2] > c[0] + 20], [])
# the clock: the scroll sliced 5 22 4 22 (the rod and its brocade band each side, the finials
# above and below) round the date and the time (S109.3c, no day's kanji)
o = box("#when")[3]
if "kami-scroll.png" not in o.get("border-image", "") or "5 22 4 22" not in o.get("border-image", ""): bad.append(f"#when: {o.get('border-image')}")
want("#when's border", box("#when")[2], [5, 22, 4, 22])
# "Thu 12 Nov  12:35:48 PM" (S109.3c): the bar's words (Sumi UI 16 Regular, the style's default: no font of
# their own), on the 20-row line (2 rows of paper above and below); the date and the time two spaces apart,
# the ink 10 px from either band — so the words sit on the scroll's middle, whatever the day or hour's air
want("the date and the time in the bar's words (no face of their own)", [k for s_ in ("#custom-date", "#custom-time") for k in ("font-family", "font-size", "font-weight") if k in box(s_)[3]], [])
want("…on the 20-row line, the module 24 rows", [(box(s_)[0][0], box(s_)[0][2]) for s_ in ("#custom-date", "#custom-time")], [(2, 2)] * 2)
want("two spaces between the date and the time", box("#custom-date")[0][1] + box("#custom-time")[0][3], 2 * int(SUMI.getlength(" ")))
for d in "MTWFS":
    want(f"the left band → {d}'s ink", box("#when")[0][3] + box("#custom-date")[0][3] + air(d)[0], PAD)
want("the time's ink → the right band", air("M")[1] + box("#custom-time")[0][1] + box("#when")[0][1], PAD)
want("the blinking colon's space as wide as the colon", int(SUMI.getlength(" ")), int(SUMI.getlength(":")))
want("…and every figure as wide (the time the same width each second)", {int(SUMI.getlength(c)) for c in "0123456789: "}, {8})
# the wings (while music plays): 18 px to the date and from the time, their columns' air counted
want("the left wing → the date", IR("eq-0") + box("#custom-wing-left")[0][1] + box("#custom-date")[0][3] + air("T")[0], PARTS)
want("the time → the right wing", air("M")[1] + box("#custom-wing-right")[0][3] + IL("eq-0"), PARTS)
want("the left band → the left wing's ink", box("#when")[0][3] + box("#custom-wing-left")[1][3] + IL("eq-0"), PAD)
want("the right wing's ink → the right band", IR("eq-0") + box("#custom-wing-right")[1][1] + box("#when")[0][1], PAD)
print("\n".join(bad))
EOF
)
[[ -z $out ]] && _ok || _no "$out"

done_

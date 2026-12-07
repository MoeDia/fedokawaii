#!/usr/bin/env bash
# tests/static/test_instances.sh — S220.3 (row cp3): tools/instances.py finds every key on the gallery's shots and
# judges each against its spec. Here on a picture drawn to known keys in the dark theme's inks: a panel key and a
# chord of two (2 px apart: two keys, not one), a panel key a letter's tail runs through, a text screen's key whose
# frame breaks where its glyphs meet (F6, S220), the typing lesson's cap (O151: drawn 2 x 2, through the glass a value
# off) and one with a corner cell drawn.
. "$(dirname "$0")/../lib/harness.sh"
d=$(mktemp -d); trap 'rm -rf "$d"' EXIT
tool="$REPO/tools/instances.py"

python3 -B - "$d" "$REPO" <<'TI_PY'
import pathlib, re, sys
from PIL import Image, ImageDraw
d, repo = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
c = dict(re.findall(r"^(\w+)=([0-9a-f]{6})", (repo / "configs/home/.config/fedokawaii/themes/dark/panel.conf").read_text(), re.M))
rgb = lambda k: tuple(int(c[k][i:i + 2], 16) for i in (0, 2, 4))
im = Image.new("RGB", (400, 200), rgb("ground")); g = ImageDraw.Draw(im)
def panel_key(x, y, w):         # a 1 px edge2 frame, corners left out, key paper, the lip under it: 17 rows
    g.rectangle((x, y, x + w - 1, y + 15), fill=rgb("key"), outline=rgb("edge2"))
    g.line((x + 1, y + 16, x + w - 2, y + 16), fill=rgb("edge2"))
    for p in ((x, y), (x + w - 1, y), (x, y + 15), (x + w - 1, y + 15)):
        im.putpixel(p, rgb("ground"))
    g.rectangle((x + 4, y + 5, x + w - 5, y + 10), outline=rgb("muted"))
panel_key(20, 20, 30)
panel_key(70, 20, 14); panel_key(86, 20, 14)                 # a chord: 2 px apart
panel_key(120, 20, 14); g.line((126, 30, 126, 35), fill=rgb("muted"))   # a q's tail through the bottom line
# a text key: 18 rows, the frame and a second foot row in muted, broken a pixel at x 210 where a glyph meets the cap
x, y, w = 200, 60, 40
g.line((x + 1, y, x + w - 2, y), fill=rgb("muted")); g.line((x, y + 1, x, y + 15), fill=rgb("muted"))
g.line((x + w - 1, y + 1, x + w - 1, y + 15), fill=rgb("muted"))
g.line((x + 1, y + 16, x + w - 2, y + 16), fill=rgb("muted")); g.line((x + 1, y + 17, x + w - 2, y + 17), fill=rgb("muted"))
for r in (y, y + 16, y + 17):
    im.putpixel((210, r), rgb("ground"))
# the typing lesson's key-cap (kawatype/art.py Fingers._cap) at x 2: 18 x 19 cells, an edge frame (corners left out),
# key paper, an edge2 lip inset a cell; every ink a value off (the terminal's glass); and one with its top-left cell drawn
off = lambda k: tuple(min(v + 1, 255) for v in rgb(k))
def typing_cap(x, y, w, corner=False):
    for cy in range(19):
        for cx in range(w):
            ink = None
            if cy < 18:
                ink = "edge" if cx in (0, w - 1) or cy in (0, 17) else "key"
                if cx in (0, w - 1) and cy in (0, 17) and not (corner and cx == 0 and cy == 0):
                    ink = None
            elif 0 < cx < w - 1:
                ink = "edge2"
            if ink:
                g.rectangle((x + 2 * cx, y + 2 * cy, x + 2 * cx + 1, y + 2 * cy + 1), fill=off(ink))
typing_cap(20, 100, 18)
typing_cap(80, 100, 18, corner=True)
(d / "dark/apps").mkdir(parents=True); (d / "light/apps").mkdir(parents=True)
im.save(d / "dark/apps/keys.png")
TI_PY

case_ "every key found: three panel keys and a chord of two, one text key, two typing caps"
out=$(python3 -B "$tool" "$d" keycap --out "$d/out"); r=$?
eq "$r" 1
has "$out" "keycap: 7 keys on 1 shots, 3 off spec"
eq "$(awk -F'\t' '$7=="panel"' "$d/out/keycap.tsv" | wc -l)" 4
eq "$(awk -F'\t' '$7=="text"' "$d/out/keycap.tsv" | wc -l)" 1

case_ "the keys to spec pass; the chord's two keys stand 2 px apart, each its own"
t=$(cat "$d/out/keycap.tsv")
has "$t" $'dark\tapps/keys\t20\t20\t30\t17\tpanel\tok'
has "$t" $'dark\tapps/keys\t70\t20\t14\t17\tpanel\tok'
has "$t" $'dark\tapps/keys\t86\t20\t14\t17\tpanel\tok'

case_ "a letter's tail through a panel key's frame, and a text key broken at its glyphs' join: each said with its place"
has "$t" $'dark\tapps/keys\t120\t20\t14\t17\tpanel\tfoot row 15 broken at x 126'
has "$t" $'dark\tapps/keys\t200\t60\t40\t18\ttext\ttop line broken at x 210'
has "$t" "foot row 17 broken at x 210"
[[ -s $d/out/keycap.png ]] && _ok || _no "no sheet"

case_ "the typing lesson's cap (O151): found through the glass, 2 x 2, 36 x 38 to spec; a corner cell drawn said"
has "$t" $'dark\tapps/keys\t20\t100\t36\t38\ttyping\tok'
has "$t" $'dark\tapps/keys\t80\t100\t36\t38\ttyping\tcorner tl drawn'

case_ "separators (S220: every line between things): a heading's waku (stops, studs every 17, its own mirror), a plain edge2 rule, one broken a pixel, a dashed track; a frame's edge running into its kanagu and a key's top line are not separators"
python3 -B - "$d" "$REPO" <<'TS_PY'
import pathlib, re, sys
from PIL import Image, ImageDraw
d, repo = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
c = dict(re.findall(r"^(\w+)=([0-9a-f]{6})", (repo / "configs/home/.config/fedokawaii/themes/dark/panel.conf").read_text(), re.M))
rgb = lambda k: tuple(int(c[k][i:i + 2], 16) for i in (0, 2, 4))
im = Image.new("RGB", (600, 300), rgb("ground")); g = ImageDraw.Draw(im)
def waku(s0, n, y):             # stops at s0 and s0 + 26 + 17 (n - 1), the rail between, n studs 17 apart, 13 from each stop
    s1 = s0 + 26 + 17 * (n - 1)
    g.line((s0 + 1, y, s1 - 1, y), fill=rgb("edge2"))
    for x in (s0, s1):
        im.putpixel((x, y - 1), rgb("kanagu_hi")); im.putpixel((x, y), rgb("kanagu")); im.putpixel((x, y + 1), rgb("kanagu_lo"))
    for k in range(n):
        cx = s0 + 13 + 17 * k
        im.putpixel((cx, y - 1), rgb("kanagu_hi")); im.putpixel((cx - 1, y), rgb("kanagu_hi")); im.putpixel((cx, y), rgb("kanagu"))
        im.putpixel((cx + 1, y), rgb("kanagu_lo")); im.putpixel((cx, y + 1), rgb("kanagu_lo"))
waku(20, 7, 30)                                               # (stops on x 20 and 148, studs on 33 … 135)
waku(20, 7, 60); im.putpixel((95, 60), rgb("ground"))         # (the same, a pixel of its rail missing)
g.line((20, 100, 300, 100), fill=rgb("edge2"))                # a plain rule
g.line((20, 130, 300, 130), fill=rgb("edge2")); im.putpixel((150, 130), rgb("ground"))   # broken at x 150
for x in range(20, 300, 10):                                  # a dashed track: 8 on, 2 off
    g.line((x, 160, x + 7, 160), fill=rgb("edge"))
# a frame's top edge running into its kanagu: no separator
g.line((340, 200, 560, 200), fill=rgb("edge2")); g.rectangle((328, 199, 339, 201), fill=rgb("kanagu"))
# a key's top line (the keycap finder's box)
g.rectangle((350, 240, 420, 255), fill=rgb("key"), outline=rgb("edge2")); g.line((351, 256, 419, 256), fill=rgb("edge2"))
for p in ((350, 240), (420, 240), (350, 255), (420, 255)):
    im.putpixel(p, rgb("ground"))
(d / "sep/dark/menus").mkdir(parents=True); (d / "sep/light/menus").mkdir(parents=True)
im.save(d / "sep/dark/menus/lines.png")
TS_PY
out=$(python3 -B "$tool" "$d/sep" separator --out "$d/sepout"); r=$?
eq "$r" 1
has "$out" "separator: 5 lines on 1 shots, 2 off spec"
t=$(cat "$d/sepout/separator.tsv")
has "$t" $'dark\tmenus/lines\t21\t30\t127\tedge2\twaku\tok'
has "$t" $'dark\tmenus/lines\t20\t100\t281\tedge2\trule\tok'
has "$t" $'dark\tmenus/lines\t20\t130\t281\tedge2\trule\tbroken at x 150'
has "$t" $'\tedge\tdashed\tok'
has "$(grep $'\t60\t' <<<"$t")" "broken at x 95"
lacks "$t" $'\t200\t' "a frame's edge running into its kanagu taken for a separator"
lacks "$t" $'\t240\t' "a key's top line taken for a separator"

case_ "gold corners (cp1): a floating frame's four kanagu, each read in its own mirror, one a pixel off its art; a frame's four stairs at 2,2 (S221), one misshapen, one a pixel too far in; a yellow fill is no stair"
python3 -B - "$d" "$REPO" <<'TC_PY'
import pathlib, re, sys
from PIL import Image, ImageDraw
d, repo = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
sys.path.insert(0, str(repo / "tools")); import instances as I
th = repo / "configs/home/.config/fedokawaii/themes/dark"
c = dict(re.findall(r"^(\w+)=([0-9a-f]{6})", (th / "panel.conf").read_text(), re.M))
rgb = lambda k: tuple(int(c[k][i:i + 2], 16) for i in (0, 2, 4))
st = I.stair_ink("dark")
im = Image.new("RGB", (600, 300), rgb("ground")); g = ImageDraw.Draw(im)
# a floating frame: the hairline 40,40 - 239,139, its four kanagu from the art (KANAGU), the top right's rivet a pixel short
g.rectangle((40, 40, 239, 139), fill=rgb("surface"), outline=rgb("hair"))
for nm, (cx, cy) in {"tl": (40, 40), "tr": (239, 40), "bl": (40, 139), "br": (239, 139)}.items():
    dx, dy = I.MIRRORS[nm]
    for j, row in enumerate(I.KANAGU):
        for i, ch in enumerate(row):
            if ch != "·" and not (nm == "tr" and (i, j) == (4, 4)):
                im.putpixel((cx + dx * i, cy + dy * j), rgb(I.KANAGU_INK[ch]))
    im.putpixel((cx, cy), rgb("ground"))
# a tiled frame: the hairline 300,40 - 559,239, corners drawn, its four stairs at 2,2; the bottom left's misshapen
# (its row of 3 made 4), the bottom right's a pixel further in (3,3)
g.rectangle((300, 40, 559, 239), fill=rgb("ground"), outline=rgb("edge2"))
for nm, (cx, cy) in {"tl": (300, 40), "tr": (559, 40), "bl": (300, 239), "br": (559, 239)}.items():
    dx, dy = I.MIRRORS[nm]
    o = 3 if nm == "br" else 2
    for j, n in enumerate((4, 4 if nm == "bl" else 3, 2, 1)):
        for i in range(n):
            im.putpixel((cx + dx * (o + i), cy + dy * (o + j)), st)
g.rectangle((400, 100, 430, 130), fill=st)                    # a yellow fill: no stair
(d / "cor/dark/menus").mkdir(parents=True); (d / "cor/light/menus").mkdir(parents=True)
im.save(d / "cor/dark/menus/corners.png")
TC_PY
out=$(python3 -B "$tool" "$d/cor" corner --out "$d/corout"); r=$?
eq "$r" 1
has "$out" "corner: 4 kanagu, 4 stairs on 1 shots, 3 off spec"
t=$(cat "$d/corout/corner.tsv")
has "$t" $'dark\tmenus/corners\t40\t40\tkanagu\ttl\tok'
has "$t" $'dark\tmenus/corners\t239\t139\tkanagu\tbr\tok'
has "$t" $'dark\tmenus/corners\t239\t40\tkanagu\ttr\t1 px off the art, the first at 4,4'
has "$t" $'dark\tmenus/corners\t300\t40\tstair\ttl\tok'
has "$t" $'dark\tmenus/corners\t559\t40\tstair\ttr\tok'
has "$t" $'dark\tmenus/corners\t300\t239\tstair\tbl\t1 px off the 4 3 2 1, the first at 3,1'
has "$t" $'dark\tmenus/corners\t559\t239\tstair\tbr\t3,3 from its frame\'s corner (spec 2,2); '
has "$(grep $'\t559\t239\t' <<<"$t")" "px off the 4 3 2 1, the first at 0,0"
lacks "$t" $'\t400\t100\t' "a yellow fill taken for a stair"
[[ -s $d/corout/corner.png ]] && _ok || _no "no sheet"

done_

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

case_ "separators (S220: every line between things): a heading's waku (stops, studs every 17, its own mirror), a plain edge2 rule, one broken a pixel, a dashed track; a line in two inks (btop's divider before cp4); a frame's edge running into its kanagu, a key's top line and a row of a picture are not separators"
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
# btop's divider before row cp4: a box's side in edge2, the divider's junction cell 6 px of edge2, then edge
g.line((340, 100, 340, 140), fill=rgb("edge2")); g.line((341, 120, 346, 120), fill=rgb("edge2")); g.line((347, 120, 560, 120), fill=rgb("edge"))
# a picture (a wallpaper's thumbnail): a row of it in edge2 by chance, its neighbours many colours: no separator
for y in range(270, 290):
    for x in range(400, 480):
        im.putpixel((x, y), (40 + (x * 7 + y * 13) % 120, 30 + (x * 3 + y * 5) % 100, 20 + (x + y * 11) % 90))
g.line((400, 280, 479, 280), fill=rgb("edge2"))
(d / "sep/dark/menus").mkdir(parents=True); (d / "sep/light/menus").mkdir(parents=True)
im.save(d / "sep/dark/menus/lines.png")
TS_PY
out=$(python3 -B "$tool" "$d/sep" separator --out "$d/sepout"); r=$?
eq "$r" 1
has "$out" "separator: 7 lines on 1 shots, 3 off spec"
t=$(cat "$d/sepout/separator.tsv")
has "$t" $'dark\tmenus/lines\t21\t30\t127\tedge2\twaku\tok'
has "$t" $'dark\tmenus/lines\t20\t100\t281\tedge2\trule\tok'
has "$t" $'dark\tmenus/lines\t20\t130\t281\tedge2\trule\tbroken at x 150'
has "$t" $'\tedge\tdashed\tok'
has "$(grep $'\t60\t' <<<"$t")" "broken at x 95"
lacks "$t" $'\t200\t' "a frame's edge running into its kanagu taken for a separator"
lacks "$t" $'\t240\t' "a key's top line taken for a separator"
lacks "$t" $'\t280\t' "a picture's row taken for a separator"
has "$t" $'dark\tmenus/lines\t347\t120\t214\tedge\trule\tone line in two inks: `edge2` at its start'

case_ "separators, the blind spots cp4's reviewer named: a divider joined to its box's sides (├ ┤) is judged as a rule (a box's own edges as a box); a 16 px stub off a junction is seen, and one in two inks said; a dotted rule (1 px every 2) is one, a dot missing said; the same line in another ink role in the other mood said"
python3 -B - "$d" "$REPO" <<'TS_PY'
import pathlib, re, sys
from PIL import Image, ImageDraw
d, repo = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
for t in ("dark", "light"):
    c = dict(re.findall(r"^(\w+)=([0-9a-f]{6})", (repo / f"configs/home/.config/fedokawaii/themes/{t}/panel.conf").read_text(), re.M))
    rgb = lambda k: tuple(int(c[k][i:i + 2], 16) for i in (0, 2, 4))
    im = Image.new("RGB", (600, 400), rgb("ground")); g = ImageDraw.Draw(im)
    g.rectangle((20, 20, 300, 120), outline=rgb("edge2"))         # a box (its own edges: no separator)
    g.line((21, 70, 299, 70), fill=rgb("edge2"))                  # its divider, ├ to ┤
    g.line((340, 20, 340, 120), fill=rgb("edge2"))                # another box's side; stubs off it: ├ 16 px, then a label
    g.line((341, 50, 356, 50), fill=rgb("edge2"))
    g.line((341, 90, 346, 90), fill=rgb("edge2")); g.line((347, 90, 356, 90), fill=rgb("edge"))   # (two inks)
    for x in range(20, 301, 2):                                   # a dotted rule, 1 px every 2
        im.putpixel((x, 160), rgb("edge2"))
    for x in range(20, 301, 2):                                   # one with a dot missing (a caret through it)
        if x != 150:
            im.putpixel((x, 200), rgb("edge2"))
    for y in range(240, 260):                                     # a dither: no dotted rule
        for x in range(20 + y % 2, 300, 2):
            im.putpixel((x, y), rgb("edge2"))
    g.line((20, 300, 300, 300), fill=rgb("edge2" if t == "dark" else "edge"))   # the same rule, edge in the light
    (d / f"sep2/{t}/apps").mkdir(parents=True)
    im.save(d / f"sep2/{t}/apps/boxes.png")
TS_PY
out=$(python3 -B "$tool" "$d/sep2" separator --out "$d/sep2out"); r=$?
eq "$r" 1
t=$(cat "$d/sep2out/separator.tsv")
has "$t" $'dark\tapps/boxes\t20\t70\t281\tedge2\trule\tok' "a divider ├ to ┤ (its junction pixels its own)"
has "$t" $'dark\tapps/boxes\t20\t20\t281\tedge2\tbox\tok' "a box's top edge: a box, judged (cp4's re-review)"
has "$t" $'dark\tapps/boxes\t20\t120\t281\tedge2\tbox\tok' "a box's bottom edge: a box, judged"
has "$t" $'dark\tapps/boxes\t340\t50\t17\tedge2\trule\tok' "a 16 px stub off a junction"
has "$t" $'dark\tapps/boxes\t347\t90\t10\tedge\trule\tone line in two inks: `edge2` at its start'
has "$t" $'dark\tapps/boxes\t20\t160\t281\tedge2\tdotted\tok'
has "$t" $'dark\tapps/boxes\t20\t200\t281\tedge2\tdotted\tbroken at x 150'
lacks "$(grep -E $'\t(24[0-9]|25[0-9])\t' <<<"$t")" "dotted" "a dither taken for a dotted rule"
has "$t" $'dark\tapps/boxes\t20\t300\t281\tedge2\trule\tthe light mood draws it `edge`'
has "$t" $'light\tapps/boxes\t20\t300\t281\tedge\trule\tin `edge`: a rule is `edge2`; the dark mood draws it `edge2`'
has "$t" $'light\tapps/boxes\t20\t70\t281\tedge2\trule\tok' "the same ink in both moods: no finding"

case_ "separators, cp4's re-review: every ink is looked at and each kind's ink judged in its own mood (a box or rail edge2, a rule edge2, or §7's accent read so far, the field's accent_lo: the pairing window's text panes, fetch's rule in the windows' rule, the browser's edge); a TUI box's edges and sides are listed as box and rail; a 3 px frame is said, not dropped as a fill; a rule's ink again between the words past its end (btop's 7.50─GiB) said; a window's frame in dwl's border ink and a panel's with its kanagu stay the frame finder's"
python3 -B - "$d" "$REPO" <<'TS_PY'
import pathlib, re, sys
from PIL import Image, ImageDraw
d, repo = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
th = repo / "configs/home/.config/fedokawaii/themes/dark"
c = dict(re.findall(r"^(\w+)=([0-9a-f]{6})", (th / "panel.conf").read_text(), re.M))
c |= dict(re.findall(r"@define-color (\w+)\s+#([0-9a-f]{6})", (th / "waybar.css").read_text()))
c["border"] = re.search(r"^border ([0-9a-f]{6})", (th / "dwl.colors").read_text(), re.M)[1]
rgb = lambda k: tuple(int(c[k][i:i + 2], 16) for i in (0, 2, 4))
im = Image.new("RGB", (700, 500), rgb("ground")); g = ImageDraw.Draw(im)
g.rectangle((20, 20, 300, 100), outline=rgb("edge2"))            # a TUI box to spec: its edges box, its sides rail
g.rectangle((340, 20, 620, 100), outline=rgb("text"))            # the pairing window's pane: 1 px in `text`
g.rectangle((20, 140, 300, 220), outline=rgb("text_on_select"), width=3)   # its focused pane: a 3 px frame
g.line((340, 160, 479, 160), fill=rgb("rule"))                   # fetch's rule, in the windows' hairline ink
g.line((340, 200, 620, 200), fill=rgb("edge"))                   # the browser's chrome line
g.line((20, 260, 200, 260), fill=rgb("edge2"))                   # a rule, then "7.50 GiB" with the rule in its space
for x0 in (204, 212, 220, 228, 250, 258, 266):                   # (glyphs: 6 px of text ink, 2 of ground, across the row)
    g.rectangle((x0, 254, x0 + 5, 266), fill=rgb("muted"))
g.line((236, 260, 247, 260), fill=rgb("edge2"))
g.rectangle((340, 300, 620, 380), outline=rgb("border"))         # a window's frame (dwl's border ink): the frame finder's
g.line((20, 420, 300, 420), fill=rgb("accent_lo"))               # the field's rule
(d / "sep3/dark/quick").mkdir(parents=True)
im.save(d / "sep3/dark/quick/pairing.png")
TS_PY
out=$(python3 -B "$tool" "$d/sep3" separator --out "$d/sep3out"); r=$?
eq "$r" 1
t=$(cat "$d/sep3out/separator.tsv")
has "$t" $'dark\tquick/pairing\t20\t20\t281\tedge2\tbox\tok' "a TUI box's top edge"
has "$t" $'dark\tquick/pairing\t20\t100\t281\tedge2\tbox\tok' "a TUI box's bottom edge"
has "$t" $'dark\tquick/pairing\t20\t20\t81\tedge2\trail\tok' "a TUI box's left side, a rail"
has "$t" $'dark\tquick/pairing\t300\t20\t81\tedge2\trail\tok' "a TUI box's right side, a rail"
has "$t" $'dark\tquick/pairing\t340\t20\t281\ttext\tbox\tin `text`: a box is `edge2`'
has "$t" $'dark\tquick/pairing\t340\t20\t81\ttext\trail\tin `text`: a rail is `edge2`'
has "$t" $'dark\tquick/pairing\t20\t140\t281\ttext_on_select\tbox\tin `text_on_select`: a box is `edge2`; 3 px thick (spec 1)'
has "$t" $'dark\tquick/pairing\t20\t140\t81\ttext_on_select\trail\tin `text_on_select`: a rail is `edge2`; 3 px thick (spec 1)'
has "$t" $'dark\tquick/pairing\t340\t160\t140\trule\trule\tin `rule`: a rule is `edge2`'
has "$t" $'dark\tquick/pairing\t340\t200\t281\tedge\trule\tin `edge`: a rule is `edge2`'
has "$t" $'dark\tquick/pairing\t20\t260\t181\tedge2\trule\tits ink again between the words past its end: x 236..247'
has "$t" $'dark\tquick/pairing\t20\t420\t281\taccent_lo\trule\tok' "the field's rule"
lacks "$t" $'\t300\t281\t' "a window's frame (dwl's border) taken for a box"
lacks "$t" $'\t340\t300\t' "a window's frame side taken for a rail"
lacks "$(grep -E $'\t1(4[1-9]|5[0-9])\t' <<<"$t")" $'text_on_select' "a 3 px frame's inner rows listed again"

case_ "separators, what is not one when every ink is looked at: a rod's stack of inks, a floating panel's shadow row, the typing lesson's underline under its words, a key's frame drawn 2 px (62 px tall or less), the chess board's frame in hair, a meter's lit part going on in its dashed track, a graph's columns, a picture's frame (design-system §7: a picture in a screen, its outermost pixel a faint hairline), a rounded field's frame 31 px tall (Firefox's url field)"
python3 -B - "$d" "$REPO" <<'TS_PY'
import pathlib, re, sys
from PIL import Image, ImageDraw
d, repo = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
th = repo / "configs/home/.config/fedokawaii/themes/dark"
c = dict(re.findall(r"^(\w+)=([0-9a-f]{6})", (th / "panel.conf").read_text(), re.M))
rgb = lambda k: tuple(int(c[k][i:i + 2], 16) for i in (0, 2, 4))
sh = re.findall(r"^shadow([12]) ([0-9a-f]{8})", (th / "dwl.colors").read_text(), re.M)
im = Image.new("RGB", (900, 600), rgb("ground")); g = ImageDraw.Draw(im)
for y, k in ((20, "rod_hi"), (21, "accent_lo"), (22, "accent_lo"), (23, "accent_lo"), (24, "lo")):   # a rod's stack
    g.line((20, y, 300, y), fill=(0xc3, 0x36, 0x2e) if k == "rod_hi" else rgb(k))
g.rectangle((16, 18, 19, 26), fill=(0x4e, 0x16, 0x13)); g.rectangle((301, 18, 304, 26), fill=(0x4e, 0x16, 0x13))
g.rectangle((340, 20, 620, 60), fill=rgb("surface"))           # a floating panel, its shadow two rows under it
for n, hexa in sh:
    s_, al = [int(hexa[i:i + 2], 16) for i in (0, 2, 4)], int(hexa[6:], 16) / 255
    g.line((344, 60 + int(n), 624, 60 + int(n)), fill=tuple(round(v * al + b * (1 - al)) for v, b in zip(s_, rgb("ground"), strict=True)))
for x0 in range(20, 300, 16):                                  # typed words (a letter a stroke and a slant), their
    g.line((x0, 100, x0, 112), fill=rgb("text")); g.line((x0, 100, x0 + 11, 112), fill=rgb("text"))   # underline 2 px accent
g.rectangle((20, 118, 299, 119), fill=rgb("accent"))
for x0 in (20, 80):                                            # keys of the typing board: 2 px frames 34 tall
    g.rectangle((x0, 160, x0 + 50, 194), outline=rgb("edge2"), width=2)
g.rectangle((340, 120, 800, 400), outline=(128, 115, 91))      # the chess board's frame in dark hair
g.rectangle((20, 240, 160, 242), fill=rgb("asagi"))            # a meter: its lit part, then its dashed track
for x in range(162, 300, 6):
    g.line((x, 241, x + 3, 241), fill=rgb("edge2"))
for x in range(20, 300, 6):                                    # a graph: its dashed key row, a column of 9 every 10 px
    g.line((x, 300, x + 3, 300), fill=rgb("key"))
for x in range(20, 300, 10):
    g.line((x, 300, x, 308), fill=rgb("key"))
g.rectangle((20, 400, 300, 560), outline=rgb("faint"))         # a picture's frame (Super+W's preview), the picture in it
for y in range(401, 560):
    for x in range(21, 300):
        im.putpixel((x, y), (40 + (x * 7 + y * 13) % 120, 30 + (x * 3 + y * 5) % 100, 20 + (x + y * 11) % 90))
for y0, n, col in ((570, 4, (0x7f, 0x26, 0x22)), (574, 2, (0x74, 0x29, 0x24)), (576, 2, (0x4a, 0x17, 0x13))):
    g.rectangle((20, y0, 600, y0 + n - 1), fill=col)            # the lock's rod unrolling: bands of 2 and 4 rows
g.rectangle((420, 440, 800, 470), fill=rgb("surface"))         # a rounded field (Firefox's url field): edge, its corners
g.line((426, 440, 794, 440), fill=rgb("edge")); g.line((426, 471, 794, 471), fill=rgb("edge"))   # stepping in 9 px, as
for x, dx in ((426, -1), (794, 1)):                                                                 # Firefox 160 draws it
    for k, yy in ((5, 1), (7, 2), (8, 3), (9, 4)):
        for y0, sy in ((440, 1), (471, -1)):
            im.putpixel((x + dx * k, y0 + sy * yy), rgb("edge"))
g.line((417, 445, 417, 466), fill=rgb("edge")); g.line((803, 445, 803, 466), fill=rgb("edge"))
(d / "sep4/dark/menus").mkdir(parents=True)
im.save(d / "sep4/dark/menus/things.png")
TS_PY
out=$(python3 -B "$tool" "$d/sep4" separator --out "$d/sep4out"); r=$?
t=$(cat "$d/sep4out/separator.tsv")
for y in 20 21 22 23 24; do lacks "$t" $'\t20\t'"$y"$'\t' "a rod's row $y taken for a separator"; done
lacks "$t" $'\t344\t' "a panel's shadow row taken for a separator"
lacks "$(grep -E $'\t57[0-9]\t' <<<"$t")" $'\trule\t' "a band of the lock's rod taken for a rule"
lacks "$t" $'\t118\t' "the typing lesson's underline taken for a separator"
lacks "$t" $'\t20\t160\t' "a key's frame taken for a box"
lacks "$t" $'\t80\t160\t' "a key's frame taken for a box"
lacks "$t" $'\thair\t' "the chess board's frame taken for a box"
lacks "$t" $'\tasagi\t' "a meter's lit part taken for a rule"
lacks "$t" $'\tkey\trail\t' "a graph's column taken for a rail"
lacks "$t" $'\tfaint\t' "a picture's frame taken for a box"
lacks "$t" $'\t426\t440\t' "a rounded field's top taken for a rule"
lacks "$t" $'\t426\t471\t' "a rounded field's foot taken for a rule"

case_ "separators, cp4's third review: btop's vertical divider beside its words (not an underline turned), a box's top edge that holds a title between its brackets (no closed frame of 62 px), also 20 px under another box, Firefox's tab strip line from frame to frame in an ink of its own (judged), a line 4 rows thick (a fill), a 30 px line off nothing (too short), a 50 px line in text ink with words over and under it (no paper: a glyph's stroke)"
python3 -B - "$d" "$REPO" <<'TS_PY'
import pathlib, re, sys
from PIL import Image, ImageDraw
d, repo = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
th = repo / "configs/home/.config/fedokawaii/themes/dark"
c = dict(re.findall(r"^(\w+)=([0-9a-f]{6})", (th / "panel.conf").read_text(), re.M))
rgb = lambda k: tuple(int(c[k][i:i + 2], 16) for i in (0, 2, 4))
im = Image.new("RGB", (900, 600), rgb("ground")); g = ImageDraw.Draw(im)
g.rectangle((20, 20, 400, 300), outline=rgb("edge2"))          # a btop box, a divider down it with words to its left
g.line((200, 21, 200, 299), fill=rgb("edge2"))
for y0 in range(30, 290, 20):
    for x0 in range(150, 196, 8):
        g.line((x0, y0, x0 + 5, y0 + 12), fill=rgb("text")); g.line((x0, y0, x0, y0 + 12), fill=rgb("text"))
g.line((440, 40, 480, 40), fill=rgb("edge2")); g.line((480, 40, 480, 50), fill=rgb("edge2"))   # ─┐ title ┌─: a titled top
g.line((560, 40, 560, 50), fill=rgb("edge2")); g.line((560, 40, 860, 40), fill=rgb("edge2"))
g.line((860, 40, 860, 200), fill=rgb("edge2")); g.line((440, 40, 440, 200), fill=rgb("edge2")); g.line((440, 200, 860, 200), fill=rgb("edge2"))
g.rectangle((0, 330, 899, 400), fill=rgb("surface"))           # Firefox: its frame's sides, the tab strip line between
g.line((0, 330, 0, 400), fill=(0x60, 0x28, 0x1e)); g.line((899, 330, 899, 400), fill=(0x60, 0x28, 0x1e))
g.line((1, 360, 898, 360), fill=(0x37, 0x32, 0x2a))
g.rectangle((20, 440, 300, 443), fill=rgb("edge2"))            # 4 rows: a fill
g.line((340, 440, 369, 440), fill=rgb("edge2"))                # 30 px, off nothing
for x0 in range(400, 470, 8):                                  # a glyph's stroke in text ink, words over and under it
    g.line((x0, 470, x0 + 5, 482), fill=rgb("text")); g.line((x0, 500, x0 + 5, 512), fill=rgb("text"))
g.line((400, 490, 449, 490), fill=rgb("text"))
g.rectangle((500, 420, 880, 450), outline=rgb("edge2"))        # btop's mem box: a box over it, 20 px between, and its top
g.line((500, 470, 540, 470), fill=rgb("edge2")); g.line((540, 470, 540, 480), fill=rgb("edge2"))   # titled at both ends:
g.line((560, 470, 560, 480), fill=rgb("edge2")); g.line((560, 470, 820, 470), fill=rgb("edge2"))   # ─┐mem┌────┐swap┌─
g.line((820, 470, 820, 480), fill=rgb("edge2")); g.line((840, 470, 840, 480), fill=rgb("edge2")); g.line((840, 470, 880, 470), fill=rgb("edge2"))
g.line((500, 470, 500, 590), fill=rgb("edge2")); g.line((880, 470, 880, 590), fill=rgb("edge2")); g.line((500, 590, 880, 590), fill=rgb("edge2"))
(d / "sep5/dark/apps").mkdir(parents=True)
im.save(d / "sep5/dark/apps/btop.png")
TS_PY
out=$(python3 -B "$tool" "$d/sep5" separator --out "$d/sep5out"); r=$?
t=$(cat "$d/sep5out/separator.tsv")
has "$t" $'dark\tapps/btop\t200\t20\t281\tedge2\trail\tok' "btop's divider beside its words"
has "$t" $'dark\tapps/btop\t560\t40\t301\tedge2\t' "a titled box's top edge"
has "$t" $'dark\tapps/btop\t1\t360\t898\t#37322a\trule\tin `#37322a`: a rule is `edge2`' "Firefox's tab strip line, frame to frame"
lacks "$t" $'\t20\t440\t' "4 rows taken for a line"
lacks "$t" $'\t340\t440\t' "a 30 px line off nothing taken for one"
lacks "$t" $'\t400\t490\t' "a glyph's stroke among words taken for a rule"
has "$t" $'dark\tapps/btop\t560\t470\t261\tedge2\t' "a titled box's top under another box (the box above's foot is not its other edge)"

case_ "separators, each rule pinned alone (cp4's fourth review): a faint box with paper in it is a picture's frame all the same (§7); an edge2 box holding a picture is one; a broken run in text ink on paper is a pattern, not a line; fetch's thin rule in rule is its approved look, the same rule in another screen is off"
python3 -B - "$d" "$REPO" <<'TS_PY'
import pathlib, re, sys
from PIL import Image, ImageDraw
d, repo = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
th = repo / "configs/home/.config/fedokawaii/themes/dark"
c = dict(re.findall(r"^(\w+)=([0-9a-f]{6})", (th / "panel.conf").read_text(), re.M))
rgb = lambda k: tuple(int(c[k][i:i + 2], 16) for i in (0, 2, 4))
for state in ("terminal-fetch", "terminal"):
    im = Image.new("RGB", (700, 400), rgb("ground")); g = ImageDraw.Draw(im)
    g.rectangle((20, 20, 300, 150), outline=rgb("faint"))      # a faint frame, plain paper in it
    g.rectangle((340, 20, 620, 150), outline=rgb("edge2"))     # an edge2 frame round a picture
    for y in range(21, 150):
        for x in range(341, 620):
            im.putpixel((x, y), (40 + (x * 7 + y * 13) % 120, 30 + (x * 3 + y * 5) % 100, 20 + (x + y * 11) % 90))
    for x in range(20, 300, 12):                               # a broken run in text ink, on paper
        g.line((x, 200, x + 9, 200), fill=rgb("text"))
    g.line((20, 260, 159, 260), fill=(0x60, 0x28, 0x1e))       # a 140 px rule in the windows' `rule`
    (d / "sep6/dark/desktop").mkdir(parents=True, exist_ok=True)
    im.save(d / f"sep6/dark/desktop/{state}.png")
TS_PY
out=$(python3 -B "$tool" "$d/sep6" separator --out "$d/sep6out"); r=$?
t=$(cat "$d/sep6out/separator.tsv")
lacks "$t" $'\tfaint\t' "a faint frame with paper in it taken for a box"
lacks "$t" $'\t340\t20\t' "an edge2 frame round a picture taken for a box"
lacks "$t" $'\t340\t150\t' "an edge2 frame round a picture taken for a box"
lacks "$t" $'\t20\t200\t' "a broken run in text ink taken for a line"
has "$t" $'dark\tdesktop/terminal-fetch\t20\t260\t140\trule\trule\tok' "fetch's thin rule"
has "$t" $'dark\tdesktop/terminal\t20\t260\t140\trule\trule\tin `rule`: a rule is `edge2`' "the thin rule in another screen"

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

case_ "frames (cp1): four corners of a kind make a frame; a floating frame's shadow is dwl.colors' shadow1/shadow2 laid over what is under it (a value off, as mako's F22, said; its column left out, said); a tiled frame casts none"
python3 -B - "$d" "$REPO" <<'TF_PY'
import pathlib, re, sys
import numpy as np
from PIL import Image, ImageDraw
d, repo = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
sys.path.insert(0, str(repo / "tools")); import instances as I
k, st, (sh1, sh2) = I.theme_inks("dark"), I.stair_ink("dark"), I.shadow_inks("dark")
im = Image.new("RGB", (900, 400), k["ground"]); g = ImageDraw.Draw(im)
blend = lambda s, u, floor=False: tuple(int(v) for v in (np.floor if floor else np.rint)(s[0] * s[1] + np.array(u, float) * (1 - s[1])))
def floating(x0, y0, x1, y1, floor=False, column=True):
    g.rectangle((x0, y0, x1, y1), fill=k["surface"], outline=k["hair"])
    for x in range(x0 + 1, x1 + 1):
        im.putpixel((x, y1 + 1), blend(sh1, k["ground"], floor))
    for x in range(x0 + 2, x1 + 2):
        im.putpixel((x, y1 + 2), blend(sh2, k["ground"], floor))
    for y in range(y0 + 2, y1 + 1):
        if column:
            im.putpixel((x1 + 1, y), blend(sh2, k["ground"], floor))
    for nm, (cx, cy) in {"tl": (x0, y0), "tr": (x1, y0), "bl": (x0, y1), "br": (x1, y1)}.items():
        dx, dy = I.MIRRORS[nm]
        for j, row in enumerate(I.KANAGU):
            for i, ch in enumerate(row):
                if ch != "·":
                    im.putpixel((cx + dx * i, cy + dy * j), k[I.KANAGU_INK[ch]])
        im.putpixel((cx, cy), k["ground"])
def tiled(x0, y0, x1, y1, shadow=False):
    g.rectangle((x0, y0, x1, y1), fill=k["ground"], outline=k["edge2"])
    if shadow:
        g.line((x0 + 1, y1 + 1, x1, y1 + 1), fill=k["inset"])
    for nm, (cx, cy) in {"tl": (x0, y0), "tr": (x1, y0), "bl": (x0, y1), "br": (x1, y1)}.items():
        dx, dy = I.MIRRORS[nm]
        for j, n in enumerate((4, 3, 2, 1)):
            for i in range(n):
                im.putpixel((cx + dx * (2 + i), cy + dy * (2 + j)), st)
floating(20, 20, 219, 119)                       # to spec
floating(260, 20, 459, 119, floor=True)          # its shadow a value off (rounded down, mako's F22)
floating(500, 20, 699, 119, column=False)        # no column right
tiled(20, 200, 299, 359)
tiled(340, 200, 619, 359, shadow=True)
(d / "fr/dark/menus").mkdir(parents=True); (d / "fr/light/menus").mkdir(parents=True)
im.save(d / "fr/dark/menus/frames.png")
TF_PY
out=$(python3 -B "$tool" "$d/fr" frame --out "$d/frout"); r=$?
eq "$r" 1
has "$out" "frame: 5 frames on 1 shots (0 corners in none: covered or cut), 3 off spec"
t=$(cat "$d/frout/frame.tsv")
has "$t" $'dark\tmenus/frames\t20\t20\t200\t100\tfloating\thair\t'
has "$(grep $'\t20\t20\t' <<<"$t")" $'\tok'
has "$(grep $'\t260\t20\t' <<<"$t")" "shadow px a value off the blend of dwl.colors' shadow1/shadow2"
has "$(grep $'\t500\t20\t' <<<"$t")" "its column right: 98 px not the shadow's blend"
has "$t" $'dark\tmenus/frames\t20\t200\t280\t160\ttiled\t'
has "$(grep $'\t20\t200\t' <<<"$t")" $'\t-\tok'
has "$(grep $'\t340\t200\t' <<<"$t")" "a shadow under it"
[[ -s $d/frout/frame.png ]] && _ok || _no "no sheet"

case_ "bands (§3): the family's band 214 wide with 20 px of paper, another panel's with 8, an instrument's of two rows (45) whose meter's red does not count as its pointer; a band a row short, one whose pointer stands a pixel off, one with 12 px of paper: each said; a band with no hairline is a text screen's, listed"
python3 -B - "$d" "$REPO" <<'TB_PY'
import pathlib, sys
from PIL import Image, ImageDraw
d, repo = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
sys.path.insert(0, str(repo / "tools")); import instances as I
k = I.theme_inks("dark")
im = Image.new("RGB", (1400, 400), k["ground"]); g = ImageDraw.Draw(im)
def band(x0, y0, w, h, air, px=6, meter=False, hair=True):
    if hair:
        g.line((x0 - air - 1, y0 - 4, x0 - air - 1, y0 + h + 4), fill=k["hair"]); g.line((x0 + w + air, y0 - 4, x0 + w + air, y0 + h + 4), fill=k["hair"])
    g.rectangle((x0, y0, x0 + w - 1, y0 + h - 1), fill=k["band"])
    top = y0 + (h - 9) // 2
    for j, n in enumerate(I.POINTER):
        g.line((x0 + px, top + j, x0 + px + n - 1, top + j), fill=k["select_edge"])
    g.rectangle((x0 + 40, top + 1, x0 + 60, top + 7), fill=k["text_on_select"])
    if meter:   # (a meter across the band's middle rows, its fill the accent: select_edge's ink)
        g.rectangle((x0 + 30, y0 + 28, x0 + w - 10, y0 + 37), fill=k["accent"])
        g.rectangle((x0 + 2, y0 + 28, x0 + 29, y0 + 37), fill=k["ground"])
band(40, 20, 214, 21, 20)                   # the family's
band(340, 20, 300, 21, 8)                   # another panel's
band(700, 20, 392, 45, 8, meter=True)       # an instrument
band(40, 120, 214, 20, 20)                  # a row short
band(340, 120, 300, 21, 8, px=7)            # its pointer a pixel off
band(700, 120, 300, 21, 12)                 # 12 px of paper
band(40, 220, 160, 20, 0, hair=False)       # a text screen's
(d / "bd/dark/menus").mkdir(parents=True); (d / "bd/light/menus").mkdir(parents=True)
im.save(d / "bd/dark/menus/bands.png")
TB_PY
out=$(python3 -B "$tool" "$d/bd" band --out "$d/bdout"); r=$?
eq "$r" 1
has "$out" "band: 7 bands on 1 shots, 3 off spec"
t=$(cat "$d/bdout/band.tsv")
has "$t" $'dark\tmenus/bands\t40\t20\t214\t21\tpanel\tok'
has "$t" $'dark\tmenus/bands\t340\t20\t300\t21\tpanel\tok'
has "$t" $'dark\tmenus/bands\t700\t20\t392\t45\tpanel\tok'
has "$t" $'dark\tmenus/bands\t40\t120\t214\t20\tpanel\t20 rows (spec 21, an instrument\'s two rows 45)'
has "$t" $'dark\tmenus/bands\t340\t120\t300\t21\tpanel\tits pointer from 7,6 of the band (spec 6,6)'
has "$t" $'dark\tmenus/bands\t700\t120\t300\t21\tpanel\tpaper to the hairlines 12 px and 12 px (spec 8)'
has "$t" $'dark\tmenus/bands\t40\t220\t160\t20\ttext\tok'
[[ -s $d/bdout/band.png ]] && _ok || _no "no sheet"

case_ "levels and switches (§3): 12 pips, the lit ones 3 x 9 at a pitch of 5, an empty one a faint dot in its middle (muted on the band); a dot a pixel off its middle said; a switch on (knob filled at the right) and off (hollow at the left, faint), one off drawn in text said"
python3 -B - "$d" "$REPO" <<'TL_PY'
import pathlib, sys
from PIL import Image, ImageDraw
d, repo = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
sys.path.insert(0, str(repo / "tools")); import instances as I
k = I.theme_inks("dark")
im = Image.new("RGB", (400, 200), k["ground"]); g = ImageDraw.Draw(im)
def level(x, y, lit, dot=1, band=False):
    if band:
        g.rectangle((x - 30, y - 6, x + 80, y + 14), fill=k["band"])
    for c in range(12):
        if c < lit:
            g.rectangle((x + 5 * c, y, x + 5 * c + 2, y + 8), fill=k["text"])
        else:
            im.putpixel((x + 5 * c + dot, y + 4), k["muted" if band else "faint"])
def switch(x, y, on, ink):
    g.rectangle((x, y, x + 17, y + 8), outline=k[ink])
    if on:
        g.rectangle((x + 11, y + 2, x + 15, y + 6), fill=k[ink])
    else:
        g.rectangle((x + 2, y + 2, x + 6, y + 6), outline=k[ink])
level(40, 20, 8)
level(40, 50, 5, band=True)
level(40, 80, 3, dot=2)                     # the dots a pixel right of the middle
switch(200, 20, True, "text")
switch(200, 50, False, "faint")
switch(200, 80, False, "text")              # off in the lit ink
(d / "lv/dark/quick").mkdir(parents=True); (d / "lv/light/quick").mkdir(parents=True)
im.save(d / "lv/dark/quick/levels.png")
TL_PY
out=$(python3 -B "$tool" "$d/lv" level --out "$d/lvout"); r=$?
eq "$r" 1
has "$out" "level: 3 levels, 3 switches on 1 shots, 2 off spec"
t=$(cat "$d/lvout/level.tsv")
has "$t" $'dark\tquick/levels\t40\t20\tpips\t8 lit, `text`\tok'
has "$t" $'dark\tquick/levels\t40\t50\tpips\t5 lit, `text`\tok'
has "$t" $'dark\tquick/levels\t40\t80\tpips\t3 lit, `text`\tthe empty cells\' dot on column 2 row 4 of the cell (spec its middle, 1,4)'
has "$t" $'dark\tquick/levels\t200\t20\tswitch\ton, `text`\tok'
has "$t" $'dark\tquick/levels\t200\t50\tswitch\toff, `faint`\tok'
has "$t" $'dark\tquick/levels\t200\t80\tswitch\toff, `text`\t`text` (spec `faint` off it)'
[[ -s $d/lvout/level.png ]] && _ok || _no "no sheet"

case_ "headings (§4): found by their waku; the name 8 px from the rule's stop, the icon's middle and the name's cell counted from the panel's hairline; a name 9 px from it (F20) and an icon 2 px off the others' said"
python3 -B - "$d" "$REPO" <<'TH_PY'
import pathlib, sys
from PIL import Image, ImageDraw
d, repo = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
sys.path.insert(0, str(repo / "tools")); import instances as I
k = I.theme_inks("dark")
im = Image.new("RGB", (700, 300), k["ground"]); g = ImageDraw.Draw(im)
g.line((20, 10, 20, 290), fill=k["hair"])                    # the panel's left hairline
def heading(y, name_w, gap=8, icon_dx=0):
    # the icon 10 x 9 from x 40 (its middle 24.5 from the hairline), the name from x 61 (cell 5), the rail on y
    g.rectangle((40 + icon_dx, y - 8, 49 + icon_dx, y), fill=k["muted"])
    for c in range(name_w):
        g.rectangle((61 + 8 * c, y - 8, 66 + 8 * c, y), fill=k["strong"])
    s0 = 58 + 8 * name_w + gap + 1                           # (the name's last ink, 66 + 8 (n - 1), + gap: the start stop)
    s1 = s0 + 26 + 17 * 5
    g.line((s0 + 1, y, s1 - 1, y), fill=k["edge2"])
    for x in (s0, s1):
        im.putpixel((x, y - 1), k["kanagu_hi"]); im.putpixel((x, y), k["kanagu"]); im.putpixel((x, y + 1), k["kanagu_lo"])
    for n in range(6):
        cx = s0 + 13 + 17 * n
        im.putpixel((cx, y - 1), k["kanagu_hi"]); im.putpixel((cx - 1, y), k["kanagu_hi"]); im.putpixel((cx, y), k["kanagu"])
        im.putpixel((cx + 1, y), k["kanagu_lo"]); im.putpixel((cx, y + 1), k["kanagu_lo"])
heading(40, 6)
heading(90, 4)
heading(140, 5, gap=9)
heading(190, 5, icon_dx=2)
(d / "hd/dark/menus").mkdir(parents=True); (d / "hd/light/menus").mkdir(parents=True)
im.save(d / "hd/dark/menus/headings.png")
TH_PY
out=$(python3 -B "$tool" "$d/hd" heading --out "$d/hdout"); r=$?
eq "$r" 1
has "$out" "heading: 4 headings on 1 shots, 2 off spec"
t=$(cat "$d/hdout/heading.tsv")
has "$t" $'dark\tmenus/headings\t61\t40\t10 x 9\t24.5\t5\t8\tok'
has "$t" $'dark\tmenus/headings\t61\t90\t10 x 9\t24.5\t5\t8\tok'
has "$t" $'dark\tmenus/headings\t61\t140\t10 x 9\t24.5\t5\t9\tname to rule 9 px (§4: 8; F20)'
has "$t" $'dark\tmenus/headings\t61\t190\t10 x 9\t26.5\t5\t8\tthe icon\'s middle 26.5 px from the hairline (the usual 24.5)'
[[ -s $d/hdout/heading.png ]] && _ok || _no "no sheet"

case_ "fields (§4 Field): an inset 21 rows, 8 px of paper (20 in the family), its accent_lo rule, its sign faint with its middle on the icon column's (24,10), the find sign drawn as FIND, the cursor a 7 x 11 accent block from 40,5; a sign a pixel left (F26) and a cursor a row short said; an inset with no hairline near is no panel's"
python3 -B - "$d" "$REPO" <<'TD_PY'
import pathlib, sys
from PIL import Image, ImageDraw
d, repo = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
sys.path.insert(0, str(repo / "tools")); import instances as I
k = I.theme_inks("dark")
im = Image.new("RGB", (900, 300), k["ground"]); g = ImageDraw.Draw(im)
def field(x0, y0, w, air, sign="find", cur_h=11, hair=True):
    if hair:
        g.line((x0 - air - 1, y0 - 4, x0 - air - 1, y0 + 26), fill=k["hair"]); g.line((x0 + w + air, y0 - 4, x0 + w + air, y0 + 26), fill=k["hair"])
    g.rectangle((x0, y0, x0 + w - 1, y0 + 20), fill=k["inset"])
    g.line((x0, y0 + 21, x0 + w - 1, y0 + 21), fill=k["accent_lo"])
    if sign == "find":
        for j, row in enumerate(I.FIND):
            for i, c in enumerate(row):
                if c == "x":
                    im.putpixel((x0 + 20 + i, y0 + 6 + j), k["faint"])
    else:       # an equals 5 wide, its middle on x0 + 24 (or a pixel left)
        dx = 22 if sign == "equals" else 21
        g.line((x0 + dx, y0 + 8, x0 + dx + 4, y0 + 8), fill=k["faint"]); g.line((x0 + dx, y0 + 11, x0 + dx + 4, y0 + 11), fill=k["faint"])
    g.rectangle((x0 + 40, y0 + 5, x0 + 46, y0 + 4 + cur_h), fill=k["accent"])
field(40, 20, 214, 20)
field(340, 20, 400, 8, sign="equals")
field(40, 80, 400, 8, sign="equals-left")
field(500, 80, 300, 8, cur_h=10)
field(40, 160, 300, 0, hair=False)
(d / "fd/dark/apps").mkdir(parents=True); (d / "fd/light/apps").mkdir(parents=True)
im.save(d / "fd/dark/apps/fields.png")
TD_PY
out=$(python3 -B "$tool" "$d/fd" field --out "$d/fdout"); r=$?
eq "$r" 1
has "$out" "field: 4 fields on 1 shots, 2 off spec"
t=$(cat "$d/fdout/field.tsv")
has "$t" $'dark\tapps/fields\t40\t20\t214\t21\tok'
has "$t" $'dark\tapps/fields\t340\t20\t400\t21\tok'
has "$t" $'dark\tapps/fields\t40\t80\t400\t21\tits sign\'s middle 23,9.5 (spec the icon column\'s, 24,10)'
has "$t" $'dark\tapps/fields\t500\t80\t300\t21\tits cursor 7 x 10 (spec a 7 x 11 block)'
lacks "$t" $'\t160\t' "an inset with no hairline taken for a panel's field"
[[ -s $d/fdout/field.png ]] && _ok || _no "no sheet"

case_ "carets (§7 Search line): a chevron 5 x 10 and the caret 2 x 20 accent 17 px after it, as most; one 18 px after (F27) and one with a muted chevron (F15) said; a 2 x 20 accent with no chevron is a list's row edge, not counted; foot's 10 x 20 block with its letter in it found"
python3 -B - "$d" "$REPO" <<'TC2_PY'
import pathlib, sys
from PIL import Image, ImageDraw
d, repo = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
sys.path.insert(0, str(repo / "tools")); import instances as I
k = I.theme_inks("dark")
im = Image.new("RGB", (500, 300), k["ground"]); g = ImageDraw.Draw(im)
def line(x, y, air=17, ink="accent_text"):
    for j in range(10):                          # a chevron 5 x 10: > drawn a pixel a row
        im.putpixel((x + min(j, 9 - j), y + 5 + j), k[ink])
    g.rectangle((x + 5 + air, y, x + 5 + air + 1, y + 19), fill=k["accent"])
line(40, 20); line(40, 60); line(40, 100, air=18); line(40, 140, ink="muted")
g.rectangle((300, 20, 301, 39), fill=k["accent"]); g.rectangle((302, 20, 420, 39), fill=k["edge"])   # a list's row edge
g.rectangle((300, 100, 309, 119), fill=k["accent"]); g.rectangle((303, 105, 306, 114), fill=k["ground"])   # foot's block
(d / "ct/dark/apps").mkdir(parents=True); (d / "ct/light/apps").mkdir(parents=True)
im.save(d / "ct/dark/apps/carets.png")
TC2_PY
out=$(python3 -B "$tool" "$d/ct" caret --out "$d/ctout"); r=$?
eq "$r" 1
has "$out" "caret: 4 carets, 1 blocks on 1 shots, 2 off spec"
t=$(cat "$d/ctout/caret.tsv")
has "$t" $'dark\tapps/carets\t62\t20\tcaret\t5 x 10 `accent_text f47b58`, 17 px\tok'
has "$(grep $'\t100\tcaret' <<<"$t")" "18 px to the caret (the usual 5 x 10 \`accent_text f47b58\`, 17 px"
has "$(grep $'\t140\tcaret' <<<"$t")" "its chevron 5 x 10 \`muted"
has "$t" $'dark\tapps/carets\t300\t100\tblock\t-\tok'
lacks "$t" $'\t300\t20\t' "a list's row edge taken for a caret"
[[ -s $d/ctout/caret.png ]] && _ok || _no "no sheet"

done_

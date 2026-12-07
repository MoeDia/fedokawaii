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

done_

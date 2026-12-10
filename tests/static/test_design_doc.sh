#!/usr/bin/env bash
# tests/static/test_design_doc.sh — docs/design-system.md, the single truth, read back: whole
# (no open questions, every section where scripts cite it, every file it names there), its
# palette equal to tools/wada-palette.py's, its contrast table equal to the measured one — and,
# for every surface already rebuilt to it (BUILT, §14), its numbers in that surface's files.
# A change that rebuilds a surface adds it to BUILT with a check of its own below.
. "$(dirname "$0")/../lib/harness.sh"
sandbox
DOC=$REPO/docs/design-system.md
BUILT=(palette ui-face term-face menus bar windows notices lessons)

case_ "whole: no open question left in it"
grep -nE '\b(TBD|TODO|FIXME|XXX)\b|\?\?' "$DOC" >"$TMP/open" && _no "$(head -3 "$TMP/open")" || _ok

case_ "the sections, numbered as the scripts cite them (§0–§16, in order)"
eq "$(grep -oE '^## [0-9]+\.' "$DOC" | tr -dc '0-9\n' | paste -sd ' ')" "0 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16"

case_ "every file it names is in the repository"
grep -oE '`(bin|tools|configs|system|src|art|docs|lib|tests)/[^` ]+`' "$DOC" | tr -d '`' | sort -u >"$TMP/paths"
missing=$(while read -r p; do [[ -e $REPO/$p ]] || echo "$p"; done <"$TMP/paths")
eq "$missing" "" "named but not there: $missing"
[[ -s $TMP/paths ]] && _ok || _no "no paths read (the pattern?)"

case_ "the palette (§1): every token's hex, both moods, as tools/wada-palette.py makes it"
python3 -I - "$DOC" "$REPO/tools/wada-palette.py" >"$TMP/pal" <<'PY'
import importlib.util, re, sys
spec = importlib.util.spec_from_file_location("wp", sys.argv[2]); wp = importlib.util.module_from_spec(spec)
spec.loader.exec_module(wp)
P, kami, tile, editor = wp.palette()
want = {k: (P["dark"][k], P["light"][k]) for k in wp.DOC_TOKENS + wp.DOC_TERM}
want["tile"] = (tile["dark"], tile["light"])
got, bad = {}, []
for line in open(sys.argv[1], encoding="utf-8"):
    for tok, d, l in re.findall(r"\| `([a-z_0-9]+)` \| `([0-9a-f]{6})`[^|]*\| `([0-9a-f]{6})`[^|]*", line):
        got[tok] = (d, l)
for k, v in want.items():
    if got.get(k) != v:
        bad.append(f"{k}: doc {got.get(k)} palette {v}")
for k in got:
    if k not in want:
        bad.append(f"{k}: in the doc, not a token")
print(len(got)); print("\n".join(bad))
PY
eq "$(head -1 "$TMP/pal")" "$(( $(python3 -I -c 'import importlib.util,sys; s=importlib.util.spec_from_file_location("wp",sys.argv[1]); m=importlib.util.module_from_spec(s); s.loader.exec_module(m); print(len(m.DOC_TOKENS)+len(m.DOC_TERM))' "$REPO/tools/wada-palette.py") + 1 ))" "tokens read from the doc"
eq "$(tail -n +2 "$TMP/pal")" "" "the doc and the palette differ"

case_ "the contrast table (§1) is the measured one: APCA Lc · the WCAG ratio (tools/contrast.py, wada-palette.py)"
python3 -I - "$DOC" "$REPO/tools/wada-palette.py" "$REPO/tools/contrast.py" <<'PY' >"$TMP/con"
import importlib.util, re, sys
def load(n, f):
    spec = importlib.util.spec_from_file_location(n, f); m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m); return m
wp, ct = load("wp", sys.argv[2]), load("ct", sys.argv[3])
P, TILE = wp.palette()[0], wp.palette()[2]
roles = ["faint", "muted", "text", "strong", "accent_text", "asagi"]
bad = []; n = 0
for line in open(sys.argv[1], encoding="utf-8"):
    m = re.match(r"\| (dark|light) `(ground|key|surface|tile)` \| (.*) \|$", line.strip())
    if not m: continue
    n += 1
    p = P[m.group(1)]; bg = TILE[m.group(1)] if m.group(2) == "tile" else p[m.group(2)]
    cells = [c.strip() for c in m.group(3).split("|")]
    for r, c in zip(roles, cells):
        meas = f"{ct.apca(p[r], bg):.0f} · {wp.contrast(p[r], bg):.1f}"
        if c != meas: bad.append(f"{m.group(1)} {m.group(2)} {r}: doc {c}, measured {meas}")
print(n); print("\n".join(bad))
PY
eq "$(head -1 "$TMP/con")" 6 "rows read"
eq "$(tail -n +2 "$TMP/con")" ""

# ── the surfaces rebuilt to it (§14) ───────────────────────────────────────────────────────────
built_palette() {   # the generated theme files carry the doc's inks
  local m; for m in dark light; do
    local f=$REPO/configs/home/.config/fedokawaii/themes/$m
    eq "$(sed -n 's/^ground=//p' "$f/panel.conf") $(sed -n 's/^accent=//p' "$f/panel.conf")" \
       "$(grep -oE '^\| `(ground|accent)` \| `[0-9a-f]{6}`[^|]*\| `[0-9a-f]{6}`' "$DOC" \
          | sed -E "s/.*\| \`([0-9a-f]{6})\`[^|]*\| \`([0-9a-f]{6})\`/\1 \2/" \
          | awk -v m="$m" '{print (m == "dark") ? $1 : $2}' | paste -sd ' ')" "$m: panel.conf's ground and accent"
  done
}
built_ui-face() {   # §2: Sumi UI as the doc's table says it is, and 14 px wherever it is set
  eq "$(python3 -I - "$REPO/configs/setup/fonts/SumiUI.ttf" "$DOC" <<'PY'
import re, sys
from PIL import Image, ImageDraw, ImageFont
f = ImageFont.truetype(sys.argv[1], 14)
def rows(ch):
    im = Image.new("1", (20, 20), 0); d = ImageDraw.Draw(im); d.fontmode = "1"; d.text((0, 0), ch, font=f, fill=1)
    ys = [y for y in range(20) for x in range(20) if im.getpixel((x, y))]
    return f"{min(ys)}–{max(ys)}" if min(ys) != max(ys) else f"{min(ys)}"
doc = open(sys.argv[2], encoding="utf-8").read()
table = dict((m.group(2), m.group(1)) for m in re.finditer(r"^\| ([0-9–]+) \| (.+?) \|$", doc.split("**Sumi UI's em**")[1].split("\n\n")[1], re.M))
got = {"kanji and kana (a column of air at their left)": rows("漢"), "capitals, digits, ascenders (10 rows)": rows("H"),
       "the x-height (7 rows)": rows("x"), "the minus — and every rule drawn beside words (§4)": rows("-")}
bad = [f"{k}: doc {table.get(k)}, font {v}" for k, v in got.items() if table.get(k) != v]
adv = {round(f.getlength(c)) for c in "Hil0@~"} | {round(f.getlength("漢")) // 2}
print(len(table), bad, sorted(adv))
PY
)" "5 [] [7]" "the em's rows and the cell, read from the doc's table, measured on the font"
  has "$(cat "$REPO/configs/home/.config/waybar/style.css")" "font-size: 12px;" "the bar (Sumi Bar: the one face's 12 px em)"
  has "$(cat "$REPO/configs/home/.config/mako/config")" "14px" "the notices"
  eq "$(sed -n 's/^LINE = \([0-9]*\).*/\1/p; s/^COL = \([0-9]*\).*/\1/p' "$REPO/bin/kawa-panel" | paste -sd ' ')" "8 12" "kawa-panel's COL and LINE (the one face's: v9)"
}
built_term-face() {   # §2: Sumi Term as the doc's table gives it — in foot, the alias, the pins
  local row px cell line
  row=$(grep -E '^\| \*\*Sumi Term\*\* \|' "$DOC")
  px=$(awk -F' \\| ' '{print $4}' <<<"$row"); cell=$(awk -F' \\| ' '{print $5}' <<<"$row"); line=$(awk -F' \\| ' '{print $6}' <<<"$row")
  eq "$px|$cell|$line" "16 px|10 × 20|20" "the doc's row (size, cell, line)"
  local ini=$REPO/configs/home/.config/foot/foot.ini
  has "$(cat "$ini")" "font=Sumi Term:pixelsize=${px% px},"; has "$(cat "$ini")" "line-height=${line}px"
  has "$(cat "$ini")" "pad=20x20" "foot's pad: 20 (S233 canon 10: one spacing, a panel's pad)"
  has "$(cat "$REPO/configs/setup/60-fedokawaii-pixel.conf")" "<family>Sumi Term</family>
    <prefer><family>JetBrainsMono Nerd Font</family></prefer>" "the alias"
  eq "$(. "$REPO/lib/upstream.sh"; printf '%s\n' "${TERM_FACE_FILES[@]}" | cut -d'|' -f1 | paste -sd ' ')" \
     "JetBrainsMonoNerdFont-Regular.ttf JetBrainsMonoNerdFont-Bold.ttf JetBrainsMonoNerdFont-Italic.ttf JetBrainsMonoNerdFont-BoldItalic.ttf" "its four files pinned"
}
built_menus() {   # §3–§4: the panels' and menus' grid — the doc's table read, kawa-panel's numbers the same
  eq "$(python3 -I - "$REPO/bin/kawa-panel" "$DOC" <<'PY'
import importlib.machinery, importlib.util, re, sys
sys.dont_write_bytecode = True   # (-I ignores PYTHONDONTWRITEBYTECODE: no bin/__pycache__ in the copy)
loader = importlib.machinery.SourceFileLoader("kawa_panel", sys.argv[1])
spec = importlib.util.spec_from_loader("kawa_panel", loader); kp = importlib.util.module_from_spec(spec); loader.exec_module(kp)
grid = open(sys.argv[2], encoding="utf-8").read().split("## 3. Grid")[1].split("## 4.")[0]
def row(name):
    m = re.search(r"^\| " + re.escape(name) + r" \| ([^|]+) \|", grid, re.M)
    return m.group(1).strip() if m else None
got = {"cell": f"{kp.CELL} × {kp.ROW}", "row": str(kp.ROW), "pad": str(kp.PAD_Y), "hairline": str(kp.HAIR),
       "icon column": str(kp.GLYPH_COL), "content": str(kp.INNER),
       "key": f"{kp.KEY_H} high", "meter": f"{kp.run_w()} × {kp.PIP_H}",
       "gap": str(kp.GAP)}
bad = [f"{k}: doc {row(k)}, kawa-panel {v}" for k, v in got.items() if row(k) != v]
print(bad, kp.SEGS, kp.SEG_W, kp.DOT, kp.PAD_X - kp.PAD_Y == kp.BAND_OUT, hasattr(kp, "SHADOW_R"), kp.NAME_X // kp.CELL, kp.HEAD_X // kp.CELL)
PY
)" "[] 20 6 6 True False 4 3" "the doc's grid (§3) in kawa-panel: cell, row, pad (20: one spacing, S232.2; at the sides the band's cell more), hairline, icon column, content, key, meter, gap; 20 segments of 6; the dot 6; no shadow; a row's name at cell 4, a heading's at cell 3"
  has "$(cat "$REPO/configs/home/.config/mako/config")" "width=434" "a notice as wide as the sound panel (S232.2: 434 with pad and hairlines)"
  lacks "$(grep -n 'part[^a-z]*[一-龯]' "$REPO"/bin/kawa-* 2>/dev/null)" "part" "no kanji heading in any menu (§13)"
}
built_bar() {   # §3, §8, §12: the bar's rows and spacing — the doc's numbers in waybar's config and its style
  local doc cfg css
  doc=$(cat "$DOC"); cfg=$(sed 's#^ *//.*##' "$REPO/configs/home/.config/waybar/config.jsonc"); css=$(cat "$REPO/configs/home/.config/waybar/style.css")
  has "$doc" "| bar | 26 | — | the border, 7 air, the letters' 10, 7 air, the border; its box on y 8 to 33, the windows' tops on y 42 (§8) |" "the doc's bar: 26 rows"
  has "$cfg" '"height": 26,' "waybar's height: 26"
  has "$cfg" '"margin-top": 8,' "its box 8 px from the screen's top"; has "$cfg" '"margin-left": 8,'; has "$cfg" '"margin-right": 8,'
  lacks "$cfg" '"margin-bottom"' "no zone trick: the margin and the height are the zone (the windows' tops on y 42)"
  has "$(cat "$REPO/src/dwl/config.h")" "outergappx       = 8;" "dwl's outer gap: the doc's 8 (§12)"
  has "$doc" "a 10 × 10 box, the first on x 21" "the doc's first box"; has "$doc" "its last column on x 1898, the first box's mirror" "the doc's arrow"
  has "$css" "#custom-tag1 { margin-left: 13px; }" "the first box on x 21 (the box's 8 and 13)"
  has "$css" "#custom-menu { color: @accent; margin-right: 13px; }" "the arrow's last column on x 1898"
  has "$doc" "its ink on x 923 to 996, the screen's middle" "the doc's clock"
  has "$css" "border: 1px solid @rule;" "the box's border: the thin rule's"; has "$css" "background-color: @ground;" "its ground the windows'"
  lacks "$css" "text-shadow:
" "no keyline"; lacks "$doc" "bar-key" "the doc: no keyline"; lacks "$doc" "the bar's strip" "the doc: no strip"
  for t in dark light; do
    has "$doc" "$(sed -n 's/^@define-color rule *#\([0-9a-f]*\);/\1/p' "$REPO/configs/home/.config/fedokawaii/themes/$t/waybar.css")" "$t: the doc names the border's ink"
  done
}
built_windows() {   # §4, §12: the windows' frame — the doc's numbers in dwl's config and colours
  local doc ch
  doc=$(cat "$DOC"); ch=$(cat "$REPO/src/dwl/config.h")
  has "$doc" "8 px between hairlines — window and window, window and the screen's edge, the bar's" "the doc's gaps"
  has "$ch" "borderpx         = 1;" "a 1 px hairline (§4)"
  has "$ch" "gappx            = 8;" "8 px between windows"
  has "$ch" "outergappx       = 8;" "8 px to the screen's edges and the bar's hairline"
  for t in dark light; do
    eq "$(grep -cE '^(focus|border|urgent) [0-9a-f]{8}$' "$REPO/configs/home/.config/fedokawaii/themes/$t/dwl.colors")" 3 "$t: the three hairlines, RRGGBBAA"
    eq "$(grep -cE '^(shadow1|shadow2|ink|lacquer) ' "$REPO/configs/home/.config/fedokawaii/themes/$t/dwl.colors")" 0 "$t: the rods' inks gone (S232)"
  done
  has "$doc" "the fixed frame (the bar's: square corners, the \`yellow\` stair, no shadow), tiled or floating" "§12: one frame, tiled or floating (S222)"
  has "$(cat "$REPO/src/dwl/dwl.patch")" "+framelayout(int w, int h, int o, struct wlr_box r[4])" "four hairlines, no shadow piece (S222)"
}
built_notices() {   # §4, §9: notices — the doc's numbers in mako's config, the frame in the desktop's mako
  local doc cfg
  doc=$(cat "$DOC"); cfg=$(cat "$REPO/configs/home/.config/mako/config")
  has "$doc" "a panel 47 cells wide (434 px)" "the doc's width"
  has "$cfg" $'\nwidth=434\n' "434 wide"; has "$cfg" $'\nborder-size=1\n' "a 1 px hairline"
  has "$cfg" $'\npadding=20,28,20,29\n' "the panels' pad (S232.2: 20 above and under, 28 at the sides), and its icon's 12 px centred in the icon column's 16 as a panel heading's (x 31 to 42)"; has "$cfg" $'\nmargin=0,0,8,0\n' "8 px to the next, nothing else in the surface (S232: no shadow)"
  # (x02: the surface is the frame and nothing more; the 8 px to the bar and the screen's edge outside it, a layer-shell
  # margin: margin=8 inside it hung a scroll's rods 8 px out from the notice on each side, the right knob off the screen)
  has "$cfg" $'\nouter-margin=8,8,0,0\n' "8 px to the bar and the edge: the right hairline on x 1911, a window's"
  has "$cfg" $'\nhanging-indent=23\n' "the body under the title's words (the icon's 13 px, 10 of air: x 53, a panel heading's name)"
  eq "$(( $(sed -n 's/^height=//p' <<<"$cfg") - 2 - 40 ))" 140 "whole rows: seven of 20"
  for t in dark light; do
    # (S232: the frame of the bar and every window — the hairline in a window's unfocused border, never the accent: a
    # notice never holds the keyboard; the stair in dwl's own ink; no shadow, no brass, critical ones too)
    tm=$(cat "$REPO/configs/home/.config/fedokawaii/themes/$t/mako") dc=$(cat "$REPO/configs/home/.config/fedokawaii/themes/$t/dwl.colors")
    eq "$(grep '^border-color=' <<<"$tm")" "border-color=#$(sed -n 's/^border //p' <<<"$dc")" "$t: the hairline in dwl.colors' border, the one border-color"
    eq "$(grep '^stair-color=' <<<"$tm")" "stair-color=#$(sed -n 's/^stair //p' <<<"$dc")" "$t: the stair in dwl.colors' stair"
    lacks "$tm" "shadow-color" "$t: no shadow"; lacks "$tm" "kanagu-color" "$t: no brass in the notice's corners"
    has "$(cat "$REPO/configs/home/.config/fedokawaii/themes/$t/mako")" "summary-icon-color=#" "$t: the title's icon in its own ink"
    # (v9 §7, F26/F11: the name in ink, its line and the sign muted — no accent at rest; the critical one's seal is its accent)
    m=$(sed -n 's/^C_MUTED=\([0-9a-f]*\).*/\1/p' "$REPO/configs/home/.config/fedokawaii/themes/$t/colors.sh")
    x=$(sed -n 's/^C_TEXT=\([0-9a-f]*\).*/\1/p' "$REPO/configs/home/.config/fedokawaii/themes/$t/colors.sh")
    eq "$(sed -n 's/^\(text-color\|summary-icon-color\)=#//p' "$REPO/configs/home/.config/fedokawaii/themes/$t/mako" | head -2 | tr '\n' ' ')" "$m $m " "$t: the body and the sign muted"
    eq "$(grep -c '^format=<span foreground="#'"$x"'"' "$REPO/configs/home/.config/fedokawaii/themes/$t/mako")" 4 "$t: every title in text"
  done
  has "$(cat "$REPO/src/mako/mako.patch")" '{ "......", "......", "..yyyy", "..yyy.", "..yy..", "..y..." }' "the desktop's mako draws dwl's stair (src/mako/mako.patch)"
  has "$(cat "$REPO/src/dwl/dwl.patch")" 'stair_art[STAIR_N] = { "......", "......", "..yyyy", "..yyy.", "..yy..", "..y..." }' "… the very one dwl draws"
  lacks "$(cat "$REPO/src/mako/mako.patch")" "shadow-color" "the desktop's mako has no shadow"; lacks "$(cat "$REPO/src/mako/mako.patch")" "kanagu" "… and no brass"
}
built_lessons() {   # §7: the page's 88 columns, the pane's 50 (Super+U's), the seal 56 × 56 mirrored, the star a cell
  local k=$REPO/bin/kawa-learn
  has "$(sed -n '/\*\*The lessons\*\*/,/\*\*The prompt\*\*/p' "$DOC")" "a page of 88 columns at most"
  has "$(sed -n '/\*\*The lessons\*\*/,/\*\*The prompt\*\*/p' "$DOC")" "the pane, 50 as Super+U's"
  has "$(cat "$k")" "MEASURE = 88"; has "$(cat "$k")" "PANE = 50"
  python3 -I - "$REPO/docs/lessons/seals.txt" <<'PY' && _ok || _no "the seals: not 56 x 56, or not mirrored"
import sys
seals, cur = {}, None
for row in open(sys.argv[1], encoding="utf-8").read().split("\n"):
    if row.startswith("@"): cur = seals[row[1:]] = []
    elif cur is not None and row: cur.append(row)
assert set(seals) == {"dark", "light", "place"}
for rows in seals.values():
    assert len(rows) == 56 and all(len(r) == 56 and r == r[::-1] and set(r) <= set("#.") for r in rows)
PY
}
for s in "${BUILT[@]}"; do
  case_ "§14 $s: rebuilt to the doc — its numbers in its files"
  "built_$s"
done
done_

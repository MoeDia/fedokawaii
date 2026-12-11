#!/usr/bin/env bash
# tests/static/test_generated.sh — what is made from something else still matches it:
#   · tools/build-themes.py, build-icons.py, build-cursors.py, build-art.py and build-fonts.py (given its
#     sources: FEDOKAWAII_FONT_SOURCES), run on a copy of the repository, write the committed
#     files byte for byte (nobody edited an output by hand, nobody forgot to run them), and
#     build-themes' colour check reads colours, not numbers
#   · every $ICON_… name used anywhere is one icons.sh defines; every icon written into a
#     config as its raw character (yazi's Lua, the bar) is the one its comment names
#   · every @TOKEN@ in configs/home is one theme.sh's render() fills
#   · the help sheet (keybinds.txt, Super+/) says what dwl's config.h binds
. "$(dirname "$0")/../lib/harness.sh"
S=$(cd "$(dirname "$0")" && pwd)
skipped() { printf '  – skipped: %s\n' "$1"; }
sandbox
G=$TMP/gen
copy() { rm -rf "$G"; mkdir -p "$G"; cp -r "$REPO"/{tools,art,configs,bin,src,lib} "$G/"; }
same() {   # same — every file under configs/ of the copy is the repository's, byte for byte
  local d
  d=$(diff -rq "$REPO/configs" "$G/configs" 2>&1)
  if [[ -z $d ]]; then _ok; else while IFS= read -r l; do _no "${l//$G\//copy:}"; done <<<"$d"; fi
}

# ── the generators ───────────────────────────────────────────────────────────────────────
case_ "build-themes.py on a copy: runs, and writes exactly the committed theme files"
copy
(cd "$G" && python3 tools/build-themes.py) >"$TMP/log" 2>&1 && _ok || _no "it failed: $(tail -n 4 "$TMP/log" | tr '\n' ' ')"
same

case_ "build-themes.py's colour check: a stray colour stops it, a number is not a colour"
copy
printf '%s\n' 'C_X=c0ffee                # a colour the palettes do not have' >>"$G/bin/kawa-menu"
(cd "$G" && python3 tools/build-themes.py) >"$TMP/log" 2>&1; rc=$?
eq "$rc" 1 "a colour outside the palettes went through"; has "$(cat "$TMP/log")" "bin/kawa-menu:"
copy
# numbers in the scripts' arithmetic, sizes and sleeps: never read as colours
printf '%s\n' '((t - at < 500000)) && sleep 0.100000' 'n=$((n * 100000))' 'a=( 123456 ) b=( 654321 )' \
  >>"$G/bin/kawa-menu"
(cd "$G" && python3 tools/build-themes.py) >"$TMP/log" 2>&1 && _ok || _no "a number taken for a colour: $(tail -n 3 "$TMP/log" | tr '\n' ' ')"
copy
printf '%s\n' 'C_GROUND=0f0e0c C_X=151515 --color=000000' >>"$G/bin/kawa-menu"   # (all-digit colours too)
(cd "$G" && python3 tools/build-themes.py) >"$TMP/log" 2>&1; rc=$?
eq "$rc" 1 "an all-digit colour after = went through"; has "$(cat "$TMP/log")" "151515 is not a palette colour"

case_ "build-icons.py on a copy: the fonts and icons.sh, byte for byte"
if python3 -c 'import fontTools' 2>/dev/null; then
  copy
  (cd "$G" && python3 tools/build-icons.py) >"$TMP/log" 2>&1 && _ok || _no "it failed: $(tail -n 4 "$TMP/log" | tr '\n' ' ')"
  same
else skipped "python3-fonttools is not installed (dnf install python3-fonttools)"; fi

case_ "build-fonts.py on a copy: Sumi UI, Sumi UI 16 (and Bold) and width.sh's air tables, byte for byte (from FEDOKAWAII_FONT_SOURCES: JF Dot Shinonome 14, 16, 16B, Cozette 1.30.0)"
FS=${FEDOKAWAII_FONT_SOURCES:-}
if python3 -c 'import fontTools, PIL' 2>/dev/null && [[ -n $FS && -f $FS/JF-Dot-Shinonome14.ttf && -f $FS/JF-Dot-Shinonome16.ttf && -f $FS/JF-Dot-Shinonome16B.ttf && -f $FS/CozetteVector.ttf ]]; then
  copy
  for k in ui:14 ui16:16 ui16b:16B; do
    (cd "$G" && python3 tools/build-fonts.py "${k%%:*}" "$FS/JF-Dot-Shinonome${k#*:}.ttf" "$FS/CozetteVector.ttf") >"$TMP/log" 2>&1 \
      && _ok || _no "${k%%:*}: it failed: $(tail -n 4 "$TMP/log" | tr '\n' ' ')"
  done
  for f in configs/setup/fonts/SumiUI.ttf configs/home/.local/share/fonts/SumiUI16{,-Bold}.ttf configs/home/.config/fedokawaii/width.sh; do
    cmp -s "$REPO/$f" "$G/$f" && _ok || _no "$f differs from what build-fonts.py makes"
  done
else skipped "FEDOKAWAII_FONT_SOURCES does not hold the two sources (or python3-fonttools / pillow missing)"; fi

case_ "build-cursors.py on a copy: the pointers, byte for byte"
copy
(cd "$G" && python3 tools/build-cursors.py) >"$TMP/log" 2>&1 && _ok || _no "it failed: $(tail -n 4 "$TMP/log" | tr '\n' ' ')"
same

case_ "build-lockmap.py on a copy: shiro, the ISO's boot art, byte for byte, 640 × 360; the other 7 maps gone with the old lock"
copy
(cd "$G" && python3 -B tools/build-lockmap.py) >"$TMP/log" 2>&1 && _ok || _no "it failed: $(tail -n 4 "$TMP/log" | tr '\n' ' ')"
same
has "$(python3 -c 'import sys; from PIL import Image; print(Image.open(sys.argv[1]).size)' "$REPO/configs/home/.local/share/fedokawaii/dark/lock-map-shiro.png")" "(640, 360)"
[[ $(cd "$REPO/configs/home/.local/share/fedokawaii" && echo */lock-map-*) == dark/lock-map-shiro.png ]] && _ok || _no "a lock map besides shiro is still there"
case_ "the old lock's builders write nothing shipped (build-lock.py and build-heads.py retired, d1d): build-ink.py wants --out"
for t in build-ink; do
  (cd "$REPO" && python3 -B "tools/$t.py") >"$TMP/log" 2>&1 && _no "$t.py ran with no folder" || has "$(cat "$TMP/log")" "required"
done

case_ "build-lock4.py on a copy: the lock (ground, his card's two sides, the box, the dot, the caret, the saver's wall and scene), byte for byte; nothing of the v9 lock left"
copy
(cd "$G" && python3 -B tools/build-lock4.py --out configs/home/.local/share/fedokawaii) >"$TMP/log" 2>&1 && _ok || _no "it failed: $(tail -n 4 "$TMP/log" | tr '\n' ' ')"
same
eq "$(cd "$REPO/configs/home/.local/share/fedokawaii" && echo dark/lock-* dark/saver-*)" "dark/lock-box.png dark/lock-card-back.png dark/lock-card-face.png dark/lock-caret.png dark/lock-dot.png dark/lock-ground.png dark/lock-map-shiro.png dark/saver-scene.txt dark/saver-wall.png"
eq "$(cd "$REPO/configs/home/.local/share/fedokawaii" && echo light/lock-* light/saver-*)" "light/lock-box.png light/lock-card-back.png light/lock-card-face.png light/lock-card-rim.png light/lock-caret.png light/lock-dot.png light/lock-ground.png light/saver-scene.txt light/saver-wall.png"
[[ ! -e $REPO/tools/build-saver.py ]] && _ok || _no "build-saver.py is back"

case_ "build-art.py on a copy: the lock's and the boot's pictures, gtklock's words, byte for byte"
copy
(cd "$G" && python3 tools/build-art.py) >"$TMP/log" 2>&1 && _ok || _no "it failed: $(tail -n 4 "$TMP/log" | tr '\n' ' ')"
same
d=$(diff -rq "$REPO/configs/setup/plymouth" "$G/configs/setup/plymouth" 2>&1
    cmp "$REPO/art/gtklock.mo" "$G/art/gtklock.mo" 2>&1)
eq "${d//$G\//copy:}" "" "the boot splash or gtklock's words differ from build-art.py's"

# ── icons ────────────────────────────────────────────────────────────────────────────────
ICONS=$REPO/configs/home/.config/fedokawaii/icons.sh
case_ "PROJECT_TOP (lib/common.sh) names every entry at the repository's top level (setup's end tells the project's files from yours by it)"
missing=$(cd "$REPO" && . lib/common.sh >/dev/null 2>&1; for e in * .[!.]*; do [[ -e $e && $e != .git ]] || continue; [[ " ${PROJECT_TOP[*]} " == *" $e "* ]] || printf '%s ' "$e"; done)
eq "$missing" "" "top-level entries PROJECT_TOP lacks"
case_ "width.sh's cols counts as the faces draw (tests/menus/cols.py: East Asian W and F two columns, the rest one, marks none)"
cols_bad=""
while IFS= read -r t; do
  a=$(LC_ALL=C bash -c '. "$1"; cols "$2"' _ "$REPO/configs/home/.config/fedokawaii/width.sh" "$t")
  b=$(printf '%s\n' "$t" | python3 -I "$REPO/tests/menus/cols.py")
  [[ $a == "$b" ]] || cols_bad+="[$t] $a≠$b · "
done <<'EOF'
plain ascii text
── launch ──
Super+1…9 → go
Logitech® G Pro™ X — Wireless
写真のバックアップ · Ørsted
مرحبا بالعالم
EOF
eq "$cols_bad" "" "cols and cols.py disagree"
case_ "every \$ICON_… used anywhere is defined in icons.sh"
mapfile -t used < <(cd "$REPO" && grep -rhoE '\bICON_[A-Z0-9_]*[A-Z0-9]\b' bin configs/setup lib configs src setup.sh theme.sh \
  verify.sh check.sh fedokawaii.sh --exclude=icons.sh | sort -u)
((${#used[@]} > 30)) && _ok || _no "only ${#used[@]} icon names found"
for n in "${used[@]}"; do
  grep -q "^$n=" "$ICONS" && _ok || _no "$n is used but icons.sh does not define it"
done

case_ "an icon written as its raw character is a Sumi Icons one (or one of its fixed cells), and the one its comment names"
out=$(python3 - "$REPO" <<'EOF'
import pathlib, re, sys
repo = pathlib.Path(sys.argv[1])
icons = {}
for ln in (repo / "configs/home/.config/fedokawaii/icons.sh").read_text().splitlines():
    m = re.match(r"(ICON_\w+)=\$'((?:\\x[0-9a-f]{2})+)'", ln)
    if m:
        s = bytes.fromhex(m.group(2).replace("\\x", "")).decode()
        if len(s) == 1:          # (ICON_BAR_* are an icon plus its spacers: not one glyph)
            icons[m.group(1)] = ord(s)
by_cp = {v: k for k, v in icons.items()}
# (and the whole terminal cells at fixed places, tools/build-icons.py CELLS: art/icons.txt's cp=, the keycaps' middles)
for m in re.finditer(r"^@([\w-]+) .*\bcp=([0-9A-F]{5})", (repo / "art/icons.txt").read_text(), re.M):
    by_cp[int(m.group(2), 16)] = m.group(1)
by_cp.update({0xFF000 + c: f"key-{c:02x}" for c in range(0x20, 0x7F)})
by_cp.update({0xFF01B: "key-super", 0xFF01C: "key-shift"})   # (the keycaps' Super and Shift middles: panel-art's pictures)
bad = []
def pua(cp): return 0xF0000 <= cp <= 0xFFFFD
for f in sorted((repo / "configs").rglob("*")):
    if not f.is_file() or f.suffix in (".ttf", ".woff2", ".png", ".xpm") or "/cursors/" in str(f) or f.name == "icons.sh":
        continue
    text = f.read_text(errors="replace")
    rel = f.relative_to(repo)
    for n, ln in enumerate(text.splitlines(), 1):
        cps = [ord(c) for c in ln if pua(ord(c))]                               # raw UTF-8
        cps += [0x10000 + ((int(a, 16) - 0xD800) << 10) + (int(b, 16) - 0xDC00)   # JSON's \uD8xx\uDCxx
                for a, b in re.findall(r"\\u(D[89AB][0-9A-F]{2})\\u(D[C-F][0-9A-F]{2})", ln, re.I)]
        for esc in re.findall(r'"((?:\\\d{1,3}){4})"', ln):                      # Lua's "\243\190\128\177"
            cps.append(ord(bytes(int(x) for x in esc.split("\\")[1:]).decode()))
        for cp in cps:
            if pua(cp) and cp not in by_cp:
                bad.append(f"{rel}:{n}: U+{cp:X} is no icon of icons.sh")
        # "Sumi Icons: drive (U+FE048)": that name, that character
        for name, cp in re.findall(r"Sumi Icons: ([\w -]+?) \(U\+([0-9A-F]+)\)", ln):
            key = "ICON_" + name.strip().upper().replace(" ", "_").replace("-", "_")
            if icons.get(key) != int(cp, 16):
                bad.append(f"{rel}:{n}: {name} is U+{icons.get(key, 0):X} in icons.sh, the comment says U+{cp}")
            if cps and cps[0] != int(cp, 16):
                bad.append(f"{rel}:{n}: the character is U+{cps[0]:X}, the comment says U+{cp}")
print("\n".join(bad))
EOF
)
eq "$out" ""
case_ "the bar's icons are the ones its comments name"
bar() { python3 -B -c 'import json,sys; sys.path.insert(0,sys.argv[1]); import parsecheck as p
c=json.loads(p.strip_jsonc(open(sys.argv[2]).read())); print(eval(sys.argv[3]))' "$S" "$REPO/configs/home/.config/waybar/config.jsonc" "$1"; }
# shellcheck source=/dev/null
icon() { (. "$ICONS"; printf '%s' "${!1}"); }
# (the bar's glyphs are drawn by its scripts, from icons.sh: tests/session/test_bar.sh runs them)
eq "$(bar 'c["custom/menu"]["exec"]') | $(bar 'c["custom/volume"]["exec"]')" \
   "kawa-bar menu | kawa-volume bar" "the arrow and the volume: their scripts"
for n in ICON_VOL_0 ICON_VOL_1 ICON_VOL_2 ICON_VOL_3 ICON_VOL_4 ICON_VOL_MUTE; do has "$(cat "$REPO/bin/kawa-volume")" "\$$n" "kawa-volume draws $n"; done
lacks "$(grep -v '^ *//' "$REPO/configs/home/.config/waybar/config.jsonc")" '\uDBB8' "no glyph written into the config itself"

# ── tokens ───────────────────────────────────────────────────────────────────────────────
case_ "every @TOKEN@ in configs/home is one theme.sh's render() fills"
fills=$(sed -n '/^render() {/,/^}/p' "$REPO/theme.sh" | grep -oE '@[A-Z][A-Z0-9_]*@' | sort -u)
for t in @HOME@ @UID@ @MONITOR_HZ@; do has "$fills" "$t" "render() does not fill $t"; done
# (@DEFAULT_AUDIO_SINK@ and its kin are wpctl's own names, not tokens)
while IFS=: read -r f n tok; do
  [[ $tok == @DEFAULT_AUDIO_SINK@ || $tok == @DEFAULT_AUDIO_SOURCE@ || $tok == @DEFAULT_SINK@ || $tok == @DEFAULT_SOURCE@ ]] && continue
  grep -qxF -- "$tok" <<<"$fills" && _ok || _no "${f#"$REPO"/}:$n: $tok is never filled in"
done < <(grep -rnoE '@[A-Z][A-Z0-9_]*@' "$REPO/configs/home" --exclude='*.ttf' --exclude='*.png' --exclude='*.six')
case_ "@MPV_SCALING@ stands on a line of its own (render() replaces only a whole line)"
while IFS=: read -r f n line; do
  [[ $line == @MPV_SCALING@ ]] && _ok || _no "${f#"$REPO"/}:$n: $line"
done < <(grep -rn '@MPV_SCALING@' "$REPO/configs/home")
case_ "the tests' render (harness config) fills the same tokens as theme.sh"
hf=$(sed -n '/^config() {/,/^}/p' "$REPO/tests/lib/harness.sh" | grep -oE '@[A-Z][A-Z0-9_]*@' | sort -u)
eq "$hf" "$fills"

# ── the help sheet ───────────────────────────────────────────────────────────────────────
case_ "keybinds.txt (Super+/) says what src/dwl/config.h binds, and nothing it does not"
out=$(python3 "$S/keybinds.py" "$REPO")
while IFS= read -r ln; do [[ -n $ln ]] && _no "$ln"; done <<<"$out"
eq "$out" ""
case_ "… and the check is not blind: a key the sheet promises but dwl lacks is caught"
mkdir -p "$TMP/kb/src/dwl" "$TMP/kb/configs/home/.config/fedokawaii"
cp "$REPO/fedokawaii.conf" "$TMP/kb/"
grep -v 'XKB_KEY_Print,             spawn,            SHCMD("kawa-screenshot full")' "$REPO/src/dwl/config.h" >"$TMP/kb/src/dwl/config.h"
cp "$REPO/configs/home/.config/fedokawaii/keybinds.txt" "$TMP/kb/configs/home/.config/fedokawaii/"
has "$(python3 "$S/keybinds.py" "$TMP/kb")" "Shift+Print"
cp "$REPO/src/dwl/config.h" "$TMP/kb/src/dwl/config.h"
grep -v '^Super+Q ' "$REPO/configs/home/.config/fedokawaii/keybinds.txt" >"$TMP/kb/configs/home/.config/fedokawaii/keybinds.txt"
has "$(python3 "$S/keybinds.py" "$TMP/kb")" "config.h binds Super+q, the help sheet never says so"

case_ "Firefox's userChrome.css: each mode's block holds that mode's palette colours (and the shared ones S233 gives it: the band, the inset, the frames' rule), and no other colour; its menus, its urlbar's results and its selected words on the band"
out=$(python3 - "$REPO" <<'PY'
import importlib.util, re, sys, pathlib
r = pathlib.Path(sys.argv[1])
s = importlib.util.spec_from_file_location("b", r / "tools/build-themes.py"); b = importlib.util.module_from_spec(s); s.loader.exec_module(b)
css = (r / "configs/home/.config/fedokawaii/firefox/userChrome.css").read_text()
for m in ("light", "dark"):
    blk = re.search(r"prefers-color-scheme: %s\) \{(.*?)\n\}" % m, css, re.S).group(1)
    got = set(re.findall(r"#([0-9a-f]{6})", blk)); allow = set(b.P[m].values()) | set(b.FAMILY[m].values()) | {b.RULE[m]}
    for c in sorted(got - allow): print(f"{m}: #{c} is not in the {m} palette")
    for k in ("ground", "surface", "text", "accent"):
        if b.P[m][k] not in got: print(f"{m}: the palette's {k} is missing")
    band, tos = b.FAMILY[m]["band"], b.P[m]["text_on_select"]
    if f"--urlbarview-background-color-selected: #{band} !important;" not in blk: print(f"{m}: the urlbar's chosen result is not on the band")
    if not re.search(rf"menuitem\[_moz-menuactive\]:not\(\[disabled\]\) \{{ background-color: #{band} !important; color: #{tos} !important; \}}", blk):
        print(f"{m}: a menu's row under the keys is not on the band")
    if not re.search(rf"menupopup, panel \{{[^}}]*--panel-border-radius: 0px !important;[^}}]*--panel-border-color: #{b.RULE[m]} !important;", blk):
        print(f"{m}: menus and panels are not square in the frames' rule")
PY
)
while IFS= read -r ln; do [[ -n $ln ]] && _no "$ln"; done <<<"$out"
eq "$out" ""
case_ "Firefox's lines are a separator's edge2 in both modes (cp4d, cp4's sheet: the tab strip's line and the status panel's edge were Firefox's system colour ThreeDShadow, the chrome/content line edge), the status panel square (§4), and its selected tab casts no shadow (light drew one)"
out=$(python3 - "$REPO" <<'PY'
import importlib.util, re, sys, pathlib
r = pathlib.Path(sys.argv[1])
s = importlib.util.spec_from_file_location("b", r / "tools/build-themes.py"); b = importlib.util.module_from_spec(s); s.loader.exec_module(b)
css = (r / "configs/home/.config/fedokawaii/firefox/userChrome.css").read_text()
for m in ("light", "dark"):
    blk = re.search(r"prefers-color-scheme: %s\) \{(.*?)\n\}" % m, css, re.S).group(1)
    e2 = b.P[m]["edge2"]
    for v in ("--tabs-navbar-separator-color", "--chrome-content-separator-color"):
        if not re.search(rf"{v}: #{e2} !important;", blk): print(f"{m}: {v} is not edge2 #{e2}")
    if not re.search(rf"#statuspanel-label \{{[^}}]*border-color: #{e2} !important", blk): print(f"{m}: the status panel's edge is not edge2")
    if not re.search(r"#statuspanel-label \{[^}]*border-radius: 0 !important", blk): print(f"{m}: the status panel keeps Firefox's rounded corner (§4: never rounded)")
    if "--tab-box-shadow-selected: none !important;" not in blk: print(f"{m}: the selected tab still casts a shadow")
PY
)
while IFS= read -r ln; do [[ -n $ln ]] && _no "$ln"; done <<<"$out"
eq "$out" ""
case_ "Firefox's userChrome.css sets only variables the installed Firefox reads (its own omni.ja, var(--NAME…)): a renamed one leaves Firefox's grey (B4 G3-04: --toolbar-bgcolor and --tab-selected-bgcolor, read by Firefox 160 nowhere)"
fxo=$(ls /usr/lib64/firefox/browser/omni.ja /usr/lib64/firefox/omni.ja 2>/dev/null)
if [[ -z $fxo ]]; then _ok; else
  # (Mozilla's omni.ja is a jar unzip reads and Python's zipfile does not)
  out=$(comm -23 <(grep -oE '^\s*--[A-Za-z-]+:' "${UC:-$REPO/configs/home/.config/fedokawaii/firefox/userChrome.css}" | tr -d ' :' | sort -u) \
    <(for j in $fxo; do unzip -p "$j" '*.css' 2>/dev/null; done | grep -oE 'var\(--[A-Za-z-]+' | cut -c5- | sort -u) | sed 's/$/ is read by no stylesheet of this Firefox/')
  while IFS= read -r ln; do [[ -n $ln ]] && _no "$ln"; done <<<"$out"
  eq "$out" ""
fi

case_ "Sumi Icons Term's whole-cell glyphs fill the 10 px cell (F6, F29, row cp5): laid cell by cell as a terminal does, a text screen's pop-up ring is closed (its four lines unbroken, its corners square: frame A, S233) with the stair a pixel inside each corner, and a key whole (its top line and foot from end to end on rows 2, 17, 18: the panels' cap)"
out=$(python3 -I - "$REPO/configs/home/.local/share/fonts/SumiIconsTerm.ttf" <<'PY'
import sys
from PIL import Image, ImageDraw, ImageFont
f = ImageFont.truetype(sys.argv[1], 16)
def lay(lines):
    im = Image.new("L", (10 * len(lines[0]), 20 * len(lines)), 0)
    g = ImageDraw.Draw(im)
    for j, cps in enumerate(lines):
        for i, c in enumerate(cps):
            g.text((10 * i, 20 * j), chr(c), font=f, fill=255)
    return im
def runs(px):        # (the runs of ink along a line of pixels: their count)
    return sum(1 for a, b in zip([0] + px, px) if b and not a)
ring = lay([[0xFF003, 0xFF017, 0xFF004, 0xFF018, 0xFF005], [0xFF006] + [0x20] * 3 + [0xFF007],
            [0xFF008, 0xFF019, 0xFF009, 0xFF01A, 0xFF00A]])
W, H = ring.size
rows = [y for y in range(H) if sum(ring.getpixel((x, y)) > 127 for x in range(W)) > W // 2]
cols = [x for x in range(W) if sum(ring.getpixel((x, y)) > 127 for y in range(H)) > H // 2]
bad = []
for y in rows:
    if runs([ring.getpixel((x, y)) > 127 for x in range(W)]) != 1:
        bad.append(f"ring row {y} broken")
for x in cols:
    if runs([ring.getpixel((x, y)) > 127 for y in range(H)]) != 1:
        bad.append(f"ring column {x} broken")
if len(rows) != 2 or len(cols) != 2:
    bad.append(f"ring: {len(rows)} lines across, {len(cols)} down (spec 2 and 2)")
else:
    (t, b), (l, r) = rows, cols
    for cx, cy, sx, sy in ((l, t, 1, 1), (r, t, -1, 1), (l, b, 1, -1), (r, b, -1, -1)):
        if ring.getpixel((cx, cy)) < 128:
            bad.append(f"ring corner {cx},{cy} cut (frame A: square)")
        for j, n in enumerate((4, 3, 2, 1)):     # (the windows' stair: rows of 4, 3, 2, 1 from 2,2 of the corner)
            got = [ring.getpixel((cx + sx * (2 + i), cy + sy * (2 + j))) > 127 for i in range(6)]
            if got != [True] * n + [False] * (6 - n):
                bad.append(f"ring stair at {cx},{cy} row {j}: {got}")
key = lay([[0xFF001, 0xFF000 + ord("k"), 0xFF000 + ord("e"), 0xFF000 + ord("y"), 0xFF002]])
for y in (2, 17, 18):
    if runs([key.getpixel((x, y)) > 127 for x in range(key.width)]) != 1:
        bad.append(f"key row {y} broken")
chord = lay([[0xFF001, 0xFF01B, 0xFF000 + ord("+"), 0xFF01C, 0xFF002]])   # (super+shift: one tile, their pictures)
for y in (2, 17, 18):
    if runs([chord.getpixel((x, y)) > 127 for x in range(chord.width)]) != 1:
        bad.append(f"chord row {y} broken")
for cell, w in ((1, 8), (3, 7)):                # (the pictures' ink on rows 6–13, centred in their cells)
    ys = [y for y in range(3, 17) if any(chord.getpixel((10 * cell + x, y)) > 127 for x in range(10))]
    if (ys[0], ys[-1]) != (6, 13 if cell == 1 else 12):
        bad.append(f"chord cell {cell}: picture rows {ys[0]}–{ys[-1]}")
ink = [x for x in range(key.width) if any(key.getpixel((x, y)) > 127 for y in range(20))]
if (ink[0], ink[-1]) != (7, 42):
    bad.append(f"key from x {ink[0]} to {ink[-1]} (spec 7 to 42: sides on x 7 of the left cell, x 2 of the right)")
print("; ".join(bad) or "whole")
PY
)
eq "$out" whole

case_ "the panels' pointer, caret and switch as whole cells (S233 canon 4, 6, 7; kawa-panel cursor(), field, switch()): the 5 × 9 triangle tip right on rows 6–14, the caret 2 × 16 on rows 2–17 (the lock's, S246.6), the 18 × 9 outline from x 1 with its 5 × 5 knob filled right (on) or hollow left (off); the well's three rows (S249): its top line on row 14 with the walls down from it on x 0 of the first cell and x 9 of the last, the walls whole on the row typed on, the bottom line on row 5 of the row under, square corners, no stair"
out=$(python3 -I - "$REPO/configs/home/.local/share/fonts/SumiIconsTerm.ttf" <<'PY'
import sys
from PIL import Image, ImageDraw, ImageFont
f = ImageFont.truetype(sys.argv[1], 16)
def px(cps):
    im = Image.new("L", (10 * len(cps), 20), 0)
    g = ImageDraw.Draw(im)
    for i, c in enumerate(cps):
        g.text((10 * i, 0), chr(c), font=f, fill=255)
    return {(x, y) for x in range(im.width) for y in range(20) if im.getpixel((x, y)) > 127}
box = lambda x0, y0, w, h: {(x, y) for x in range(x0, x0 + w) for y in range(y0, y0 + h)}
frame = lambda x0, y0, w, h: box(x0, y0, w, h) - box(x0 + 1, y0 + 1, w - 2, h - 2)
want = {"pointer": ([0xFF011], {(3 + i, 6 + j) for j in range(9) for i in range(min(j, 8 - j) + 1)}),
        "caret": ([0xFF012], box(1, 2, 2, 16)),
        "well top": ([0xFF082, 0xFF083, 0xFF086], box(0, 14, 30, 1) | box(0, 14, 1, 6) | box(29, 14, 1, 6)),
        "well walls": ([0xFF087, 0x20, 0xFF088], box(0, 0, 1, 20) | box(29, 0, 1, 20)),
        "well bottom": ([0xFF089, 0xFF08A, 0xFF08D], box(0, 5, 30, 1) | box(0, 0, 1, 6) | box(29, 0, 1, 6)),
        "switch on": ([0xFF013, 0xFF014], frame(1, 6, 18, 9) | box(12, 8, 5, 5)),
        "switch off": ([0xFF015, 0xFF016], frame(1, 6, 18, 9) | frame(3, 8, 5, 5))}
bad = [k for k, (cps, w) in want.items() if px(cps) != w]
print("; ".join(bad) or "as the panels")
PY
)
eq "$out" "as the panels"

done_

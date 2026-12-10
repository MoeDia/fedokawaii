#!/usr/bin/env bash
# tests/static/test_contrast.sh — what is selected or highlighted stands out (the owner, 2026-10-27
# 19:19: "a highlighted row's contents are not contrasty enough"): tools/contrast.py measures every
# such state of every surface, both themes, from the files the desktop ships — the words on the
# lacquer ≥ 7 : 1, icons and matched letters ≥ 4.5, a large glyph or a meter's level ≥ 3; by APCA
# too (--apca: every role's words on the grounds, Lc 75 / 60 / 45 / 30) — and the surfaces that
# draw by colour name (quick settings) still use the names it measures.
. "$(dirname "$0")/../lib/harness.sh"
sandbox

case_ "tools/contrast.py: every pair at or over its threshold, both themes"
out=$(python3 -I "$REPO/tools/contrast.py" 2>&1); rc=$?
eq "$rc" 0 "$(grep '✘' <<<"$out" | head -5)"
has "$out" "0 under their threshold"
# (both themes, every surface it knows: a parser that silently read nothing would pass)
eq "$(grep -c '^✔ dark ' <<<"$out")" "$(grep -c '^✔ light ' <<<"$out")" "dark and light measured alike"
(( $(grep -c '^✔ ' <<<"$out") >= 40 )) && _ok || _no "fewer pairs than the surfaces have: $(tail -1 <<<"$out")"

case_ "it fails a pair under its threshold (a selected row's words back on the vermilion)"
G=$TMP/copy; mkdir -p "$G"; cp -r "$REPO"/{tools,configs,bin} "$G/"
# (never the bytecode with it: a fresh checkout and its copy can share an mtime second, and Python would
# then run the copied wada-palette.pyc, not the changed source: the mutation unseen)
rm -rf "$G/tools/__pycache__"
sed -i 's/fg+:25:regular,bg:-1,bg+:24/fg+:17:regular,bg:-1,bg+:16/' "$G/configs/home/.config/fedokawaii/fzf.opts"
out=$(python3 -I "$G/tools/contrast.py" --quiet 2>&1); rc=$?
eq "$rc" 1 "a 5.1 : 1 row passed"
has "$out" "the row under the cursor: its words"

case_ "it fails the prompt's accent gone back to the plain vermilion (foot's 26 dark eb5324: a code's words under 7 : 1)"
sed -i '/^\[colors-dark\]/,/^\[/s/^26=.*/26=eb5324/' "$G/configs/home/.config/foot/foot.ini"
out=$(python3 -I "$G/tools/contrast.py" --quiet 2>&1); rc=$?
eq "$rc" 1 "the prompt's code at 4.9 : 1 passed"
has "$out" "a failure's code on the ground"

case_ "tools/contrast.py --apca: every role and pair at its APCA level, both themes (T19m: light words on sumi)"
out=$(python3 -I "$REPO/tools/contrast.py" --apca --quiet 2>&1); rc=$?
eq "$rc" 0 "$(grep '✘' <<<"$out" | head -5)"
has "$out" "APCA: 0 under their level"
has "$out" "◇ light"     # (the seal's black numeral: measured, kept by his word)

case_ "it fails the dark words back at their old lightness (text Lc 68, under 75)"
G2=$TMP/copy2; mkdir -p "$G2"; cp -r "$REPO"/{tools,configs,bin} "$G2/"; rm -rf "$G2/tools/__pycache__"
sed -i 's/p\["text"\] = mix("Ecru", "Ivory Buff", 0.90/p["text"] = mix("Ecru", "Ivory Buff", 0.45/' "$G2/tools/wada-palette.py"
out=$(python3 -I "$G2/tools/contrast.py" --apca --quiet 2>&1); rc=$?
eq "$rc" 1 "the dark text at Lc 68 passed"
has "$out" "text on ground"

case_ "…and it fails word inks too close to tell apart (strong back at Lc 88: 10 over text, the step is 15)"
G3=$TMP/copy3; mkdir -p "$G3"; cp -r "$REPO"/{tools,configs,bin} "$G3/"; rm -rf "$G3/tools/__pycache__"
sed -i 's/p\["strong"\] = w("Sulpher Yellow", "dark.strong")/p["strong"] = mix("Ivory Buff", "Sulpher Yellow", 0.55, "dark.strong")/' "$G3/tools/wada-palette.py"
out=$(python3 -I "$G3/tools/contrast.py" --apca --quiet 2>&1); rc=$?
eq "$rc" 1 "a 10-Lc step passed"
has "$out" "strong over text"

case_ "every menu's selected row on the band (S233 canon 4: select is the band), its pointer U+FF011: fzf's bg+ 24 (select), fg+ 25 (text_on_select), pointer 16 (accent), every other ink its own (no :strip); a marked row on the band too (no second fill)"
has "$(cat "$REPO/configs/home/.config/fedokawaii/fzf.opts")" "fg+:25:regular,bg:-1,bg+:24"
has "$(cat "$REPO/configs/home/.config/fedokawaii/fzf.opts")" "pointer:16"
has "$(cat "$REPO/configs/home/.config/fedokawaii/fzf.opts")" "--pointer='"$'\U000FF011'"'"
has "$(cat "$REPO/configs/home/.config/fedokawaii/fzf.opts")" "selected-bg:24"
lacks "$(cat "$REPO/configs/home/.config/fedokawaii/fzf.opts")" "--margin" "no margin of fzf's (S233 canon 10: foot's pad is the paper)"
eq "$(sed -n 's/^select=//p' "$REPO/configs/home/.config/fedokawaii/themes/dark/panel.conf") $(sed -n 's/^select=//p' "$REPO/configs/home/.config/fedokawaii/themes/light/panel.conf")" \
   "$(sed -n 's/^band=//p' "$REPO/configs/home/.config/fedokawaii/themes/dark/panel.conf") $(sed -n 's/^band=//p' "$REPO/configs/home/.config/fedokawaii/themes/light/panel.conf")" "select is the band, both moods"
lacks "$(cat "$REPO/configs/home/.config/fedokawaii/fzf.opts")" ":strip"

case_ "quick settings' cursor draws with the names contrast.py measures"
src=$(cat "$REPO/bin/kawa-panel")
has "$src" '"label": "strong" if pressed else "text_on_select"'
has "$src" '"glyph": "strong" if pressed else "text_on_select"'
has "$src" '"edge": "select_edge" if bare'
lacks "$src" '"fill": "accent", "frame": None'

done_

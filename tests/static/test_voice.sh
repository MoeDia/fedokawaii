#!/usr/bin/env bash
# tests/static/test_voice.sh — one voice (S206.3a): every string the desktop shows uses the glossary's word for a thing,
# never one the glossary says never to (docs/design-system.md §16), and no label starts with a capital (§2: words are
# lower case, proper names keep theirs) — tools/voice.py reads the strings; and the light muted and faint the 7 : 1
# rule asked for (S206.3b) stay where tools/contrast.py and tools/text-contrast.py measured them.
. "$(dirname "$0")/../lib/harness.sh"
sandbox

case_ "tools/voice.py: no shown string off the glossary, no capitalised label"
out=$(python3 -I "$REPO/tools/voice.py" 2>&1); rc=$?
eq "$rc" 0 "$(grep '✘' <<<"$out" | head -5)"
has "$out" "0 off the glossary or capitalised"
n=$(grep -o '^[0-9]* shown strings' <<<"$out" | cut -d' ' -f1)
(( ${n:-0} >= 1500 )) && _ok || _no "it read only ${n:-0} strings: the corpus came back short"
g=$(grep -o '[0-9]* glossary words' <<<"$out" | cut -d' ' -f1)
(( ${g:-0} >= 25 )) && _ok || _no "the glossary read ${g:-0} rows of §16"

case_ "it fails a planted synonym, a capital, and keeps a word that only looks like one"
G=$TMP/copy; mkdir -p "$G"; cp -r "$REPO"/{tools,configs,bin,docs} "$G/"
printf '%s\n' '#!/usr/bin/env bash' 'notify-send -- "a notification for you" "it says hello"' 'say "Open the files now"' \
  'say "the pin is a tactic in chess"' >"$G/bin/kawa-planted"
out=$(python3 -I "$G/tools/voice.py" 2>&1); rc=$?
eq "$rc" 1 "a planted synonym passed"
has "$out" "bin/kawa-planted:2: 'notification' (the glossary's word: 'notice')"
has "$out" "bin/kawa-planted:3: a capital"
lacks "$out" "bin/kawa-planted:4"      # (PIN is the glossary's in capitals; the chess pin is a word of its own)

case_ "the help sheet: what a key does in the glossary's words (Super+Shift+N clears the notices)"
grep -q '^Super+Shift+N  *clear the notices$' "$REPO/configs/home/.config/fedokawaii/keybinds.txt" && _ok || _no "the help sheet's Super+Shift+N"

case_ "the torrents' times: the SI's symbols in the column and the words alike (O20: '5 m' and '5 min left')"
out=$(cd "$REPO/configs/home/.local/lib/fedokawaii" && python3 -I -c "
import runpy; g = runpy.run_path('kawa-torrents/common.py')
print(*[g['eta'](v) for v in (45, 750, 11400, 86399, 200000)], sep='|')
print(*[g['duration'](v) for v in (45, 750, 11400, 10800, 200000)], sep='|')")
eq "$out" $'45 s|12 min|3.2 h|1 d|2 d\n45 s|12 min|3 h 10 min|3 h|2 d'

case_ "the light words at 7 : 1 (S206.3b, S225.15): muted and faint from text → ground, then lifted to 9 and 7 : 1; the palette's one truth"
grep -q 'p\["muted"\] = mix(p\["text"\], p\["ground"\], 0.20, "light.muted")' "$REPO/tools/wada-palette.py" && _ok || _no "light muted"
grep -q 'p\["faint"\] = mix(p\["text"\], p\["ground"\], 0.50, "light.faint")' "$REPO/tools/wada-palette.py" && _ok || _no "light faint"
grep -q '"light": (("muted", "text", 9.0), ("faint", "text", 7.0)' "$REPO/tools/wada-palette.py" && _ok || _no "light muted and faint lifted (S225.15)"
grep -q "^@define-color faint  *#$(sed -n 's/^C_FAINT=//p' "$REPO/configs/home/.config/fedokawaii/themes/light/colors.sh");" "$REPO/configs/home/.config/fedokawaii/themes/light/waybar.css" && _ok || _no "the bar's faint not rebuilt"

done_

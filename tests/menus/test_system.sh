#!/usr/bin/env bash
# tests/menus/test_system.sh — kawa-system (Super+U): the menu's lines (the panel's format, in the
# family) and what each choice starts (the system's screen, the lessons, typing, chess and the play
# world are stand-ins).
. "$(dirname "$0")/../lib/harness.sh"
. "$(dirname "$0")/lib.sh"

setup() {
  menus_sandbox
  stub fedokawaii; stub kawa-warm; stub kawa-term; stub kawa-chess; stub kawa-asobi
}
. "$REPO/configs/home/.config/fedokawaii/icons.sh"
T=$'\t'

case_ "the menu, in the family (v9-spec 4, S154.5: few choices): update, undo last update / learn, typing, chess, play — a row each with its sign and its own letter, two groups; nothing about power; centred"
setup; answer esc; rc 0 kawa-system
eq "$(fz_rows | tr '\n' '|')" "row$T$ICON_SIGN_UPDATE_BAR${T}update$T$T${T}u|row$T$ICON_SIGN_UNDO_BAR${T}undo last update$T$T${T}n||row$T$ICON_SIGN_LEARN_BAR${T}learn$T$T${T}l|row$T$ICON_SIGN_TYPING_BAR${T}typing$T$T${T}t|row$T$ICON_SIGN_CHESS_BAR${T}chess$T$T${T}c|row$T$ICON_SIGN_PLAY_BAR${T}play$T$T${T}p|"
eq "$(fz_arg family)" set "in the family"; eq "$(fz_arg index)" set; eq "$(fz_arg drop)" "" "centred"; eq "$(fz_arg dim)" ""
lacks "$(fz_rows)" "power"; lacks "$(fz_rows)" "shut"
not_called '^(fedokawaii|kawa-warm|kawa-term|kawa-chess|kawa-asobi)' "(Esc: nothing started)"
case_ "no two rows share a letter, none is the cursor's (h j k l … but learn's own l: a menu's letters choose)"
eq "$(fz_rows | cut -f6 | grep . | sort | uniq -d)" ""
case_ "a name fits its row (22 letters of the face from the label's column to the controls' edge)"
while IFS=$T read -r _ _ name _; do ((${#name} <= 22)) && _ok || _no "$name"; done < <(fz_rows | grep .)

act() { setup; answer "pick $1"; kawa-system; }
case_ "update: the update in a window of its own (S179.4: no five-tab screen)"
act update; eq "$(grep -E '^(fedokawaii|kawa-warm)' "$CALLS" | tr '\n' '|')" "fedokawaii --job update|"
case_ "undo last update: the snapshots in a window of its own"
act "undo last update"; eq "$(grep -E '^(fedokawaii|kawa-warm)' "$CALLS" | tr '\n' '|')" "fedokawaii --job snapshots|"
case_ "learn, typing, chess, play: each as its launcher entry starts it"
act learn; called '^kawa-term --app kawa-learn lessons kawa-learn$'
act typing; called '^kawa-term --float --once typing --dialog typing 81x39 -- kawa-typing$'
act chess; called '^kawa-chess --window$'
act play; called '^kawa-asobi --window$'
for e in learn:'--app kawa-learn lessons' typing:'--float --once typing --dialog typing 81x39 --' chess:'kawa-chess --window' asobi:'kawa-asobi --window'; do
  has "$(grep '^Exec=' "$REPO/configs/home/.local/share/applications/kawa-${e%%:*}.desktop")" "${e#*:}" "${e%%:*}: the entry's own command"
done
case_ "…and none of the four is in the launcher any more (S154.8: they are here): its entry kept, not listed"
for e in learn typing chess asobi; do
  grep -q '^NoDisplay=true$' "$REPO/configs/home/.local/share/applications/kawa-$e.desktop" && _ok || _no "kawa-$e.desktop is still listed"
done
case_ "--help: what it is, exit 0; anything else: exit 2, no menu"
setup; has "$(kawa-system --help)" "update, undo last update / learn, typing, chess,"; rc 0 kawa-system --help
rc 2 kawa-system now; eq "$(fz_n)" 0

case_ "su1: nothing on screen, in a notice or in --help sends you to a row Super+U does not have (its rows: bin/kawa-system)"
rows=$(sed -n 's/^line row "[^"]*" "\{0,1\}\([a-z ]*\)"\{0,1\} "" "" [a-z]$/\1/p' "$REPO/bin/kawa-system" | sed 's/ *$//' | paste -sd'|')
eq "$rows" "update|undo last update|learn|typing|chess|play" "the rows read"
astray() { grep -rnoE '(^|[^+])Super\+U\*{0,2} (→|->) ?[A-Za-z][A-Za-z ,]*' "$@" | grep -vE "Super\+U\*{0,2} (→|->) ?($rows)\b"; }
got=$(cd "$REPO" && astray bin configs lib setup.sh theme.sh verify.sh fedokawaii.sh README.md docs/lessons docs/fedokawaii-guide.md)
eq "$got" "" "a row that is not there: $(head -3 <<<"$got")"
printf 'the system before it: Super+U → snapshots\n' >"$TMP/w"; [[ -n $(astray "$TMP/w") ]] && _ok || _no "the old words pass"

done_

#!/usr/bin/env bash
# tests/static/test_launcher_names.sh — every launcher line the desktop ships shows whole: an entry's Name fits
# the launcher's row (kawa-panel LAUNCH_W, the letters after the icon), so no line is cut at a word and loses
# its sense (n09: a long name showed cut at a word, its words gone).
. "$(dirname "$0")/../lib/harness.sh"

case_ "the launcher's row holds a name of N letters (kawa-panel says so)"
n=$(sed -nE 's/^LAUNCH_W = .*# [0-9]+: its content, a name of ([0-9]+) letters after the icon.*/\1/p' "$REPO/bin/kawa-panel")
[[ $n =~ ^[0-9]+$ ]] && _ok || _no "no 'a name of N letters' at LAUNCH_W in bin/kawa-panel"

case_ "every shipped launcher entry's Name fits it"
long=""
for f in "$REPO"/configs/home/.local/share/applications/*.desktop; do
  name=$(sed -n 's/^Name=//p' "$f" | head -n 1)
  ((${#name} <= ${n:-0})) || long+="${f##*/}: \"$name\" (${#name} letters)"$'\n'
done
[[ -z $long ]] && _ok || _no "longer than the row's ${n:-?} letters:
$long"

done_

#!/usr/bin/env bash
# tests/regress/test_counts.sh — what he asked for by number (r24-20, r27-dec-4f).
# Counted in the files that make it.
. "$(dirname "$0")/lib.sh"

case_ "the wallpapers (S246.1): the ten real cards in each mood, nothing of the project's own (no toolkit picture)"
L="$REPO/configs/home/.local/share/fedokawaii/wallpapers.list"
d=$(grep -cE '^dark ' "$L"); l=$(grep -cE '^light ' "$L"); n=$((d + l))
((d == 10 && l == 10)) && _ok || _no "dark $d, light $l: ten each"
! grep -qE '^(dark|light) .*toolkit:' "$L" && _ok || _no "a toolkit picture in the list"
! awk '$1 == "dark" || $1 == "light" { print $4 }' "$L" | grep -qv '^fit$' && _ok || _no "a picture not shown whole (fit)"
item "r24-20 r27-dec-4f r27-18-walls" "$n wallpapers: $d dark, $l light, the ten cards each"

done_

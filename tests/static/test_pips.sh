#!/usr/bin/env bash
# tests/static/test_pips.sh — every bar and meter is one form (S247, design-system §4 Meter): a lit pip 3 × 9,
# 5 px apart, an unlit one a 1 × 1 dot at its heart. tools/pips-check.py reads the font's glyphs and the
# panel's constants; and every sheet of the round's gallery that holds pips (when the gallery is there).
. "$(dirname "$0")/../lib/harness.sh"

case_ "the pip glyphs (art/icons.txt) and kawa-panel's constants are the one form, every run a whole multiple of the pitch"
out=$(python3 -I "$REPO/tools/pips-check.py" code 2>&1) && _ok || _no "$out"

case_ "the sheets of the gallery: every pip 3 × 9 on one 5 px grid, every dot 1 × 1 at the heart"
gal=${R29_FINAL:-$HOME/.local/share/r29/img/final}
if ! python3 -c 'import numpy, PIL, scipy' 2>/dev/null || [[ ! -d $gal ]]; then
  _ok
else
  bad=
  for f in "$gal"/*.png; do
    o=$(python3 -I "$REPO/tools/pips-check.py" sheet "$f" 2>&1) || bad+="${f##*/}: $(grep MISS <<<"$o" | head -3)"$'\n'
  done
  [[ -z $bad ]] && _ok || _no "$bad"
fi

done_

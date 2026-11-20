#!/usr/bin/env bash
# tests/session/test_fetch_squares.sh — fetch's row of colour squares sits on the terminal's cells (S187, design
# bar-and-fetch.md "Fetch"): in a real foot window of a headless dwl, in both themes and at two widths, the
# squares start in column 17, are 10 x 10, one every two cells, level with the penguin's feet, the last ending
# on a whole cell (tools/fetch-squares.py measures the capture).
. "$(dirname "$0")/../lib/harness.sh"

dwl=$HOME/.local/src/dwl/dwl   # (the real home: its fonts and foot.ini give the cells; hl-dwl keeps a scratch home of its own)
TMP=$(mktemp -d "${TMPDIR:-/tmp}/kawa-test.XXXXXX"); trap 'rm -rf "$TMP"' EXIT
for theme in dark light; do for cols in 56 110; do
  case_ "fetch's squares, $theme theme, $cols columns: measured from a capture"
  out=$TMP/run-$theme-$cols; mkdir -p "$out"
  cat >"$out/run.sh" <<RUN
ln -sfn themes/$theme "\$HOME/.config/fedokawaii/current"
foot -W ${cols}x14 -e bash -c 'COLORTERM=truecolor $REPO/bin/fetch; sleep 8' &
sleep 3
grim $out/shot.png
RUN
  bash "$REPO/tools/hl-dwl.sh" "$out/run.sh" --dwl "$dwl" --time 60 >/dev/null 2>&1
  m=$(python3 -I "$REPO/tools/fetch-squares.py" "$out/shot.png" 2>&1); r=$?
  ((r == 0)) && _ok || _no "$m"
done; done
done_

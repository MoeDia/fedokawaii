#!/usr/bin/env bash
# tools/regress/bar-geometry.sh — the bar rendered headless (tools/kit.sh, the real GPU, both themes) and
# measured against docs/design-system.md §8 (the bar a window, S172; S185.2a) to the pixel — Super+U's
# check after every update (lib/guard.sh desktop_starts) and the release's:
#   · its box: the border in `rule` on x 8 and 1911, y 8 and 33; inside, the windows' `ground`; the
#     `yellow` stair (4, 3, 2, 1) a pixel inside each corner; round it the screen untouched (no strip, no keyline)
#   · every letter, sign and box on rows 16–25 (the arrow 18–23)
#   · the workspaces: 10 × 10 boxes on x 21, 37, 53, the one you are on in `accent`, the others `text`
#   · the clock's ink on x 923–996 (its AM/PM in `accent`), the date's ink ending on 898 and the sky's
#     sign starting on 1021 (24 px either side, S234.8), both `muted`
#   · the arrow (quick settings) 10 × 6 on x 1889–1898 in `accent`; the keyboard's layout (two layouts,
#     Caps Lock off: "us", small, `muted`, lifted to rows 18–23, S234.8) ending 16 px before it, on 1872
#   bash tools/regress/bar-geometry.sh [KIT OPTION…]   (e.g. --bin bin --repo-art before an apply)
# Exit 0 held · 1 broken (a line an item: "bar-geometry (THEME): what") · 2 the kit could not run
set -u
here=$(cd "$(dirname "$0")" && pwd)
out=$(mktemp -d /dev/shm/regress-bar.XXXXXX)
[[ ${KEEP:-} == 1 ]] || trap 'rm -rf "$out"' EXIT
fail=0
no() { echo "bar-geometry ($th): $*" >&2; fail=1; }
for th in dark light; do
  # (two layouts, as the session has them: the layout shown — "us", small: Caps Lock off)
  XKB_DEFAULT_LAYOUT=us,ara XKB_DEFAULT_OPTIONS=grp:alt_shift_toggle \
    bash "$here/../kit.sh" --theme "$th" "$@" --out "$out/$th" bar >"$out/kit-$th.log" 2>&1 \
    || { echo "bar-geometry: the kit failed: $(tail -n 2 "$out/kit-$th.log")" >&2; exit 2; }
  css=$HOME/.config/fedokawaii/themes/$th/waybar.css
  [[ " $* " == *" --repo-art "* ]] && css=$here/../../configs/home/.config/fedokawaii/themes/$th/waybar.css
  m=$(python3 -I "$here/shots.py" bar "$out/$th/bar.png" "$css") || { echo "bar-geometry: no bar measured" >&2; exit 2; }
  [[ $m == *"box 8 1911 8 33"* ]] || { no "the box: $(grep '^box ' <<<"$m") (want the border on x 8 and 1911, y 8 and 33)"; continue; }
  [[ $(grep '^ground ' <<<"$m") == "ground ground" ]] || no "inside the box $(grep '^ground ' <<<"$m"), not the windows' ground"
  [[ $(grep '^corners ' <<<"$m") == "corners held" ]] || no "the corners are not the yellow stair of 4, 3, 2, 1 a pixel inside the border"
  [[ $(grep '^outside ' <<<"$m") == "outside 0" ]] || no "round the box $(grep '^outside ' <<<"$m" | cut -d' ' -f2) pixels drawn (a strip, a keyline)"
  [[ $(grep '^rows ' <<<"$m") == "rows 16 25" ]] || no "the ink on $(grep '^rows ' <<<"$m"), not rows 16 25"
  items=$(grep '^item ' <<<"$m" | cut -d' ' -f2-)
  want() { grep -qx "$1" <<<"$items" || no "$2: $(grep -m1 "^${1%% *} " <<<"$items" || echo nothing there)"; }
  want "21 30 16 25 accent" "the first box (you are on it) not 10 × 10 on x 21, rows 16–25, in the accent"
  want "37 46 16 25 text" "the second box not on x 37"
  want "53 62 16 25 text" "the third box not on x 53"
  want "923 976 16 25 text" "the clock's figures not on x 923–976"
  want "983 996 16 25 accent" "AM/PM not on x 983–996 in the accent (the clock's ink ends on 996)"
  grep -q '^[0-9]* 898 16 25 muted$' <<<"$items" || no "the date's ink does not end on x 898 (24 px before the clock), muted"
  grep -q '^1021 [0-9]* [0-9]* 25 muted$' <<<"$items" || no "the sky's sign does not start on x 1021 (24 px after the clock), muted"
  want "1889 1898 18 23 accent" "the arrow not 10 × 6 on x 1889–1898, rows 18–23, in the accent"
  kb=$(awk '$2 < 1889 { l = $0 } END { print l }' <<<"$items")
  [[ $(cut -d' ' -f2- <<<"$kb") == "1872 18 23 muted" ]] || no "the layout (\"us\", muted, rows 18–23) does not end 16 px before the arrow, on x 1872: ${kb:-nothing}"
done
((fail)) && exit 1
echo "bar-geometry: held — the box on 8–1911 × 8–33 in the rule's ink, its ground, the yellow stairs, nothing round it, the ink on rows 16–25, the boxes on 21 37 53, the clock on 923–996, 24 px to the date and the sky, the arrow on 1889–1898, the layout 16 px before it, both themes"

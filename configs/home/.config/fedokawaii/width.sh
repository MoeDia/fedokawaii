# ~/.config/fedokawaii/width.sh — the menus' width helpers (sourced: kawa-drives, kawa-share,
# kawa-file, kawa-hush).
# shellcheck shell=bash
# cols TEXT — how many columns TEXT takes in a menu: what a terminal counts (wc -L: a kanji or
# kana two, every other letter one). The desktop's faces draw exactly that (Sumi UI: an 8 px
# column a letter, 16 a wide one; Sumi Term: 8 and 16 — tools/build-fonts.py)
cols() {
  LC_ALL=C.UTF-8 wc -L <<<"$1"
}
# cut_cols TEXT N — TEXT in at most N columns: what does not fit goes, at a word's end where
# one is (a single word too long loses its last letters) — never an "…", never a space or a lone dash at its
# end (counted in letters, whatever the locale); one line: a newline, a tab or another control
# sign is a space; an N that is not a plain number is 0 (a negative one looped forever, S60.3)
cut_cols() {
  local LC_ALL=C.UTF-8 u=${1//[[:cntrl:]]/ } t n=$2 w; t=$u
  [[ $n =~ ^[0-9]{1,6}$ ]] && n=$((10#$n)) || n=0
  (( $(cols "$t") <= n )) && { printf '%s' "$t"; return; }
  t=${t:0:n}
  while (( $(cols "$t") > n )); do t=${t%?}; done
  [[ ${u:${#t}:1} != ' ' && $t == *' '* ]] && { w=${t% *}; [[ -n ${w//[ ]/} ]] && t=$w; }
  t=${t%"${t##*[! ]}"}
  while [[ $t == *' '* ]]; do   # (never ends on a lone dash: "Weekly sync —" reads as cut short)
    case ${t##* } in —|–|-|·|'|'|/) t=${t% *}; t=${t%"${t##*[! ]}"} ;; *) break ;; esac
  done
  printf '%s' "$t"
}
# air TEXT → __air: "lN rM", the bar's classes for TEXT on a tile — the empty columns of Sumi
# UI 16 (the bar's words; __AIR_* are Sumi UI's at 14) before its first letter's ink (N) and after its last's (M), 0–4 px, so style.css
# pads each tile to exactly 10 px of paper to the ink at both ends, whatever the words. From
# the face itself (tools/build-fonts.py measures it and checks these against it); a letter
# past ASCII (a kanji, an icon): 0
__AIR_L=3210003211121200100000000221010000000000200000000001001010201002000000002102100000000110002310
__AIR_R=3211113121131311111111111331111111111111221111111111111111112112111111113213111111111111111321
__AIR16_L=3200003310010101110000000332010000000000210100000000000000300002000001012112010002111000003310
__AIR16_R=3311114131141411411111111331121111111111311111111111111111114113111112114314111112121111112442
__AIR16B_L=3100002210010100100000000331010000000000200000000000000000200001000001002102000002010000003310
__AIR16B_R=2211114121141411311111111221111111111111211111111111111111113113111111113213111111111111111331
air() {   # (air TEXT r: the regular's, the clock's date and time — S87.3)
  local a=${1:0:1} z=${1: -1} i j l=0 r=0 L=$__AIR16B_L R=$__AIR16B_R
  [[ ${2:-} == r ]] && L=$__AIR16_L R=$__AIR16_R
  printf -v i '%d' "'${a:- }"; printf -v j '%d' "'${z:- }"
  ((i > 32 && i < 127)) && l=${L:i-33:1}
  ((j > 32 && j < 127)) && r=${R:j-33:1}
  __air="l$l r$r"
}

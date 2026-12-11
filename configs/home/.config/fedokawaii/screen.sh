# ~/.config/fedokawaii/screen.sh — the grammar of every text screen (fzf in a foot window: the
# system menu, the change menu, the keybinding sheet, the clipboard, the share picker,
# Syncplay's form, the job windows, `fedokawaii status`). docs/design-system.md §7: the
# panels' parts in characters.
# shellcheck shell=bash disable=SC2034
#
#   󾂁  system · · · · · · · · · · · · · · ·    a heading: its icon (muted), two
#    󾀼  verify                     passed      columns, the name (strong), a space, the rule
#    󾀜  update                 in 44 days      (edge2) to the edge: the panels' beads (S229.4)
#                                              a row: a column in, its icon, two columns, the
#                                              name (text); its value right-aligned (muted), its
#                                              last letter as far in from the cursor's right end
#                                              as its icon from the left (§4: two columns)
#    r  change every 4 h  on                   a screen's own key, on its last line: a keycap
#
# Columns (S233 canon 10): foot's pad is the paper (20 px); a screen keeps no margin of its own. Its first column is
# the cursor's (the band's first cell, the pointer in it: fzf's pointer column); its content from the next one, so its
# words stand 20 px + that cell from the window's hairline, and its last column is the band's again (screen_width).
# The inks are foot's palette past the sixteen (tools/build-themes.py writes them for both
# themes), so a screen follows a theme switch as every other line in the terminal does; the
# words themselves are the terminal's own foreground (text).
INK_ACCENT_TEXT=$'\e[38;5;20m'  # accent_text: a value that needs you ("due"), a search's matched letters
INK_ACCENT=$'\e[38;5;16m'       # accent (select_edge): the pointer, the caret — where the keys go
INK_MUTED=$'\e[38;5;21m'        # muted: a value, a glyph at rest, a key's name, the footer
INK_FAINT=$'\e[38;5;22m'        # faint: what is not there yet ("none"); the footer's dots
INK_STRONG=$'\e[38;5;23m'       # strong: emphasis
INK_STITCH=$'\e[38;5;19m'       # edge2: a heading's rule
INK_OFF=$'\e[0m'                # back to the words' own ink (text)
STITCH=$'\xf3\xbf\x80\x8e'      # a rule's bead (Sumi Icons Term U+FF00E, a whole cell: 3 px on the line's row 10)
POINTER=$'\xf3\xbf\x80\x91'     # the cursor's pointer (U+FF011: the panels' 5 × 9 triangle, its tip right; fzf.opts too)
CARET=$'\xf3\xbf\x80\x92'       # a field's caret (U+FF012: the lock's and the panels' 2 × 16, still)
# the box you type in (S246.6: the lock's, 40 px over three rows — art/icons.txt U+FF082 on): its pieces
FIELD_T=($'\xf3\xbf\x82\x82' $'\xf3\xbf\x82\x84' $'\xf3\xbf\x82\x83' $'\xf3\xbf\x82\x85' $'\xf3\xbf\x82\x86')   # top: corner, stair, line, stair, corner
FIELD_B=($'\xf3\xbf\x82\x89' $'\xf3\xbf\x82\x8b' $'\xf3\xbf\x82\x8a' $'\xf3\xbf\x82\x8c' $'\xf3\xbf\x82\x8d')   # bottom: the same
FIELD_L=$'\xf3\xbf\x82\x87' FIELD_R=$'\xf3\xbf\x82\x88'
PIP_ON=$'\xf3\xbf\x80\x8f' PIP_OFF=$'\xf3\xbf\x80\x90'   # two pips a cell, lit and not (U+FF00F, FF010)

# screen_rule N — a rule N columns long: a bead every other column, the last one on its last column (where the values
# below end); the panels' heading rule, one rule in both (S229.4)
screen_rule() {
  local s='' i
  for ((i = $1 - 1; i >= 0; i--)); do ((i % 2)) && s+=' ' || s+=$STITCH; done
  printf '%s%s%s' "$INK_STITCH" "$s" "$INK_OFF"
}
# screen_cols TEXT — the columns TEXT takes in the terminal (a kanji two, an escape none)
screen_cols() {
  local t=$1
  while [[ $t =~ $'\e'\[[0-9\;]*m ]]; do t=${t//"${BASH_REMATCH[0]}"/}; done
  LC_ALL=C.UTF-8 wc -L <<<"$t"
}
# screen_heading ICON NAME W — a part's heading, W columns wide: its sign muted, its name strong, the rule
# (S233 canon 8) runs to the last column; at least two columns of it, whatever the name
screen_heading() {
  local n
  n=$(( $3 - $(screen_cols "$1") - 3 - $(screen_cols "$2") )); ((n < 2)) && n=2
  printf '%s%s%s  %s%s%s %s' "$INK_MUTED" "$1" "$INK_OFF" "$INK_STRONG" "$2" "$INK_OFF" "$(screen_rule "$n")"
}
# screen_pointer — the cursor's pointer in its row's first cell (a screen that draws its own cursor; fzf draws its own
# from fzf.opts --pointer): U+FF011 in the accent; the row's cells on the band (foot's 24), its words text_on_select (25)
screen_pointer() { printf '%s%s%s' "$INK_ACCENT" "$POINTER" "$INK_OFF"; }
# screen_caret — a field's caret where what is typed ends (S233 canon 7, S246.6): U+FF012 in the accent, still. A screen
# that draws it hides foot's own cursor (screen_read does both); fzf's search line keeps foot's: fzf has no other
screen_caret() { printf '%s%s%s' "$INK_ACCENT" "$CARET" "$INK_OFF"; }
# screen_field_row N — a row of the box, N its first piece's place in FIELD_T or FIELD_B's name: the terminal's width
# (the band's: column 0 to the last), its two corners, the stair in the cells beside them, the line between, in the accent
screen_field_row() {
  local -n _p=$1; local c n line=""
  c=$(stty size 2>/dev/null </dev/tty) && c=${c#* }; [[ $c =~ ^[0-9]+$ ]] || c=40
  for ((n = 0; n < c - 4; n++)); do line+=${_p[2]}; done
  printf '\r%s%s%s%s%s%s%s' "$INK_ACCENT" "${_p[0]}" "${_p[1]}" "$line" "${_p[3]}" "${_p[4]}" "$INK_OFF"
}
# screen_read VAR [hidden] — a line typed in the box the screen draws (S246.6, the lock's: the screen leaves a row free
# above the line it reads on, the cursor at that line's start; the row under it is the box's too): what is typed from
# its third column (12 px in from the wall), then the caret; foot's cursor hidden meanwhile. Enter takes it, Backspace
# and Ctrl+U take letters back, Esc and Ctrl+D leave it (1). hidden: nothing shows as you type (a password), the caret
# stays put
screen_read() {
  local _v="" _c _r _rest _w
  _w=$(stty size 2>/dev/null </dev/tty) && _w=${_w#* }; [[ $_w =~ ^[0-9]+$ ]] || _w=40
  # (the top line on the row above, the walls on this one, the bottom on the row under; then back to the words' place)
  { printf '\e[?25l\e[A'; screen_field_row FIELD_T; printf '\n\r%s%s%s\e[K\e[%sG%s%s%s\n' "$INK_ACCENT" "$FIELD_L" "$INK_OFF" \
      "$_w" "$INK_ACCENT" "$FIELD_R" "$INK_OFF"; screen_field_row FIELD_B; printf '\e[A\r\e[2C\e7%s' "$(screen_caret)"
  } >/dev/tty 2>/dev/null
  while :; do
    IFS= read -rsn1 -d '' _c </dev/tty || { _r=1; break; }
    case $_c in
      $'\n'|$'\r') _r=0; break ;;
      $'\x04') _r=1; break ;;
      $'\e') # (Esc alone leaves; a key's sequence — an arrow, ESC [ … final — is read whole and does nothing)
              _rest=""; IFS= read -rsn1 -t 0.03 _rest </dev/tty
              [[ -z $_rest ]] && { _r=1; break; }
              if [[ $_rest == [[O] ]]; then
                while IFS= read -rsn1 -t 0.03 _rest </dev/tty && [[ $_rest != [@-~] ]]; do :; done
              fi
              continue ;;
      $'\x7f'|$'\b') _v=${_v%?} ;;
      $'\x15') _v="" ;;
      [[:cntrl:]]) continue ;;
      *) _v+=$_c ;;
    esac
    [[ ${2:-} == hidden ]] && continue
    { printf '\e8%s%s\e[K\e[%sG%s%s%s' "$_v" "$(screen_caret)" "$_w" "$INK_ACCENT" "$FIELD_R" "$INK_OFF" >/dev/tty; } 2>/dev/null
  done
  # (done: the caret goes, what was typed stays; foot's cursor back)
  if [[ ${2:-} == hidden ]]; then { printf '\e8 \e[?25h' >/dev/tty; } 2>/dev/null
  else { printf '\e8%s \e[?25h' "$_v" >/dev/tty; } 2>/dev/null; fi
  printf -v "$1" '%s' "$_v"
  return "$_r"
}
# screen_switch on|off — the switch (S233 canon 6): two cells, the panels' 18 × 9 outline and 5 × 5 knob — on, filled at
# the right in the words' ink (text); off, hollow at the left, faint. Words beside it only where they say more
screen_switch() {
  if [[ $1 == on ]]; then printf '\xf3\xbf\x80\x93\xf3\xbf\x80\x94'
  else printf '%s\xf3\xbf\x80\x95\xf3\xbf\x80\x96%s' "$INK_FAINT" "$INK_OFF"; fi
}
# screen_pips CELLS LIT [INK] — a level (S233 canon 5): CELLS cells of two pips each, LIT of them lit in INK (default
# the words' own, text; muted while muted), the rest a faint dot at each pip's heart (a cell has one ink: whole cells)
screen_pips() {
  local n=$1 lit=$2 out=${3:-} i
  ((lit > n)) && lit=$n; ((lit < 0)) && lit=0
  for ((i = 0; i < lit; i++)); do out+=$PIP_ON; done
  out+=$INK_OFF$INK_FAINT
  for (( ; i < n; i++)); do out+=$PIP_OFF; done
  printf '%s%s' "$out" "$INK_OFF"
}
# screen_row GLYPH NAME VALUE W — a row, W columns wide: VALUE right-aligned a column in from the
# last (the cursor's band reaches a column past W: the value as far from its end as the icon from
# its start), in muted unless it carries an ink of its own (a value that needs you: INK_ACCENT_TEXT)
screen_row() {
  local v=$3 pad=0
  [[ -n $v && $v != $'\e'* ]] && v=$INK_MUTED$v$INK_OFF
  # (no value: nothing to align — and no columns to count, for a long list's sake)
  [[ -n $v ]] && { pad=$(( $4 - 5 - $(screen_cols "$2") - $(screen_cols "$v") )); ((pad < 2)) && pad=2; }
  printf ' %s%s%s  %s%*s%s' "$INK_MUTED" "$1" "$INK_OFF" "$2" "$pad" '' "$v"
}
# screen_cap KEY — a key as a keycap in a text screen (docs/design-system.md §4, §7): screen_tile, below
screen_cap() { screen_tile "$1"; }
# screen_keys KEY WHAT STATE … — a screen's own keys on its last line (docs/design-system.md §7), in
# threes: the key a keycap, what it does in muted, its state ("" for none) in strong; two keys
# three columns apart. "r" "change every 4 h" "on" → [r] change every 4 h  on
# (in fzf: --footer — fzf.opts gives the footer the words' ink, -1, as the rest of a screen)
screen_keys() {
  local out=""
  while (($# >= 3)); do
    out+=${out:+"   "}$(screen_cap "$1")" $INK_MUTED$2$INK_OFF"${3:+"  $INK_STRONG$3$INK_OFF"}
    shift 3
  done
  printf '%s' "$out"
}
# screen_tile KEY [INK] — a key as a tile of whole cells (Sumi Icons Term, tools/build-icons.py CELLS; docs/design-system.md
# §7): its frame, corners left out, its lip and its letters in one ink, on any ground; 2 px of air under and over it,
# so tiles on rows running never touch. Three columns for a letter, a column more for each letter after it. S246.2: its ink is
# centred in the frame — dropped or raised as a whole (a word of small letters, a chord) and its ends with more or less air
# inside the wall, chosen from keytile.tsv (keytile.py does the same for the lessons and the notices); where the spare is
# one pixel, it is on the right and below. "super" and "shift" are their pictures (U+FF01B, U+FF01C), a word between "+"
declare -gA KT_L=() KT_R=() KT_T=() KT_B=()
KT_LOADED=
screen_keytile_load() {
  [[ -n $KT_LOADED ]] && return 0
  local c l r t b
  while IFS=$'\t' read -r c l r t b; do
    [[ $c == "#"* || -z $c ]] && continue
    KT_L[$c]=$l KT_R[$c]=$r KT_T[$c]=$t KT_B[$c]=$b
  done <"${KAWA_KEYTILE:-${XDG_CONFIG_HOME:-$HOME/.config}/fedokawaii/keytile.tsv}"
  KT_LOADED=1
}
screen_cell() {   # screen_cell CODEPOINT → its UTF-8 bytes in REPLY (the locale never matters)
  printf -v REPLY '\\x%02x\\x%02x\\x%02x\\x%02x' $((0xf0 | ($1 >> 18))) $((0x80 | (($1 >> 12) & 63))) $((0x80 | (($1 >> 6) & 63))) $((0x80 | ($1 & 63)))
  printf -v REPLY '%b' "$REPLY"
}
screen_tile() {
  screen_keytile_load
  local k=$1 cells=() i=0 w c top=99 bot=-1 dy al ar best=99999 sc l r gap miss
  if [[ $k == + ]]; then cells=(43)
  else
    while ((i < ${#k})); do
      w=${k:i}
      if [[ ( $w == super || $w == super+* ) && ( $i == 0 || ${k:i-1:1} == + ) ]]; then cells+=(27) i=$((i + 5))
      elif [[ ( $w == shift || $w == shift+* ) && ( $i == 0 || ${k:i-1:1} == + ) ]]; then cells+=(28) i=$((i + 5))
      else printf -v c '%d' "'${w:0:1}"; cells+=("$c"); i=$((i + 1)); fi
    done
  fi
  for c in "${cells[@]}"; do
    [[ -n ${KT_T[$c]:-} ]] || continue
    ((KT_T[$c] < top)) && top=${KT_T[$c]}; ((KT_B[$c] > bot)) && bot=${KT_B[$c]}
  done
  dy=$((3 + (14 - (bot - top + 1)) / 2 - top))
  l=${KT_L[${cells[0]}]:-0} r=${KT_R[${cells[-1]}]:-0}
  for al in 0 1 2 3 4; do for ar in 0 1 2 3 4; do
    gap=$(( (ar + r) - (al + l) )); miss=0; ((gap == 0 || gap == 1)) || miss=$(( gap < 0 ? 2 * (1 - gap) - 1 : 2 * gap - 1 ))
    sc=$(( miss * 10000 + ( (al > 2 ? al - 2 : 2 - al) + (ar > 2 ? ar - 2 : 2 - ar) ) * 10 + al ))
    ((sc < best)) && { best=$sc; KT_AL=$al KT_AR=$ar; }
  done; done
  local out="" end
  ((KT_AL == 2)) && end=$((0xFF001)) || end=$((1048576 + 0x800 + KT_AL)); screen_cell "$end"; out=$REPLY
  for c in "${cells[@]}"; do
    ((dy == 0)) && end=$((0xFF000 + c)) || end=$((1048576 + (dy + 8) * 128 + c)); screen_cell "$end"; out+=$REPLY
  done
  ((KT_AR == 2)) && end=$((0xFF002)) || end=$((1048576 + 0x800 + 8 + KT_AR)); screen_cell "$end"; out+=$REPLY
  printf '%s%s%s' "${2:-$INK_MUTED}" "$out" "$INK_OFF"
}
# screen_width — the width a screen's lines have: the terminal's, less the cursor's column at each side (in fzf: its
# pointer's column, and the band's last cell; outside fzf, a space before every line). No margin of its own (S233
# canon 10: foot's pad is the paper). Fails without a terminal: a screen is drawn only in one
screen_width() {
  local c
  c=$(stty size 2>/dev/null </dev/tty) && c=${c#* } && [[ $c =~ ^[0-9]+$ ]] || return 1
  printf '%s\n' $((c - 2))
}

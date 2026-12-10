# ~/.config/fedokawaii/screen.sh — the grammar of every text screen (fzf in a foot window: the
# system menu, the change menu, the keybinding sheet, the clipboard, the share picker,
# Syncplay's form, the job windows, `fedokawaii status`). docs/design-system.md §7: the
# panels' parts in characters.
# shellcheck shell=bash disable=SC2034
#
#   󾂁  system · · · · · · · · · · · · · · ·    a heading: its icon (the accent's ink), two
#    󾀼  verify                     passed      columns, the name (strong), a space, the rule
#    󾀜  update                 in 44 days      (edge2) to the edge: the panels' beads (S229.4)
#                                              a row: a column in, its icon, two columns, the
#                                              name (text); its value right-aligned (muted), its
#                                              last letter as far in from the cursor's right end
#                                              as its icon from the left (§4: two columns)
#    r  change every 4 h  on                   a screen's own key, on its last line: a keycap
#
# The inks are foot's palette past the sixteen (tools/build-themes.py writes them for both
# themes), so a screen follows a theme switch as every other line in the terminal does; the
# words themselves are the terminal's own foreground (text).
INK_ACCENT_TEXT=$'\e[38;5;20m'  # accent_text: a heading's icon; a value that needs you ("due")
INK_ACCENT=$'\e[38;5;16m'       # accent: the line under the tab shown (Super+U)
INK_MUTED=$'\e[38;5;21m'        # muted: a value, a glyph at rest, a key's name, the footer
INK_FAINT=$'\e[38;5;22m'        # faint: what is not there yet ("none"); the footer's dots
INK_STRONG=$'\e[38;5;23m'       # strong: emphasis
INK_STITCH=$'\e[38;5;19m'       # edge2: a heading's rule
INK_OFF=$'\e[0m'                # back to the words' own ink (text)
STITCH=$'\xf3\xbf\x80\x8e'      # a rule's bead (Sumi Icons Term U+FF00E, a whole cell: 3 px on the line's row 10)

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
# screen_heading ICON NAME W — a part's heading, W columns wide (the rule runs to the last;
# at least two columns of it, whatever the name)
screen_heading() {
  local n
  n=$(( $3 - $(screen_cols "$1") - 3 - $(screen_cols "$2") )); ((n < 2)) && n=2
  printf '%s%s%s  %s%s%s %s' "$INK_ACCENT_TEXT" "$1" "$INK_OFF" "$INK_STRONG" "$2" "$INK_OFF" "$(screen_rule "$n")"
}
# screen_caret — before a search line: the terminal's cursor a thin bar, not foot's block, so it stands before the ghost's
# first letter and never over it (the ghost starts a column in: its first letter has no air of its own to its left)
screen_caret() { { printf '\e[6 q' >/dev/tty; } 2>/dev/null; return 0; }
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
# so tiles on rows running never touch. Three columns for a letter, a column more for each letter after it
screen_tile() {
  local k=$1 out=$'\xf3\xbf\x80\x81' n i b
  for ((i = 0; i < ${#k}; i++)); do
    printf -v n '%d' "'${k:i:1}"
    printf -v b '\\xf3\\xbf\\x%02x\\x%02x' $((0x80 + (n >> 6))) $((0x80 + (n & 63)))
    printf -v b '%b' "$b"
    out+=$b
  done
  printf '%s%s\xf3\xbf\x80\x82%s' "${2:-$INK_MUTED}" "$out" "$INK_OFF"
}
# screen_width — the width a screen's lines have: the terminal's, less two columns of paper each
# side (in fzf: its margin of one and its pointer's column; outside fzf, two spaces). Fails
# without a terminal: a screen is drawn only in one
screen_width() {
  local c
  c=$(stty size 2>/dev/null </dev/tty) && c=${c#* } && [[ $c =~ ^[0-9]+$ ]] || return 1
  printf '%s\n' $((c - 4))
}

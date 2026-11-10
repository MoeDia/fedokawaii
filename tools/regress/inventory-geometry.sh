#!/usr/bin/env bash
# tools/regress/inventory-geometry.sh — never again (r28 s45c: the pixel audit; "never truncate").
# Super+U → system → inventory is three tables of text in foot's cell grid, so its geometry is
# the grid's: measured here on the tables themselves (the repository's kawa-inventory, its own
# manifest and sources; versions from this PC's dnf) —
#   · each table has its heading row, and every column starts on the same cell in every row
#     (a wrapped line's words under their column)
#   · no line past the window's 118 cells (120 less the caller's indent)
#   · every description a whole clause: no "(" left open, never ending on a word that needs
#     another (the, a, of, with, to …), no "…"
#   bash tools/regress/inventory-geometry.sh
# Exit 0 held · 1 broken (said)
set -u
repo=$(cd "$(dirname "$0")/../.." && pwd)
fail=0
for t in "" modified menus; do
  KAWA_TOOLKIT=$repo bash "$repo/bin/kawa-inventory" $t 2>/dev/null | LC_ALL=C.UTF-8 awk -v T="${t:-apps}" '
    function no(m) { print "inventory-geometry: " T " — " m > "/dev/stderr"; bad = 1 }
    NR == 1 {
      want = (T == "apps") ? "APP VERSION FROM UPDATED BY" : (T == "modified") ? "WHAT HOW WHAT IT DOES" : "MENU WHAT IT OPENS"
      h = $0; gsub(/  +/, " ", h); sub(/ $/, "", h); if (h != want) no("heading \"" h "\", want \"" want "\"")
      # the columns: where each heading word group starts
      n = 0; for (i = 1; i <= length($0); i++) if (substr($0, i, 1) != " " && (i == 1 || substr($0, i - 2, 2) == "  ")) col[++n] = i
      last = col[n]; next
    }
    length($0) > 118 { no("line " NR " is " length($0) " cells, past 118") }
    /…/ { no("line " NR " has a \"…\"") }
    {
      if (substr($0, 1, 1) == " ") {   # a wrapped line: its words under the last column
        if (match($0, /[^ ]/) != last) no("line " NR " wrapped to cell " RSTART ", its column is " last)
        d[r] = d[r] " " substr($0, last); next
      }
      for (k = 2; k <= n; k++) if (substr($0, col[k] - 2, 2) != "  " || substr($0, col[k], 1) == " ") no("line " NR ": column " k " not at cell " col[k])
      r = NR; d[r] = substr($0, last)
    }
    END {
      if (T == "apps") exit bad
      for (r in d) {
        s = d[r]; o = gsub(/\(/, "(", s); c = gsub(/\)/, ")", s)
        if (o != c) no("\"" d[r] "\": a \"(\" left open")
        if (s ~ / (the|a|an|of|with|to|and|or|by|for|in|on|from|its|as|is|so)$/) no("\"" d[r] "\" ends on a word that needs another")
      }
      exit bad
    }' || fail=1
done
((fail)) && exit 1
echo "inventory-geometry: held — three tables, each with its heading, every column on one cell, nothing past 118 cells, every description a whole clause"

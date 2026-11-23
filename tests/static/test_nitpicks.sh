#!/usr/bin/env bash
# tests/static/test_nitpicks.sh — S207.1: docs/nitpicks.tsv is the owner's list, one row per request (not one per
# steer block), six tab columns, a status from the set below; a row is "closed" only with a proof named (a shot
# path or a test). O16 (23 Nov): the words never cut, "done" a check someone can run, the last steers complete.
. "$(dirname "$0")/../lib/harness.sh"
f="$REPO/docs/nitpicks.tsv"
export ID='S([0-9]+|-CLOSE1)\.([A-Z]?[0-9]+|[A-Z])[a-z]?'   # (S206.2b; a lettered part: S47.B1, S39.Ag; read by awk from ENVIRON: -v would eat the backslash)

case_ "every row has six columns and a known status"
bad=$(awk -F'\t' 'NR>1 && (NF!=6 || $6 !~ ("^(open|closed|replaced by S([0-9]+|-CLOSE1)(\\.([A-Z]?[0-9]+|[A-Z])[a-z]?)?)$")) {print $1}' "$f" | tr '\n' ' ')
[[ -z $bad ]] && _ok || _no "rows with the wrong shape or status: $bad"

case_ "a closed row names its proof"
bad=$(awk -F'\t' 'NR>1 && $6=="closed" && $5=="" {print $1}' "$f" | tr '\n' ' ')
[[ -z $bad ]] && _ok || _no "closed without proof: $bad"

case_ "ids are unique"
d=$(awk -F'\t' 'NR>1{print $1}' "$f" | sort | uniq -d | tr '\n' ' ')
[[ -z $d ]] && _ok || _no "duplicate ids: $d"

case_ "ids name the request inside its block (S<n>.<k>, a letter when one item holds several)"
bad=$(awk -F'\t' 'NR>1 && $1 !~ ("^" ENVIRON["ID"] "$") {print $1}' "$f" | head -5 | tr '\n' ' ')
[[ -z $bad ]] && _ok || _no "ids not of the form S206.2b: $bad"

case_ "more rows than steer blocks (a block holds several requests)"
n=$(awk 'END{print NR-1}' "$f"); b=$(awk -F'\t' 'NR>1{sub(/\..*/, "", $1); print $1}' "$f" | sort -u | wc -l)
(( n > 2 * b )) && _ok || _no "$n rows for $b blocks"

case_ "no done_looks_like starts mid-sentence (lower case) or is empty"
bad=$(awk -F'\t' 'NR>1 && $4 !~ /^[A-Z0-9"`(~]/ {print $1}' "$f" | head -5 | tr '\n' ' ')
[[ -z $bad ]] && _ok || _no "done column starts in lower case or empty: $bad"

case_ "no row sends the reader to steer.md instead of saying it"
bad=$(grep -ni 'see steer\.md' "$f" | cut -d: -f1 | head -5 | tr '\n' ' ')
[[ -z $bad ]] && _ok || _no "lines saying 'see steer.md': $bad"

case_ "nothing shortened with an ellipsis outside the owner's quotes (O9)"
bad=$(awk -F'\t' 'NR>1 && ($4 ~ /…/ || $3 ~ /…/) {print $1}' "$f" | head -5 | tr '\n' ' ')
[[ -z $bad ]] && _ok || _no "rows with … in surface or done: $bad"

case_ "every 'replaced by' names a row or a block that is in the list"
bad=$(awk -F'\t' 'NR>1{ids[$1]=1; b=$1; sub(/\..*/, "", b); blk[b]=1; if ($6 ~ /^replaced by /) r[$1]=substr($6, 13)}
  END{for (k in r) if (!(r[k] in ids) && !(r[k] in blk)) print k "->" r[k]}' "$f" | head -5 | tr '\n' ' ')
[[ -z $bad ]] && _ok || _no "replaced by a row that is not there: $bad"

case_ "every numbered item of the last steers S203 to S209 has its own row (S203 4, S204 3, S205 6, S206 6, S207 7, S208 5, S209 5)"
miss=""
for b in S203:4 S204:3 S205:6 S206:6 S207:7 S208:5 S209:5; do
  for k in $(seq "${b#*:}"); do
    grep -qE "^${b%:*}\.${k}[a-z]?	" "$f" || miss+="${b%:*}.$k "
  done
done
[[ -z $miss ]] && _ok || _no "missing rows: $miss"

case_ "no done_looks_like asks for an ellipsis (O9, O25: text is cut at a word or fitted, never marked with one)"
bad=$(awk -F'\t' 'NR>1 && tolower($4) ~ /(without|unmarked|with|needs|shows)( an)? (ellipsis|truncation)/ && tolower($4) !~ /(no|not|never|or) .*ellipsis|or ending in an ellipsis/ {print $1}' "$f" | head -5 | tr '\n' ' ')
[[ -z $bad ]] && _ok || _no "rows that ask for an ellipsis: $bad"

done_

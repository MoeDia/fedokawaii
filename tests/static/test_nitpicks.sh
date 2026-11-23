#!/usr/bin/env bash
# tests/static/test_nitpicks.sh — S207.1: docs/nitpicks.tsv is the owner's list, one row per request, six tab
# columns, a status from the set below; a row is "closed" only with a proof named (a shot path or a test).
. "$(dirname "$0")/../lib/harness.sh"
f="$REPO/docs/nitpicks.tsv"

case_ "every row has six columns and a known status"
bad=$(awk -F'\t' 'NR>1 && (NF!=6 || $6 !~ /^(open|closed|replaced by S[0-9]+)$/) {print $1}' "$f" | tr '\n' ' ')
[[ -z $bad ]] && _ok || _no "rows with the wrong shape or status: $bad"

case_ "a closed row names its proof"
bad=$(awk -F'\t' 'NR>1 && $6=="closed" && $5=="" {print $1}' "$f" | tr '\n' ' ')
[[ -z $bad ]] && _ok || _no "closed without proof: $bad"

case_ "ids are unique"
d=$(awk -F'\t' 'NR>1{print $1}' "$f" | sort | uniq -d | tr '\n' ' ')
[[ -z $d ]] && _ok || _no "duplicate ids: $d"

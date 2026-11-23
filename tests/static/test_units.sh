#!/usr/bin/env bash
# tests/static/test_units.sh — B4 G3-13: sizes as the SI writes them (docs/design-system.md §16 Units: kB, MB, GB, a
# thousand bytes each). Every size the desktop shows — yazi's list and card, books, downloads, file tools, shrink,
# torrents — says kB, never KB, and counts in thousands, never 1024.
. "$(dirname "$0")/../lib/harness.sh"

shown=("$REPO"/bin/kawa-* "$REPO"/configs/home/.config/yazi/init.lua "$REPO"/configs/home/.config/yazi/plugins/*/main.lua
       "$REPO"/configs/home/.local/lib/fedokawaii/*/*.py)

case_ "no size says KB: a unit is kB (§16, the SI Brochure's kilo is a lower-case k)"
hit=$(grep -nE "[\"']KB[\"']|[0-9d] KB\b" "${shown[@]}" 2>/dev/null | grep -vE ':[0-9]+:\s*(#|--)' | head -n 5 || true)
[[ -z $hit ]] && _ok || _no "KB shown: ${hit//$'\n'/ | }"

case_ "no size counts in 1024s: a kB is a thousand bytes (§16, SI)"
hit=$(grep -nE "\bn *(/=|/|<|>=) *1024\b" "${shown[@]}" 2>/dev/null | grep -vE ':[0-9]+:\s*(#|--)' | head -n 5 || true)
[[ -z $hit ]] && _ok || _no "1024 as a size's step: ${hit//$'\n'/ | }"

done_

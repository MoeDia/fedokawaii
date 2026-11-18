#!/usr/bin/env bash
# tests/static/test_nobold.sh — d04: the retired bold bar text stays gone. The bar draws in one weight (Sumi Bar has
# no bold face); a bold rule in the bar's stylesheet or the old "Sumi UI 16 bold" bar font would bring it back.
. "$(dirname "$0")/../lib/harness.sh"

css="$REPO/configs/home/.config/waybar/style.css"

case_ "the bar's stylesheet sets font-weight normal"
grep -qE 'font-weight: *normal' "$css" && _ok || _no "no font-weight: normal in $css"

case_ "the bar's stylesheet has no bold rule"
hit=$(grep -nE 'font-weight: *(bold|[6-9]00)|<b>|\bbold\b' "$css" | grep -v '^\s*[0-9]*:\s*/\?\*' | head -n 3 || true)
[[ -z $hit ]] && _ok || _no "bold in the bar: ${hit//$'\n'/ }"

done_

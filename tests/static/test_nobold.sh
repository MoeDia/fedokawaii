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

case_ "foot's bold and bold-italic are the regular face (S203.2d)"
foot="$REPO/configs/home/.config/foot/foot.ini"
grep -qE '^font-bold=Sumi Term:pixelsize=16,Sumi Icons Term:pixelsize=16$' "$foot" && grep -qE '^font-bold-italic=Sumi Term:pixelsize=16:slant=italic' "$foot" && _ok || _no "foot.ini's font-bold / font-bold-italic are not set to the regular face"

case_ "foot's bold pattern resolves to a Regular file, not the Bold one (O114: the ink of a bold row equals the plain row's)"
b=$(fc-match -f '%{file}' "$(sed -n 's/^font-bold=\([^,]*\).*/\1/p' "$foot")" 2>/dev/null || true)
[[ $b != *Bold* ]] && _ok || _no "font-bold resolves to $b"

case_ "neovim's colours set no bold"
hit=$(grep -nE 'bold *= *true' "$REPO"/configs/home/.config/nvim/colors/kawa.lua "$REPO"/configs/home/.config/nvim/lua/plugins/*.lua | head -n 3 || true)
[[ -z $hit ]] && _ok || _no "bold in neovim: ${hit//$'\n'/ }"

done_

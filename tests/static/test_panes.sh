#!/usr/bin/env bash
# tests/static/test_panes.sh — S223 (the owner, 8 Dec 2026, on the pairing window: "go with your idea"; item 3:
# "apply the same rule to every other multi-pane screen"): the pane that has the keys wears the focused window's
# edge (the accent), every other pane the quiet edge2 — in each app's own colour file, both moods, from the one
# palette (tools/build-themes.py). bluetui's and the pairing window's own: tests/menus/test_quick.sh.
. "$(dirname "$0")/../lib/harness.sh"
T=$REPO/configs/home/.config/fedokawaii/themes
tok() { sed -n "s/^C_${2^^}=\([0-9a-f]*\).*/\1/p" "$T/$1/colors.sh"; }

for m in dark light; do
  case_ "$m: lazygit — the panel with the keys in red (foot's accent), the others in edge2; the mood's file is the one LG_CONFIG_FILE names"
  f=$T/$m/lazygit.yml
  has "$(cat "$f")" "activeBorderColor: [red, bold]"
  has "$(cat "$f")" "inactiveBorderColor: [\"#$(tok $m edge2)\"]"
  grep -q '^export LG_CONFIG_FILE="$HOME/.config/fedokawaii/current/lazygit.yml"' "$REPO/configs/setup/fedokawaii-home.sh" && _ok || _no "LG_CONFIG_FILE"
  [[ ! -e $REPO/configs/home/.config/lazygit/config.yml ]] && _ok || _no "a second lazygit config, the same for both moods"
  case_ "$m: wiremix — its pop-ups (a dropdown, the help) framed in the accent while they hold the keys"
  w=$(cat "$T/$m/wiremix.toml")
  has "$w" "dropdown_border = { fg = \"#$(tok $m accent)\" }"; has "$w" "help_border = { fg = \"#$(tok $m accent)\" }"
  case_ "$m: wiremix — the focused stream marked by the one arrow (S234.9: U+FF011 on its name's line, in the accent), no second mark"
  has "$w" $'selector_top = "\U000FF011"'; has "$w" 'selector_middle = " "'; has "$w" 'selector_bottom = " "'
  has "$w" "selector = { fg = \"#$(tok $m accent)\" }"
  case_ "$m: btop — its boxes, none of which has the keys, all in edge2"
  for k in cpu_box mem_box net_box proc_box div_line; do grep -q "^theme\[$k\]=\"#$(tok $m edge2)\"" "$T/$m/btop.theme" && _ok || _no "btop $k"; done
done
case_ "neovim's lazygit (snacks): the quiet frames in WinSeparator, edge2 in the scheme"
has "$(cat "$REPO/configs/home/.config/nvim/lua/plugins/snacks.lua")" 'inactiveBorderColor = { fg = "WinSeparator" }'
has "$(cat "$REPO/configs/home/.config/nvim/colors/kawa.lua")" 'fg("WinSeparator", c.edge2)'

done_

#!/usr/bin/env bash
# tests/static/test_noselfupdate.sh — never again (his rule, S47.B): nothing updates by itself. Every
# update is one click in Super+U, once in three months. The repo carries no timer that fetches
# updates, and each program that could check for a newer version has that off.
. "$(dirname "$0")/../lib/harness.sh"

case_ "setup masks every update timer in NO_AUTO_TIMERS, and verify checks them"
. "$REPO/lib/manifest.sh"
((${#NO_AUTO_TIMERS[@]} >= 6)) && _ok || _no "NO_AUTO_TIMERS is short"
grep -qF '"${NO_AUTO_TIMERS[@]}"; do' "$REPO/setup.sh" && _ok || _no "setup.sh does not mask NO_AUTO_TIMERS"
grep -qF '"${NO_AUTO_TIMERS[@]}"' "$REPO/verify.sh" && _ok || _no "verify.sh does not check NO_AUTO_TIMERS"

case_ "setup masks avahi (NO_MDNS_UNITS) and verify checks it"
((${#NO_MDNS_UNITS[@]} == 2)) && _ok || _no "NO_MDNS_UNITS"
grep -qF '"${NO_MDNS_UNITS[@]}"; do' "$REPO/setup.sh" && _ok || _no "setup.sh does not mask NO_MDNS_UNITS"
grep -qF '"${NO_MDNS_UNITS[@]}"' "$REPO/verify.sh" && _ok || _no "verify.sh does not check NO_MDNS_UNITS"

case_ "accounts-daemon off at boot (ON_DEMAND_UNITS): our preset, the disable, verify's check"
[[ " ${ON_DEMAND_UNITS[*]} " == *" accounts-daemon.service "* ]] && _ok || _no "ON_DEMAND_UNITS"
grep -qF "write_file /etc/systemd/system-preset/50-fedokawaii.preset" "$REPO/setup.sh" && _ok || _no "setup.sh writes no preset"
grep -qF '"${ON_DEMAND_UNITS[@]}"' "$REPO/verify.sh" && _ok || _no "verify.sh does not check ON_DEMAND_UNITS"
# (the preset sorts before Fedora's 90-default.preset: the earliest file's line wins, systemd.preset(5))
[[ 50-fedokawaii.preset < 90-default.preset ]] && _ok || _no "the preset sorts after Fedora's"

case_ "no tracked file enables an updater timer"
tree_files
hits=$(grep -E '^(configs|lib|bin)/|^(setup|theme)\.sh$' <<<"$FILES" | tr '\n' '\0' | (cd "$REPO" && xargs -0 grep -nIE -- 'enable[^#]*(dnf-automatic|dnf5-automatic|fwupd-refresh|podman-auto-update|flatpak-update)' 2>/dev/null) || true)
[[ -z $hits ]] && _ok || _no "$hits"

case_ "programs with a version checker have it off"
grep -q '^version_check = false' "$REPO/configs/home/.config/herdr/config.toml" && _ok || _no "herdr version_check"
grep -q '^manifest_check = false' "$REPO/configs/home/.config/herdr/config.toml" && _ok || _no "herdr manifest_check"
grep -q 'checker = { enabled = false }' "$REPO/configs/home/.config/nvim/lua/config/lazy.lua" && _ok || _no "lazy.nvim checker"
grep -q '"DisableAppUpdate": true' "$REPO/configs/system/etc/firefox/policies/policies.json" && _ok || _no "Firefox app update"
grep -q '"ExtensionUpdate": false' "$REPO/configs/system/etc/firefox/policies/policies.json" && _ok || _no "Firefox extension update"
for u in dnf5-makecache.timer dnf-makecache.timer; do
  grep -qF "$u" "$REPO/setup.sh" && _ok || _no "$u not masked"
done

done_

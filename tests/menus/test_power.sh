#!/usr/bin/env bash
# tests/menus/test_power.sh — kawa-power: each choice (systemctl, loginctl and the lock are
# stand-ins), a choice the system refuses, and the menu's lines (the panel's format, in the family).
. "$(dirname "$0")/../lib/harness.sh"
. "$(dirname "$0")/lib.sh"

setup() {
  menus_sandbox
  stub systemctl; stub loginctl; stub kawa-lock; stub pkill; stub logger; stub wlopm
}
power() { kawa-power; }
. "$REPO/configs/home/.config/fedokawaii/icons.sh"

# ── the choices ───────────────────────────────────────────────────────────────────────
case_ "the menu, in the family (v9-spec 4, S171): lock, sleep / restart, shut down — a row each with its sign and its own letter, two groups; restart and shut down ask for a second press in their own row; no dim, no foot; centred; it opens on lock"
setup; answer esc; power
T=$'\t'
eq "$(fz_rows | tr '\n' '|')" "row$T$ICON_SIGN_LOCK_BAR${T}lock$T$T${T}l|row$T$ICON_SIGN_NIGHT_BAR${T}sleep$T$T${T}s||row$T$ICON_SIGN_RESTART_BAR${T}restart$T$T${T}r${T}again to restart|row$T$ICON_SIGN_POWER_BAR${T}shut down$T$T${T}d${T}again to shut down|"
eq "$(fz_arg select)" "" "it opens on lock, the first"
eq "$(fz_arg family)" set "in the family"; eq "$(fz_arg dim)" "" "no dim behind it (v9-spec 4)"
eq "$(fz_arg width)" ""; eq "$(fz_arg lines)" ""; eq "$(fz_arg title)" ""; eq "$(fz_arg index)" set; eq "$(fz_arg drop)" "" "centred"
case_ "…what a row asks fits its row (22 letters of the face from the label's column to the controls' edge)"
for a in "again to restart" "again to shut down"; do ((${#a} <= 22)) && _ok || _no "$a: ${#a} letters"; done
case_ "log out is not in the menu (S171: lock, sleep, restart, shut down): its own key ends dwl"
lacks "$(fz_rows)" "log out"
has "$(cat "$REPO/src/dwl/config.h")" '{ MODKEY|CTRL|SHIFT, XKB_KEY_q,               spawn,            SHCMD("exec pkill -xu \"$(id -u)\" dwl") },'

act() { setup; answer "pick $1"; power; }
case_ "lock: the lock screen"
act lock; called '^kawa-lock --sleep$'; not_called '^systemctl'
case_ "sleep: at once — the screens dark and locked (kawa-lock --now), then suspended; no lock shown on the way"
act sleep; eq "$(grep -E '^(kawa-lock|wlopm|systemctl)' "$CALLS" | tr '\n' '|')" "kawa-lock --now|systemctl suspend|"
not_called '^sleep '; grep -q 'KAWA_SLEEP_BEAT' "$REPO/bin/kawa-power" && _no "a beat on the lock is back" || _ok
case_ "… each step in the journal (the health report reads it): asked, then handed to the system"
eq "$(grep -E '^(logger|kawa-lock|systemctl)' "$CALLS" | tr '\n' '|')" \
  "logger -t kawa-power -- sleep requested|kawa-lock --now|systemctl suspend|logger -t kawa-power -- suspend asked of the system|"
case_ "sleep, but the lock screen did not come up: no suspend (never an unlocked sleep), the screens lit again, the journal says so"
setup; stub kawa-lock '[ "$1" = --now ] && exit 1; exit 0'; answer "pick sleep"; power; not_called '^systemctl suspend'
called '^kawa-lock --screens on$'
called '^logger -t kawa-power -- not locked — no sleep$'
case_ "restart, shut down: systemctl reboot / poweroff"
act restart; called '^systemctl reboot$'; not_called '^pkill' "(restart: logind tells the programs)"
act "shut down"; called '^systemctl poweroff$'
not_called '^loginctl'
case_ "Esc, a click outside, typed text: nothing happens, exit 0"
for a in esc lost "typed reboot"; do setup; answer "$a"; rc 0 power; not_called '^(systemctl|kawa-lock|pkill)'; done

case_ "restart refused (another user logged in, an inhibitor): a notice with logind's reason"
setup; stub systemctl 'echo "User kawab is logged in on tty2. Please retry operation after closing inhibitors and logging out other users." >&2; exit 1'
answer "pick restart"; rc 1 power
called 'notify-send -a desktop -u critical -- .*power could not restart .*User kawab is logged in on tty2'
case_ "shut down refused without a password agent (polkit): a notice"
setup; stub systemctl 'echo "Failed to power off system via logind: Interactive authentication required." >&2; exit 1'
answer "pick shut down"; rc 1 power
called 'notify-send -a desktop -u critical -- .*power could not shut down .*Interactive authentication required'
case_ "sleep refused (no suspend on this machine): a notice"
setup; stub systemctl 'echo "Failed to suspend system via logind: Sleep verb \"suspend\" not supported" >&2; exit 1'
answer "pick sleep"; rc 1 power
called 'notify-send -a desktop -u critical -- .*power could not sleep .*not supported'
called '^logger -t kawa-power -- could not sleep — Failed to suspend system via logind'
eq "$(grep '^kawa-lock' "$CALLS" | tr '\n' '|')" "kawa-lock --now|kawa-lock --screens on|" "the screens on again: no sleep, no black screen"

case_ "kawa-power sleep (the Sleep key): no menu — locked first, then suspended"
setup; rc 0 kawa-power sleep; eq "$(fz_n)" 0
eq "$(grep -E '^(kawa-lock|systemctl)' "$CALLS" | tr '\n' '|')" "kawa-lock --now|systemctl suspend|"
called '^logger -t kawa-power -- sleep requested$'
case_ "kawa-power sleep (no menu) refused by the system: the notice with its icon, the screens on again"
setup; stub systemctl 'echo "Failed to suspend system via logind: Sleep verb \"suspend\" not supported" >&2; exit 1'
rc 1 kawa-power sleep
called "^notify-send -a desktop -u critical -- $ICON_POWER  power could not sleep"
eq "$(grep '^kawa-lock' "$CALLS" | tr '\n' '|')" "kawa-lock --now|kawa-lock --screens on|"
case_ "kawa-power sleep, but the lock screen did not come up: no suspend"
setup; stub kawa-lock '[ "$1" = --now ] && exit 1; exit 0'; kawa-power sleep; not_called '^systemctl suspend'

case_ "--help: what it is, exit 0; anything else: exit 2, no menu"
setup; has "$(kawa-power --help)" "lock, sleep / restart, shut down"; rc 0 kawa-power --help
rc 2 kawa-power now; eq "$(fz_n)" 0

done_

#!/usr/bin/env bash
# tests/regress/test_isolation.sh — never again a test or a probe on his screen (r27-leak: ten notices
# through the runner's own session bus) or a scratch run killing his session (r27-incident-kill: 60 of
# his programs), and no folder left in /tmp after a run (r27-test-leftovers).
. "$(dirname "$0")/lib.sh"

case_ "a test cannot reach his session: its Wayland name, session bus and runtime folder are the sandbox's"
real_bus=${DBUS_SESSION_BUS_ADDRESS:-}
sandbox
[[ $XDG_RUNTIME_DIR == "$TMP"/* ]] && _ok || _no "the runtime folder is $XDG_RUNTIME_DIR"
[[ $HOME == "$TMP"/* ]] && _ok || _no "the home is $HOME"
[[ $DBUS_SESSION_BUS_ADDRESS == *"$TMP"/* ]] && _ok || _no "the session bus is $DBUS_SESSION_BUS_ADDRESS"
[[ ! -e $XDG_RUNTIME_DIR/$WAYLAND_DISPLAY ]] && _ok || _no "a compositor answers on $WAYLAND_DISPLAY"
[[ -z ${DISPLAY:-} && -z ${WAYLAND_SOCKET:-} ]] && _ok || _no "a display is left: ${DISPLAY:-}${WAYLAND_SOCKET:-}"
[[ $DBUS_SESSION_BUS_ADDRESS != "$real_bus" ]] && _ok || _no "the runner's own session bus"
item "r27-leak r27-leak-2 r27-53-harness" "home, runtime, bus and display all inside the sandbox"

case_ "a headless run is fenced: a PID namespace of its own, the kit goes through it"
hl=$REPO/tools/hl-dwl.sh
has "$(grep -E '^fence=' "$hl")" "--pid" "tools/hl-dwl.sh runs in the session's own PID space"
has "$(grep -E '^fence=' "$hl")" "--kill-child" "a run outliving its dwl"
grep -q 'hl-dwl.sh' "$REPO/tools/kit.sh" && _ok || _no "tools/kit.sh no longer goes through hl-dwl.sh"
item r27-incident-kill "hl-dwl.sh: unshare --pid --kill-child; tools/kit.sh inside it"

case_ "the kit's ground under every scene is the desk's colour, as the gallery paints it (O75.1), not the windows' ground"
sw=$(grep -E 'swaybg' "$REPO/tools/kit.sh")
has "$sw" 'C_DESK' "tools/kit.sh paints swaybg with C_DESK"
[[ $sw != *'$C_GROUND'* && $sw != *'C_GROUND'* ]] && _ok || _no "tools/kit.sh still paints C_GROUND under its scenes"

case_ "his monitor is never the kit's: a ddcutil stand-in in the kit's ~/.local/bin, before /usr/bin, keeps its level in the kit (cp1, 5 Dec)"
d=$(mktemp -d "$TMP/ddc.XXXXXX")
K=$d h=$d/home
eval "$(sed -n '/^mkdir -p "\$h\/.local\/bin"$/,/^chmod +x "\$h\/.local\/bin\/ddcutil"$/p' "$REPO/tools/kit.sh")"
[[ -x $h/.local/bin/ddcutil ]] && _ok || _no "tools/kit.sh writes no ddcutil stand-in"
has "$("$h/.local/bin/ddcutil" detect --terse)" "I2C bus:  /dev/i2c-90"
"$h/.local/bin/ddcutil" --bus 90 --skip-ddc-checks setvcp 10 35 --noverify
eq "$("$h/.local/bin/ddcutil" --bus 90 --skip-ddc-checks getvcp 10 --terse)" "VCP 10 C 35 100"
rc 1 "$h/.local/bin/ddcutil" --bus 90 getvcp 60 --terse
has "$(grep -E '^export XDG_DATA_HOME=.*PATH=' "$REPO/tools/kit.sh")" '$h/.local/bin:/usr/local/bin:/usr/bin' "the kit's ~/.local/bin is not before /usr/bin"

case_ "the kit's dwl starts in the kit's home, so every program its keys open does too (cp5, 8 Dec 02:12: a kit's yazi opened in the repository the unit ran from, and its d asked to trash .git)"
d=$(mktemp -d "$TMP/cwd.XXXXXX")
K=$d h=$d/home here=$d/tools dwl_bin=/bin/true limit=1 bin=""
mkdir -p "$h" "$here"; printf '#!/bin/bash\npwd >"%s/cwd"\n' "$d" >"$here/hl-dwl.sh"
( cd "$REPO" && eval "$(sed -n '/^# (dwl itself in the kit.s home and PATH/,/--keep "\$K\/logs"/p' "$REPO/tools/kit.sh")" )
eq "$(cat "$d/cwd" 2>/dev/null)" "$h" "dwl's working folder"

case_ "the kit's stand-ins never reach his own ~/.local/bin (8 Dec 23:04: without --bin the kit's ~/.local/bin was a link to his, and systemctl, reboot, kawa-rgb and ten more stand-ins were written into his PATH)"
grep -qE '^\s*ln -s "\$HOME/\.local/bin" "\$h/\.local/bin"' "$REPO/tools/kit.sh" && _no "tools/kit.sh links the kit's ~/.local/bin to his" || _ok
d=$(mktemp -d "$TMP/wt.XXXXXX"); mine=$d/mine; mkdir -p "$mine" "$d/home/.local/bin"
printf '#!/bin/sh\necho mine\n' >"$mine/kawa-rgb"; chmod +x "$mine/kawa-rgb"; ln -s "$mine/kawa-rgb" "$d/home/.local/bin/kawa-rgb"
( K=$d h=$d/home; eval "$(sed -n '/^standin() {/,/^}/p' "$REPO/tools/kit.sh")"; standin kawa-rgb '*" state "*' )
eq "$(cat "$mine/kawa-rgb")" $'#!/bin/sh\necho mine' "a stand-in was written through a link into his own file"
item r29-s225-kit-leak "tools/kit.sh: the kit's ~/.local/bin a folder of links, a stand-in replaces a link, never writes through"

case_ "nothing of his machine is the kit's (cp1p, 8 Dec: a play's press on quick settings' bluetooth switched his real adapter off): bluetoothctl, busctl, nmcli, rfkill, systemctl, loginctl, udisksctl, kawa-rgb, poweroff, reboot, shutdown and pkexec are stand-ins; a change is logged and answered as done, never run; only a read reaches the real one"
d=$(mktemp -d "$TMP/sys.XXXXXX")
K=$d h=$d/home
mkdir -p "$h/.local/bin"
eval "$(sed -n '/^standin() {/,/^for n in poweroff reboot shutdown pkexec; do standin/p' "$REPO/tools/kit.sh")"
for n in bluetoothctl busctl nmcli rfkill systemctl loginctl udisksctl kawa-rgb poweroff reboot shutdown pkexec; do
  [[ -x $h/.local/bin/$n ]] && _ok || _no "tools/kit.sh writes no $n stand-in"
done
for c in "bluetoothctl power off" "bluetoothctl connect AA:BB" "nmcli radio wifi off" "nmcli connection down home" "nmcli device disconnect eth0" \
         "rfkill block bluetooth" "systemctl --user stop kawa-dnd-end.timer" "systemctl suspend" "systemctl --user restart waybar" \
         "loginctl lock-session" "busctl --system set-property org.bluez /org/bluez/hci0 org.bluez.Adapter1 Powered b false" "udisksctl mount -b /dev/sdz1" "kawa-rgb toggle" "poweroff" "reboot" "pkexec true"; do
  read -ra w <<<"$c"
  PATH=/nowhere "$h/.local/bin/${w[0]}" "${w[@]:1}" && _ok || _no "$c: not answered as done"
done
eq "$(wc -l <"$d/system.log")" 16 "every change logged: $(cat "$d/system.log")"
has "$(cat "$d/system.log")" "bluetoothctl power off"
for c in "bluetoothctl show" "busctl --system get-property org.bluez /org/bluez/hci0 org.bluez.Adapter1 Powered" "nmcli -t -f TYPE,STATE,CONNECTION device" "rfkill list" "systemctl --user is-active x" "kawa-rgb state"; do
  read -ra w <<<"$c"
  grep -q "exec " "$h/.local/bin/${w[0]}" && _ok || _no "${w[0]}: a read never reaches the real one"
done
"$h/.local/bin/systemctl" --user is-active kawa-no-such-unit.service >/dev/null; eq "$(wc -l <"$d/system.log")" 16 "a read was logged as a change"

case_ "a test leaves nothing behind: a whole test's folder gone at its end, its processes with it"
d=$(mktemp -d "$TMP/left.XXXXXX")
out=$(TMPDIR=$d bash -c '. "$1/tests/lib/harness.sh"; sandbox; (TMP=$TMP exec -a kawa-leftover sleep 60) & disown; case_ x; _ok; done_' _ "$REPO" 2>&1)
has "$out" "1 passed"
eq "$(find "$d" -mindepth 1 | wc -l)" 0 "left in the temporary folder: $(find "$d" -mindepth 1 | head -n 3)"
item r27-test-leftovers "a sandbox's folder and its background process gone with the test"
done_

# sourced by a kit play (tools/sheets.sh, bt-play.sh), $REPO set: a stand-in BlueZ (docs/build/render/lib/fakebluez.py)
# on a bus of the kit's own, never his; pairing: kawa-quick's own call with the tree's inks
bluez() {
  case $XDG_RUNTIME_DIR in /run/user/*) echo "bluez: not in a kit" >&2; return 1 ;; esac
  BUS=$(dbus-daemon --session --print-address --fork --print-pid 3 3>"$HOME/bus.pid")
  UV_CACHE_DIR=$(getent passwd "$UID" | cut -d: -f6)/.cache/uv \
    uv run -q --no-project --with dbus-next==0.2.3 python3 "$REPO/docs/build/render/lib/fakebluez.py" "$BUS" adapter >"$KIT_OUT/bluez.log" 2>&1 &
  sleep 2
}
pairing() { setsid -f kawa-term --float --once pair --inks "$REPO/configs/home/.config/bluetui/inks" 'pair a device' 96x29 -- env DBUS_SYSTEM_BUS_ADDRESS="$BUS" bluetui; }
bluez_off() { kill "$(cat "$HOME/bus.pid")"; true; }

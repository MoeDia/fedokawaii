# bluetui after s (scan): a stand-in BlueZ (docs/build/render/lib/fakebluez.py, dbus-next in a venv of the kit's own) on a private session bus
case $XDG_RUNTIME_DIR in /run/user/*) echo "refusing his runtime folder"; exit 1;; esac
BUS=$(dbus-daemon --session --print-address --fork); export DBUS_SESSION_BUS_ADDRESS=$BUS DBUS_SYSTEM_BUS_ADDRESS=$BUS
setsid -f /dev/shm/a-fig/venv/bin/python "/home/dia/dojo/fedokawaii/docs/build/render/lib/fakebluez.py" "$BUS" adapter >/dev/null 2>&1; nap 2
panel; ready; nap 1
shot base
kawa-term --float --once pair pair 96x29 -- env DBUS_SYSTEM_BUS_ADDRESS=$BUS bluetui >/dev/null 2>&1 & nap 3
key s; nap 2
shot app-bluetui

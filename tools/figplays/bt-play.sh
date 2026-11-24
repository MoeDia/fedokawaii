# bluetui after s (scan) on bluez.sh's stand-in BlueZ
REPO=$(dirname "${BASH_SOURCE[0]}")/../..; . "$REPO/tools/figplays/bluez.sh"
bluez || exit 1
panel; ready; nap 1
shot base
pairing; nap 3
key s; nap 2
shot app-bluetui
bluez_off

#!/usr/bin/env bash
# tests/status/test_cooler_test.sh — kawa-cooler-test, the guided hunt for what blanks the cooler's
# display, against a made-up machine (KAWA_COOLER_ROOT): the answers come from stdin. Checked: the
# first "dark" is written to cooler-off and the rest not tried; all "lit" writes nothing; a missing
# display or a baseline that fails stops at once; every way out leaves the device authorized and
# awake; --reset forgets the answer.
. "$(dirname "$0")/lib.sh"
sandbox
T=$REPO/bin/kawa-cooler-test
machine() {
  M=$(mktemp -d "$TMP/c.XXXXXX")
  mkdir -p "$M"/{dev,var/lib/fedokawaii-greeter,sys/class/hidraw/hidraw6/device,sys/bus/usb/devices/1-12/power,sys/bus/usb/devices/1-12:1.1}
  printf 'HID_ID=0003:00001A2C:00004184\nHID_PHYS=usb-0000:13:00.0-12/input1\n' >"$M/sys/class/hidraw/hidraw6/device/uevent"
  : >"$M/dev/hidraw6"
  echo 1a2c >"$M/sys/bus/usb/devices/1-12/idVendor"; echo 4184 >"$M/sys/bus/usb/devices/1-12/idProduct"
  echo 1 >"$M/sys/bus/usb/devices/1-12/authorized"; echo on >"$M/sys/bus/usb/devices/1-12/power/control"
  echo 2000 >"$M/sys/bus/usb/devices/1-12/power/autosuspend_delay_ms"; echo active >"$M/sys/bus/usb/devices/1-12/power/runtime_status"
}
run() {   # run ANSWERS… — one per line on stdin
  printf '%s\n' "$@" | KAWA_COOLER_ROOT=$M KAWA_COOLER_SECS=1 KAWA_COOLER_TICK=0.1 KAWA_COOLER_LOG=$M/log "$T" 2>&1
}
usable() { eq "$(cat "$M/sys/bus/usb/devices/1-12/authorized")$(cat "$M/sys/bus/usb/devices/1-12/power/control")" 1on "$1"; }

case_ "the first candidate that blanks it is the off path; the others are not tried"
machine; out=$(run y y); r=$?
eq "$r" 0; eq "$(cat "$M/var/lib/fedokawaii-greeter/cooler-off")" suspend
usable "left on and awake"
has "$(cat "$M/log")" "suspend: dark"; has "$(cat "$M/log")" "chosen: suspend"
eq "$(grep -c 'authorized:' "$M/log")" 0 "the next one not tried"

case_ "a later one: authorized, then a report; each tried in order, the answer written whole"
machine; out=$(run y n y); eq "$(cat "$M/var/lib/fedokawaii-greeter/cooler-off")" authorized
usable "authorized: left on and awake"
machine; out=$(run y n n y); eq "$(cat "$M/var/lib/fedokawaii-greeter/cooler-off")" "report 0000"
eq "$(od -An -v -tx1 -w64 "$M/dev/hidraw6" | cut -c1-18 | tr -d " " | sort -u | tr "\n" " ")" "0700000a0a0a 07ffff010203 " "baseline digits and the report bytes sent"

case_ "none of them: nothing written, exit 1, device usable"
machine; out=$(run y n n n n n); r=$?
eq "$r" 1; [[ ! -e $M/var/lib/fedokawaii-greeter/cooler-off ]] && _ok || _no "an answer was written"
usable "left on and awake"

case_ "no 123 at the start: stopped, nothing tried"
machine; out=$(run n); r=$?
eq "$r" 1; has "$out" "nothing to test"; eq "$(grep -c : "$M/log")" 1 "one line in the log"; usable "untouched"

case_ "the display not on the USB: says so"
machine; rm -r "$M/sys/bus/usb/devices/1-12"; out=$(run y); r=$?
eq "$r" 1; has "$out" "not on the USB"

case_ "--reset forgets"
machine; echo suspend >"$M/var/lib/fedokawaii-greeter/cooler-off"
printf '' | KAWA_COOLER_ROOT=$M "$T" --reset >/dev/null; [[ ! -e $M/var/lib/fedokawaii-greeter/cooler-off ]] && _ok || _no "still there"

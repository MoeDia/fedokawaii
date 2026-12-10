#!/usr/bin/env bash
# tests/status/test_rgb.sh — kawa-rgb against a made-up machine (KAWA_RGB_ROOT: sysfs, /dev, the
# marks and the conf in a throw-away tree; regular files take the writes): one steady red and then
# nothing on the wire, the lock's fade, screens off and a sleep, the switch kept in the hardware's
# memory too, each device's memory read first and written only when it differs, a device failing
# and coming back, nothing found, a broken conf. It runs in real time.
. "$(dirname "$0")/lib.sh"
sandbox
BIN=$TMP/kawa-rgb
make -s -C "$REPO/src/kawa-rgb" O="$TMP" CFLAGS="-O1 -g" 2>&1 | grep -v '^$' && _no "the build says something" || _ok
[[ -x $BIN ]] || { echo "kawa-rgb did not build" >&2; exit 1; }

machine() {   # a fresh machine in $M: every device there, screen on, the switch never touched
  M=$(mktemp -d "$TMP/m.XXXXXX")
  mkdir -p "$M"/{dev,etc/fedokawaii,var/lib/fedokawaii-greeter,var/lib/kawa-rgb,run/kawa-rgb}
  mkdir -p "$M"/sys/class/{hidraw,i2c-dev/i2c-6/device,hwmon/hwmon4,drm/card0-HDMI-A-1,tty/tty0}
  echo tty1 >"$M/sys/class/tty/tty0/active"
  cat >"$M/etc/fedokawaii/rgb.conf" <<'EOF'
# a comment
motherboard 200 10 0
keyboard 255 0 0
card 240 0 20
dim 30
EOF
  hid hidraw1 0000258A 00000049 usb-0000:15:00.4-1/input1
  hid hidraw0 0000258A 00000049 usb-0000:15:00.4-1/input0
  hid hidraw4 00000DB0 00000076 usb-0000:13:00.0-7/input0
  hid hidraw6 00001A2C 00004184 usb-0000:13:00.0-12/input1
  hid hidraw5 00001A2C 00004184 usb-0000:13:00.0-12/input0
  blocks "$M/dev/hidraw1" 12
  head -c 185 /dev/zero >"$M/dev/hidraw4"                 # (the board's packet as it comes)
  echo 'AMDGPU DM i2c OEM bus' >"$M/sys/class/i2c-dev/i2c-6/name"
  echo 0x1458 >"$M/sys/class/i2c-dev/i2c-6/subsystem_vendor"
  echo 0x2429 >"$M/sys/class/i2c-dev/i2c-6/subsystem_device"
  : >"$M/dev/i2c-6"
  echo k10temp >"$M/sys/class/hwmon/hwmon4/name"
  echo 61375 >"$M/sys/class/hwmon/hwmon4/temp1_input"
  echo connected >"$M/sys/class/drm/card0-HDMI-A-1/status"
  echo On >"$M/sys/class/drm/card0-HDMI-A-1/dpms"
}
hid() {   # hid NODE VID PID PHYS
  mkdir -p "$M/sys/class/hidraw/$1/device"
  printf 'HID_ID=0003:%s:%s\nHID_NAME=x\nHID_PHYS=%s\n' "$2" "$3" "$4" >"$M/sys/class/hidraw/$1/device/uevent"
  : >"$M/dev/$1"
}
blocks() {   # blocks FILE EFFECT [R G B] — the K617's memory as it reads back (a test's file answers from its start)
  python3 -I - "$@" <<'PY'
import sys
f, eff = sys.argv[1], int(sys.argv[2])
b = bytearray(1032); b[14] = 0x5a; b[15] = 0xa5; b[137] = 0x5a; b[138] = 0xa5; b[21] = eff; b[100] = 0x77
if len(sys.argv) > 3:
    b[29:32] = bytes(map(int, sys.argv[3:6])); b[38] = 0; b[39] = 0x34
open(f, "wb").write(b)
PY
}
start() { KAWA_RGB_ROOT=$M setsid "$BIN" run --trace "$M/trace" >"$M/out" 2>&1 & PID=$!; }
stop() { [[ -n ${PID:-} ]] && { kill "$PID" 2>/dev/null; wait "$PID" 2>/dev/null; }; PID=""; }
on_exit '[[ -n ${PID:-} ]] && kill "$PID" 2>/dev/null'
secs() { /bin/sleep "$1"; }
K() { KAWA_RGB_ROOT=$M "$BIN" "$@"; }
col() { awk -v k="$1" '{ for (i = 1; i <= NF; i++) if (index($i, k "=") == 1) { sub(/^[a-z]*=/, "", $i); print $i } }' "$M/trace"; }
now_of() { col "$1" | tail -n 1; }
size() { stat -c %s "$M/dev/$1"; }
bytes_at() { od -An -tx1 -j "$2" -N "$3" "$M/dev/$1" | tr -d ' \n'; }
sizes() { echo "$(size hidraw4) $(size hidraw1) $(size i2c-6)"; }
state() { K status | sed -n 1p; }

case_ "one steady red, each device its own value; then nothing at all on the wire"
machine; start; secs 3
eq "$(now_of motherboard)" 200,10,0; eq "$(now_of keyboard)" 255,0,0; eq "$(now_of card)" 240,0,20
eq "$(state)" "lights full"
a=$(sizes); secs 3; eq "$(sizes)" "$a" "not one write while nothing changes"
s=$(K status); has "$s" "motherboard ok"; has "$s" "keyboard ok"; has "$s" "card ok"; has "$s" "display ok"
stop

case_ "the wire: the keyboard: its memory first (read, then the colour and the config written whole), then its live frame"
# (the head, its two blocks selected, the config's select again, two whole blocks, the frame)
start_=$((1032 + 6 * 2 + 6))
eq "$(size hidraw1)" "$((start_ + 2 * 1032 + 382))"
eq "$(bytes_at hidraw1 1032 6)" 0588b8000000 "the colour table selected"
eq "$(bytes_at hidraw1 1038 6)" 0583b6000000 "the config selected, and only those"
eq "$(bytes_at hidraw1 "$start_" 5)" 0608b80040 "the colour table's head"
ex=$((start_ + 1032))
eq "$(bytes_at hidraw1 "$ex" 5)" 0603b60000 "the config's head, last"
eq "$(bytes_at hidraw1 "$((ex + 21))" 1)" 01 "fixed-on"
eq "$(bytes_at hidraw1 "$((ex + 38))" 2)" 0034 "its palette's first, the highest brightness"
eq "$(bytes_at hidraw1 "$((ex + 14))" 2)" 5aa5 "its commit mark kept"
eq "$(bytes_at hidraw1 "$((start_ + 29))" 3)" ff0000 "the colour"
eq "$(bytes_at hidraw1 "$((start_ + 100))" 1)" 77 "its own bytes kept"
eq "$(bytes_at hidraw1 "$((start_ + 2 * 1032))" 7)" 080a7a01ff0000 "then the live frame"

case_ "the wire: the board: its memory (the old state, then the new, saved), then a packet, not saved"
eq "$(size hidraw4)" "$((185 * 4))"
eq "$(bytes_at hidraw4 $((185 + 184)) 1)" 01 "the old state saved"
eq "$(bytes_at hidraw4 $((185 * 2 + 184)) 1)" 01 "the new state saved"
eq "$(bytes_at hidraw4 $((185 * 2 + 1)) 5)" 01c80a0028 "static, its value, full"
eq "$(bytes_at hidraw4 $((185 * 3 + 184)) 1)" 00 "the live packet: never saved"
eq "$(bytes_at hidraw4 $((185 * 3 + 32)) 4)" c80a0028 "the same on the ARGB header"

case_ "the wire: the card: the ask; its six zones and a save; the logo, then the others (whole 64-byte writes)"
eq "$(bytes_at i2c-6 0 2)" 1001 "the presence ask first"
eq "$(bytes_at i2c-6 64 8)" 120101010af00014 "static, the slowest, full, its value"
eq "$(bytes_at i2c-6 $((64 * 7)) 2)" 1301 "the save"
eq "$(bytes_at i2c-6 $((64 * 8 + 9)) 1)" 03 "the logo's zone first"
eq "$(bytes_at i2c-6 $((64 * 9 + 9)) 1)" 05 "then the others, not the logo's twice"
eq "$(size i2c-6)" "$((64 * (1 + 6 + 1 + 6)))" "each zone once"
eq "$(cat "$M/var/lib/kawa-rgb/card")" f00014 "its mark: it answers nothing back"

case_ "the cooler's display: the CPU's temperature, its vendor's report"
n=$(size hidraw6); ((n >= 64 && n % 64 == 0)) && _ok || _no "the display got $n bytes"
eq "$(head -c 6 "$M/dev/hidraw6" | od -An -tx1 | tr -d ' \n')" 07ffff000601 "07 ff ff 0 6 1 (61 °C)"
machine; echo 100500 >"$M/sys/class/hwmon/hwmon4/temp1_input"; start; secs 1.2; stop
eq "$(head -c 6 "$M/dev/hidraw6" | od -An -tx1 | tr -d ' \n')" 07ffff010001 "three digits: 101"
eq "$(tail -c 64 "$M/dev/hidraw6" | head -c 6 | od -An -tx1 | tr -d ' \n')" 07ffff0a0a0a "the service stopped: out (it would hold its number)"
case_ "the display failing (a write error) or replugged: found, told again"
machine; start; secs 1.2; rm "$M/dev/hidraw6"; : >"$M/dev/hidraw6"; secs 3.5
n=$(size hidraw6); ((n >= 64)) && _ok || _no "not told after a replug"
K off; secs 4; stop; K on
has "$(tail -c 128 "$M/dev/hidraw6" | od -An -tx1 | tr -d ' \n')" 07ffff0a0a0a "out after the replug too"

case_ "the memories read first: already so, nothing is written, the service only sends its frame"
machine; blocks "$M/dev/hidraw1" 1 255 0 0
python3 -I - "$M/dev/hidraw4" <<'PY'
import sys
d = bytearray(185)
for off in (1, 11, 21, 31, 42, 74, 174):
    d[off:off + 9] = bytes((1, 200, 10, 0, 40, 200, 10, 0, 0x80))
open(sys.argv[1], "wb").write(d)
PY
echo f00014 >"$M/var/lib/kawa-rgb/card"
start; secs 2; stop
eq "$(size hidraw1)" "$((1032 + 6 * 2 + 382))" "keyboard: only its selects and the frame"
eq "$(size hidraw4)" "$((185 * 2))" "board: only the frame"
eq "$(size i2c-6)" "$((64 * (1 + 6)))" "card: the ask and the zones, no save"
eq "$(cat "$M/out")" "" "and nothing to say"

case_ "a keyboard whose memory is not what we know: left alone (no burst), said once; its live frame still goes"
machine; head -c 1032 /dev/zero >"$M/dev/hidraw1"; start; secs 2; stop
eq "$(size hidraw1)" "$((1032 + 6 * 2 + 382))"
has "$(cat "$M/out")" "keyboard's memory"; eq "$(grep -c memory "$M/out")" 1 "once"

case_ "the lock screen: a fade to about 30 % (of what it looks: 7 % of the value), and back"
machine; start; secs 2; b=$(wc -l <"$M/trace"); K lock; secs 2.5
eq "$(now_of keyboard)" 18,0,0; eq "$(now_of motherboard)" 14,1,0; eq "$(now_of card)" 17,0,1; eq "$(state)" "lights dim"
# a fade, not a jump: a few steps, about a second
steps=$(col keyboard | tail -n +"$b" | uniq | wc -l); ((steps >= 5 && steps <= 8)) && _ok || _no "$steps steps down"
a=$(sizes); secs 1.5; eq "$(sizes)" "$a" "steady at the lock: nothing sent"
K unlock; secs 2.2; stop
eq "$(now_of keyboard)" 255,0,0 "unlocked: full"; eq "$(state)" "lights full"

case_ "the lock's mark left by a boot before this one: not locked"
machine; K lock; touch -d '2000-01-01' "$M/var/lib/fedokawaii-greeter/rgb-locked"; start; secs 1.5; stop
eq "$(now_of keyboard)" 255,0,0

case_ "screens off: off, then nothing sent; back: a fade up; locked meanwhile: back to the lock's level"
machine; start; secs 2; echo Off >"$M/sys/class/drm/card0-HDMI-A-1/dpms"; secs 2.5
eq "$(now_of keyboard)" 0,0,0; eq "$(now_of motherboard)" 0,0,0; eq "$(now_of card)" 0,0,0; eq "$(state)" "lights off, screens off"
a=$(sizes); d=$(size hidraw6); secs 1.5; eq "$(sizes)" "$a" "off: nothing sent to the lights"
eq "$(tail -c 64 "$M/dev/hidraw6" | head -c 6 | od -An -tx1 | tr -d ' \n')" 07ffff0a0a0a "the display out: digits it does not know"
eq "$(tail -c 64 "$M/dev/i2c-6" | od -An -tx1 -j 2 -N 1 | tr -d ' \n')" 00 "the card's own off mode"
eq "$(tail -c 185 "$M/dev/hidraw4" | od -An -tx1 -j 1 -N 1 | tr -d ' \n')" 00 "the board's own off effect"
secs 9; n=$((($(size hidraw6) - d) / 64)); ((n >= 45 && n <= 54)) && _ok || _no "the display told $n times in 10.5 s, not every 200 ms (its vendor's pace)"
eq "$(tail -c $((64 * n)) "$M/dev/hidraw6" | od -An -v -tx1 -w64 | cut -c1-18 | tr -d ' ' | sort -u)" 07ffff0a0a0a "out, every one of them (left alone, its firmware shows a 99)"
K lock; echo On >"$M/sys/class/drm/card0-HDMI-A-1/dpms"; secs 2; eq "$(now_of keyboard)" 18,0,0 "lit on the lock: dim"
eq "$(tail -c 64 "$M/dev/hidraw6" | head -c 6 | od -An -tx1 | tr -d ' \n')" 07ffff000601 "the display back at once, on the lock too"
K unlock; echo disconnected >"$M/sys/class/drm/card0-HDMI-A-1/status"; secs 2.5; eq "$(now_of keyboard)" 0,0,0 "the monitor gone from the cable: off"
stop

case_ "the display told every 200 ms, never left alone, also while the memories are written (S186: a 99 between)"
gaps() {   # the longest time in ms, over SECS, that the display got nothing (its file looked at every 20 ms)
  python3 -I - "$M/dev/hidraw6" "$1" <<'PY'
import os, sys, time
f, end = sys.argv[1], time.monotonic() + float(sys.argv[2])
was, at, worst = os.stat(f).st_size, time.monotonic(), 0.0
while time.monotonic() < end:
    time.sleep(0.02); n = os.stat(f).st_size; t = time.monotonic()
    if n != was:
        worst, was, at = max(worst, t - at), n, t
print(round(max(worst, time.monotonic() - at) * 1000))
PY
}
machine; start; secs 2.5; g=$(gaps 3); ((g <= 300)) && _ok || _no "the temperature: $g ms without a frame"
K off; g=$(gaps 4); ((g <= 300)) && _ok || _no "switched off, its memories written: $g ms without a frame"
K on; g=$(gaps 4); ((g <= 300)) && _ok || _no "switched on, its memories written: $g ms without a frame"
stop; K on

case_ "the switch: the display out and back within 150 ms, as the lights (S186: to the last device)"
last6() { tail -c 64 "$M/dev/hidraw6" | head -c 6 | od -An -tx1 | tr -d ' \n'; }
till() {   # till HEX6 — ms until the display's last frame is HEX6, at most 2 s
  local t0; t0=$(date +%s%N)
  while [[ $(last6) != "$1" ]] && (($(date +%s%N) - t0 < 2000000000)); do /bin/sleep 0.005; done
  echo $((($(date +%s%N) - t0) / 1000000))
}
machine; start; secs 3.3
for i in 1 2 3; do
  K off; ms=$(till 07ffff0a0a0a); ((ms <= 150)) && _ok || _no "out after $ms ms"
  secs 3.1; K on; ms=$(till 07ffff000601); ((ms <= 150)) && _ok || _no "back after $ms ms"
  secs 3.1
done
stop; K on

case_ "a switch while the memories are written: answered at once, the memories written again after (S228)"
upto() {   # upto KEYBOARD CARD — ms until the trace shows both, at most 3 s
  local t0 n; t0=$(date +%s%N)
  while [[ $(now_of keyboard) != "$1" || $(now_of card) != "$2" ]] && (($(date +%s%N) - t0 < 3000000000)); do /bin/sleep 0.01; done
  echo $((($(date +%s%N) - t0) / 1000000))
}
machine; start; secs 2.5; K off; secs 1.25; K on; ms=$(upto 255,0,0 240,0,20)
((ms <= 300)) && _ok || _no "on after $ms ms (the memories of off were being written)"
secs 1.3; K off; ms=$(upto 0,0,0 0,0,0); ((ms <= 300)) && _ok || _no "off after $ms ms (the memories of on were being written)"
secs 4; eq "$(cat "$M/var/lib/kawa-rgb/card")" 000000 "then the card's memory written as the switch is"
eq "$(tail -c 382 "$M/dev/hidraw1" | head -c 4 | od -An -tx1 | tr -d ' \n')$(now_of keyboard)" 080a7a010,0,0 "the keyboard's last word its live frame, dark"
stop; K on

case_ "the monitor switched off: out quickly (the owner, 19:26: a delay): a look ten times a second, 250 ms to be sure, two steps"
machine; start; secs 2; echo Off >"$M/sys/class/drm/card0-HDMI-A-1/dpms"; t0=$(date +%s%N)
while [[ $(now_of keyboard) != 0,0,0 ]] && (($(date +%s%N) - t0 < 3000000000)); do /bin/sleep 0.02; done
ms=$((($(date +%s%N) - t0) / 1000000)); ((ms <= 1100)) && _ok || _no "out after $ms ms"
stop

case_ "a modeset's moment of off: no light moves, nothing sent, the display keeps its number"
blip() { echo Off >"$M/sys/class/drm/card0-HDMI-A-1/dpms"; /bin/sleep "$1"; echo On >"$M/sys/class/drm/card0-HDMI-A-1/dpms"; /bin/sleep 0.4; }
still() {   # (nothing but the display's number since a=$(sizes))
  eq "$(sizes)" "$a" "nothing sent to the lights"; eq "$(col keyboard | sort -u)" 255,0,0 "the keyboard never moved"
  eq "$(awk '{ print $2 }' "$M/trace" | sort -u)" full "its status never moved"
  eq "$(tail -c 64 "$M/dev/hidraw6" | head -c 6 | od -An -tx1 | tr -d ' \n')" 07ffff000601 "the display kept its number"
}
machine; start; secs 3; a=$(sizes); blip 0.12; blip 0.12; still; stop

case_ "the way back from the play world (4 Nov: off 170 ms after the console changed, for up to 380 ms): the same"
machine; start; secs 3; a=$(sizes); echo tty8 >"$M/sys/class/tty/tty0/active"; secs 1
echo tty1 >"$M/sys/class/tty/tty0/active"; /bin/sleep 0.17; blip 0.38; still; stop

case_ "…but a screen that stays off right after that goes out, and a console's change alone does nothing"
machine; start; secs 3; echo tty8 >"$M/sys/class/tty/tty0/active"; /bin/sleep 0.17; echo Off >"$M/sys/class/drm/card0-HDMI-A-1/dpms"; secs 1
eq "$(state)" "lights full" "not yet"; secs 2.5; eq "$(now_of keyboard)" 0,0,0 "out"; eq "$(state)" "lights off, screens off"; stop

case_ "a sleep: out at once and the unit waits for it; awake: back"
machine; start; secs 1.5; a=$(date +%s%N); K sleep; b=$(date +%s%N)
((b - a < 1600000000)) && _ok || _no "the sleep's unit waited $(((b - a) / 1000000)) ms"
eq "$(state)" "lights off, asleep"; secs 0.8; eq "$(now_of keyboard)" 0,0,0
eq "$(tail -c 64 "$M/dev/hidraw6" | head -c 6 | od -An -tx1 | tr -d ' \n')" 07ffff0a0a0a "the display out before the sleep"
eq "$(col keyboard | tail -n 3 | sort -u | wc -l)" 1 "no fade: it goes at once"
K wake; secs 2; stop; eq "$(now_of keyboard)" 255,0,0; eq "$(state)" "lights full"
case_ "…with no service: the sleep's unit does not hang"
machine; a=$(date +%s); K sleep; rc 0 K wake; b=$(date +%s); ((b - a <= 3)) && _ok || _no "$((b - a)) s"

case_ "never a word to the keyboard while it paints: a second after its last frame, before its memory is asked (the left half, 19:15)"
machine; start; secs 2
gap=$(K off; python3 -I - "$M/dev/hidraw1" <<'PY'
import os, sys, time
f = sys.argv[1]; size = os.path.getsize(f); last_frame = None; t0 = time.time()
while time.time() - t0 < 5:
    n = os.path.getsize(f)
    if n != size:
        d = n - size; size = n
        if d >= 382 and d % 382 == 0:
            last_frame = time.time()
        elif d < 382 and last_frame:
            print(int((time.time() - last_frame) * 1000)); sys.exit(0)
    time.sleep(0.01)
print(0)
PY
)
stop; ((gap >= 900)) && _ok || _no "its memory asked $gap ms after its last frame"
K on

case_ "the switch: off for everything, in the hardware's memory too, and kept"
machine; eq "$(K state)" on "untouched: on"; start; secs 2
k=$(size hidraw1); K off; eq "$(K state)" off; eq "$(cat "$M/var/lib/fedokawaii-greeter/rgb")" off "in a file"; secs 5
eq "$(now_of keyboard)" 0,0,0; eq "$(state)" "lights switched off"
eq "$(tail -c 64 "$M/dev/hidraw6" | head -c 6 | od -An -tx1 | tr -d ' \n')" 07ffff0a0a0a "the display out with them"
# (the keyboard's stored effect: off; in this test's file, its reads stay what they were)
t=$(od -An -tx1 -v -j "$k" "$M/dev/hidraw1" | tr -d ' \n'); has "$t" "0603b60000" "the burst came"
ex=$(python3 -I -c 'import sys
d = open(sys.argv[1], "rb").read()
i = d.rfind(bytes.fromhex("0603b60000"))
print("%02x" % d[i + 21])' "$M/dev/hidraw1"); eq "$ex" 16 "its effect: off"
sv=$(python3 -I -c 'import sys
d = open(sys.argv[1], "rb").read()
print(max(d[i + 184] for i in range(0, len(d), 185)))' "$M/dev/hidraw4"); eq "$sv" 1 "the board saved"
eq "$(cat "$M/var/lib/kawa-rgb/card")" 000000 "the card told, its mark too"
stop
case_ "…kept across a restart: stays off, no frame of light"
: >"$M/trace"; start; secs 1.5; stop
eq "$(col keyboard | sort -u)" 0,0,0 "never lit"
case_ "…and on again, the memories too; toggle"
start; secs 1.8; K on; eq "$(K state)" on; secs 6; eq "$(now_of keyboard)" 255,0,0; eq "$(state)" "lights full"
eq "$(cat "$M/var/lib/kawa-rgb/card")" f00014 "the card's memory back"
K toggle; eq "$(K state)" off; K toggle; eq "$(K state)" on; stop
lacks "$(cat "$M/out")" "kawa-rgb: card"

case_ "ten toggles in a row: every off is in the trace within 150 ms, every on is full light in one step (S186)"
machine; start; secs 2.5
for i in 1 2 3 4 5 6 7 8 9 10; do
  K off; t0=$(date +%s%N); n=0
  until [[ $(now_of keyboard) == 0,0,0 && $(now_of motherboard) == 0,0,0 && $(now_of card) == 0,0,0 ]]; do /bin/sleep 0.01; n=$((n + 1)); ((n < 100)) || break; done
  ms=$((($(date +%s%N) - t0) / 1000000)); ((ms <= 150)) && _ok || _no "toggle $i: off after $ms ms"
  K on; t0=$(date +%s%N); n=0
  until [[ $(now_of keyboard) == 255,0,0 && $(now_of motherboard) == 200,10,0 && $(now_of card) == 240,0,20 ]]; do /bin/sleep 0.01; n=$((n + 1)); ((n < 100)) || break; done
  ms=$((($(date +%s%N) - t0) / 1000000)); ((ms <= 150)) && _ok || _no "toggle $i: on after $ms ms"
done
stop

case_ "a boot with the switch off (r28-f05): no light, no digit, through everything that lights them"
machine; K off; blocks "$M/dev/hidraw1" 1 255 0 0; start; secs 2.5
ex=$(python3 -I -c 'import sys
d = open(sys.argv[1], "rb").read()
i = d.rfind(bytes.fromhex("0603b60000"))
print("%02x" % d[i + 21])' "$M/dev/hidraw1"); eq "$ex" 16 "the keyboard's memory, lit before: off"
eq "$(cat "$M/var/lib/kawa-rgb/card")" 000000 "the card's memory"
K lock; secs 1; K unlock; secs 1
echo Off >"$M/sys/class/drm/card0-HDMI-A-1/dpms"; secs 1; echo On >"$M/sys/class/drm/card0-HDMI-A-1/dpms"; secs 1
a=$(date +%s%N); K sleep; b=$(date +%s%N)
((b - a < 1000000000)) && _ok || _no "the sleep's unit waited $(((b - a) / 1000000)) ms for nothing"
eq "$(state)" "lights off, asleep"; K wake; secs 1; eq "$(state)" "lights switched off"
rm -r "$M/sys/class/hidraw/hidraw1" "$M/dev/hidraw1"; secs 3
hid hidraw9 0000258A 00000049 usb-0000:15:00.4-3/input1; blocks "$M/dev/hidraw9" 1 255 0 0; secs 3
has "$(K status)" "keyboard ok"; stop
eq "$(tail -c 382 "$M/dev/hidraw9" | head -c 7 | od -An -tx1 | tr -d ' \n')" 080a7a01000000 "replugged: its live frame dark"
for l in motherboard keyboard card; do eq "$(col "$l" | sort -u)" 0,0,0 "$l never lit"; done
eq "$(col display | sort -u)" -1 "no digit shown"
eq "$(od -An -v -tx1 -w64 "$M/dev/hidraw6" | cut -c1-18 | tr -d ' ' | sort -u)" 07ffff0a0a0a "the display only told it is out"

case_ "a device failing (a write error) is let go, and found again"
machine; rm "$M/dev/hidraw1"; ln -s /dev/full "$M/dev/hidraw1"; start; secs 3
has "$(K status)" "keyboard missing"; has "$(K status)" "motherboard ok"
rm "$M/dev/hidraw1"; blocks "$M/dev/hidraw1" 1 255 0 0; secs 3
has "$(K status)" "keyboard ok"
eq "$(tail -c 382 "$M/dev/hidraw1" | head -c 7 | od -An -tx1 | tr -d ' \n')" 080a7a01ff0000 "its colour sent again"
stop

case_ "a device gone (replugged), on the same node and on a new one: found, its colour sent again"
machine; start; secs 1.5; a=$(size hidraw4); cp "$M/dev/hidraw4" "$M/hold"; rm "$M/dev/hidraw4"; cp "$M/hold" "$M/dev/hidraw4"; secs 4.5
[[ $(size hidraw4) -gt $a ]] && _ok || _no "the board got nothing after coming back"
has "$(K status)" "motherboard ok"
rm -r "$M/sys/class/hidraw/hidraw1" "$M/dev/hidraw1"; secs 3; has "$(K status)" "keyboard missing"
hid hidraw9 0000258A 00000049 usb-0000:15:00.4-3/input1; blocks "$M/dev/hidraw9" 1 255 0 0; secs 3; stop
[[ $(size hidraw9) -gt 1032 ]] && _ok || _no "not found on hidraw9"

case_ "the card's bus failing: let go, found again, all its zones told"
machine; rm "$M/dev/i2c-6"; ln -s /dev/full "$M/dev/i2c-6"; start; secs 3
has "$(K status)" "card missing"
rm "$M/dev/i2c-6"; : >"$M/dev/i2c-6"; secs 3.5; stop
has "$(K status)" "card ok"
eq "$(bytes_at i2c-6 0 2)" 1001 "the ask again"

case_ "nothing there (a VM): it runs, finds nothing, says so, writes nothing"
machine; rm -r "$M/sys/class/hidraw" "$M/sys/class/i2c-dev" "$M/dev"/*; start; secs 2
s=$(K status); has "$s" "keyboard missing"; has "$s" "card missing"; has "$s" "display missing"; has "$s" "motherboard missing"
kill -0 "$PID" && _ok || _no "it died"; stop; eq "$(cat "$M/out")" "" "silent"

case_ "another card's OEM bus, a keyboard of another make: not touched"
machine; echo 0x1002 >"$M/sys/class/i2c-dev/i2c-6/subsystem_vendor"
sed -i 's/0000258A/0000BEEF/' "$M/sys/class/hidraw/hidraw1/device/uevent"; a=$(size hidraw1); start; secs 2; stop
eq "$(size i2c-6) $(size hidraw1)" "0 $a"

case_ "a conf it cannot use: says so and stops (no default colour)"
machine; printf 'motherboard 255 0 0\nkeyboard 255 0\ncard 255 0 0\ndim 30\n' >"$M/etc/fedokawaii/rgb.conf"; rc 1 K run
has "$(K run 2>&1)" "needs a line for each"
printf 'motherboard 300 0 0\nkeyboard 255 0 0\ncard 255 0 0\ndim 30\n' >"$M/etc/fedokawaii/rgb.conf"; rc 1 K run
printf 'motherboard 255 0 0\nkeyboard 255 0 0\ncard 255 0 0\n' >"$M/etc/fedokawaii/rgb.conf"; rc 1 K run
rm "$M/etc/fedokawaii/rgb.conf"; rc 1 K run

case_ "the repo's conf: every device, in range"
machine; cp "$REPO/configs/system/etc/fedokawaii/rgb.conf" "$M/etc/fedokawaii/rgb.conf"; start; secs 1; stop; eq "$(cat "$M/out")" ""
has "$(state)" "lights full"

case_ "the unit is the system's, from boot: nothing of a session in it (4 Nov: the display stayed dark after a reboot)"
U=$REPO/configs/system/etc/systemd/system/kawa-rgb.service
has "$(cat "$U")" "WantedBy=multi-user.target"
eq "$(grep -cE '^(User|Group|PartOf|BindsTo|Requires|Requisite)=|graphical-session|default\.target|user@' "$U")" 0
eq "$(find "$REPO/configs/home" -name 'kawa-rgb*' | wc -l)" 0

case_ "a headless desktop (the kit, the regress checks) never reaches the real lights"
has "$(cat "$REPO/tools/hl-dwl.sh")" 'KAWA_RGB_ROOT="$rt/no-lights"'

case_ "the command line; a status with no service; a switch it cannot write"
rc 2 "$BIN"; rc 2 "$BIN" nonsense; rc 2 "$BIN" run --trace; rc 2 "$BIN" on off
machine; rc 1 K status
rm -r "$M/var/lib/fedokawaii-greeter"; rc 1 K off; rc 1 K lock; rc 0 K unlock; eq "$(K state)" on
done_

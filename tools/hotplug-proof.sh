#!/usr/bin/env bash
# tools/hotplug-proof.sh — a monitor dropping off the cable and coming back, for real: a test
# dwl on the graphics card the desktop does not draw on, one of that card's screen sockets
# forced connected (sysfs status "on", with the desktop monitor's own EDID: the same modes),
# then disconnected and connected again (amdgpu's trigger_hotplug sends the event: the sysfs
# write alone sends none) — the kernel's own hotplug, as when the monitor is switched off at
# its button, or drops off the cable asleep. Nothing reaches the desktop: another card, a
# runtime dir of its own, no input devices (keys go in through the virtual keyboard, wtype).
# Three X11 windows (tools/xconf.c) on tag 3: A and B tiled, C floating at a place it asked
# for, focused. Checks, CYCLES times (default 5):
#   1 the X11 windows asking for new sizes while no monitor is there: dwl lives (it crashed on
#     exactly that on 26 Oct 12:22 — configurex11 with no monitor — and the session ended)
#   2 the monitor comes back on the tag it showed, in its layout, at the mode it had (not its
#     preferred one), the same window focused, the floating one where it was; and (once, at
#     the end) the spiral's mfact as it was set (A's width)
#   3 turned off (wlopm) before it dropped off: it comes back still off (no wl_output then:
#     wlopm cannot reach it); a key let go leaves it dark, a key pressed lights it, at its
#     mode, and kawa-display --hotplug runs then — not while it stays dark
#     — and the same lit by a client of the output protocol (wlr-randr --on, as kanshi would)
#   4 every time it is back and lit (by the cable, by the key, by wlr-randr): its wallpaper and
#     its bar (swaybg and waybar — their own clients make them anew for the new output) are
#     back, drawn and done before its first picture — no frame drawn before (dwl's frame log:
#     the D lines of wholearm, the F lines of rendermon), not at the 1 s cap; the bar's two
#     modules (one at once, one after 40 ms) and the wallpaper on the screen after it. A
#     passing surface drawing itself all the while (a second waybar with no zone of its own
#     and a CSS animation: a notice, a menu) does not keep the picture waiting
#   5 locked (gtklock), turned off, dropped off, back dark, a key: the picture waits for the
#     lock to have drawn itself on the new output (D lock drawn before D whole), then the
#     lock on the screen — not the desktop
#   sudo bash tools/hotplug-proof.sh [DWL]     DWL: the binary to test (default: the invoking
#                                             user's ~/.local/src/dwl/dwl); CYCLES=N in the env
# Exit 0 every check passed · 1 one failed (each printed) · 2 cannot run here
set -u
[[ $EUID -eq 0 ]] || { echo "hotplug-proof: needs root (a card of its own, debugfs): sudo bash $0" >&2; exit 2; }
here=$(cd "$(dirname "$0")" && pwd)
user=${SUDO_USER:-$(logname 2>/dev/null)}
uhome=$(getent passwd "$user" | cut -d: -f6)
dwl=${1:-$uhome/.local/src/dwl/dwl}
cycles=${CYCLES:-5}
[[ -x $dwl ]] || { echo "hotplug-proof: no dwl at $dwl" >&2; exit 2; }
for t in wlr-randr wlopm wtype cc grim swaybg waybar dbus-run-session gtklock; do
  command -v "$t" >/dev/null || { echo "hotplug-proof: $t is missing" >&2; exit 2; }
done

# the card the desktop draws on (its dwl's WLR_DRM_DEVICES) is left alone; the test takes
# another, one nothing has open, and a socket of it with nothing plugged in
livepid=$(pgrep -u "$user" -xo dwl)
live=$( [[ -n $livepid ]] && tr '\0' '\n' <"/proc/$livepid/environ" | sed -n 's/^WLR_DRM_DEVICES=//p')
card="" conn=""
for d in /sys/class/drm/card[0-9]*; do
  c=${d##*/}
  [[ $c == *-* || /dev/dri/$c == "$live" ]] && continue
  fuser -s "/dev/dri/$c" 2>/dev/null && continue
  for k in "$d"-HDMI-A-* "$d"-DP-*; do
    [[ -e $k/status && $(<"$k/status") == disconnected ]] || continue
    card=$c conn=${k##*/"$c"-}
    break 2
  done
done
[[ -n $card ]] || { echo "hotplug-proof: no free card with an empty screen socket (the desktop uses ${live:-?})" >&2; exit 2; }
status=/sys/class/drm/$card-$conn/status
dbg=/sys/kernel/debug/dri/${card#card}/$conn
[[ -e $dbg/edid_override ]] || { echo "hotplug-proof: no debugfs for $card $conn" >&2; exit 2; }
edid=""
for e in /sys/class/drm/"${live##*/}"-*/edid; do      # (sysfs says size 0: read a byte)
  [[ -n $(head -c1 "$e" 2>/dev/null | od -An) ]] && { edid=$e; break; }
done

T=$(mktemp -d /tmp/hotplug.XXXXXX)
fails=0 pid=""
declare -A xp
plug() { echo on >"$status"; echo 1 >"$dbg/trigger_hotplug"; }
unplug() { echo off >"$status"; echo 0 >"$dbg/trigger_hotplug"; }
# the socket as it was: no EDID of its own, its state asked of the cable ("detect": amdgpu
# keeps the forced screen's stand-in until an unplug event clears it) — disconnected
restore() {
  printf reset >"$dbg/edid_override" 2>/dev/null
  echo detect >"$status" 2>/dev/null
  echo 0 >"$dbg/trigger_hotplug" 2>/dev/null
}
ended() { ! kill -0 "$1" 2>/dev/null; }
# the layer clients end with the test dwl (their display gone): waybar's dbus-run-session then
# takes its own bus down — killed itself, it would leave that bus running
clientsend() {
  local p
  for p in ${bgpid:-} ${barpid:-} ${lockpid:-}; do wait_for 5 ended "$p" || kill -9 "$p" 2>/dev/null; done
  bgpid="" barpid="" lockpid=""
}
cleanup() {
  [[ -n $pid ]] && kill "$pid" 2>/dev/null && wait "$pid" 2>/dev/null
  clientsend
  restore
  rm -rf "$T"
}
trap cleanup EXIT
pass() { printf '  ✔ %s\n' "$1"; }
fail() { printf '  ✘ %s\n' "$1"; fails=$((fails + 1)); }
# wait_for SECONDS COMMAND… — until the command succeeds (0) or the time is up (1)
wait_for() {
  local end=$((SECONDS + $1)); shift
  until "$@"; do ((SECONDS >= end)) && return 1; sleep 0.1; done
}

cc -O2 -o "$T/xconf" "$here/xconf.c" -lxcb || exit 2
mkdir -p "$T/bin"
# kawa-display stands in: each call noted (dwl runs it when a monitor comes, or lights)
printf '#!/bin/sh\necho "$*" >>%q/kawa-display.calls\n' "$T" >"$T/bin/kawa-display"
chmod +x "$T/bin/kawa-display"
printf '#!/bin/sh\necho "$DISPLAY" >%q/display\nexec cat >%q/status\n' "$T" "$T" >"$T/startup.sh"
chmod +x "$T/startup.sh"
chmod 700 "$T"

[[ -n $edid ]] && cat "$edid" >"$dbg/edid_override"
plug
env -i PATH="$T/bin:/usr/local/bin:/usr/bin:/bin" HOME="$T" XDG_RUNTIME_DIR="$T" \
  LIBSEAT_BACKEND=noop WLR_BACKENDS=drm WLR_DRM_DEVICES="/dev/dri/$card" WLR_RENDERER=gles2 \
  DWL_FRAMELOG="$T/frames.log" "$dwl" -s "$T/startup.sh" >"$T/dwl.out" 2>"$T/dwl.err" &
pid=$!
wl() { local s; for s in "$T"/wayland-[0-9]; do break; done; WAYLAND_DISPLAY=${s##*/} XDG_RUNTIME_DIR=$T "$@"; }
randr() { wl wlr-randr 2>/dev/null | awk -v o="$conn" '$1 == o { on = 1; next } /^[^ ]/ { on = 0 } on'; }
enabled() { randr | grep -q "Enabled: $1"; }
current() { randr | sed -n 's/^ *\([0-9]*x[0-9]*\) px, \([0-9.]*\) Hz.*current.*/\1@\2/p'; }
last() { grep "^$conn $1 " "$T/status" 2>/dev/null | tail -1 | cut -d' ' -f3-; }
seltags() { last tags | cut -d' ' -f2; }
calls() { if [[ -e $T/kawa-display.calls ]]; then wc -l <"$T/kawa-display.calls"; else echo 0; fi; }
gone() { ! randr | grep -q Enabled; }
more() { (($(calls) > $1)); }
key() { wl wtype -s 600 "$@" 2>/dev/null; }
geoms() { grep -c '^geom' "$T/x.$1" 2>/dev/null; }
newer() { (($(geoms "$1") > $2)); }
# geom NAME — where window NAME is (its xconf prints it on SIGUSR2)
geom() {
  local n
  n=$(geoms "$1")
  kill -USR2 "${xp[$1]}"
  wait_for 3 newer "$1" "${n:-0}"
  grep '^geom' "$T/x.$1" | tail -1 | cut -d' ' -f2-
}
xwin() {     # xwin NAME — a window titled NAME, mapped
  DISPLAY=$(cat "$T/display") "$T/xconf" "$1" >"$T/x.$1" 2>&1 &
  xp[$1]=$!
  wait_for 10 grep -qs mapped "$T/x.$1"
}

echo "hotplug-proof: $dwl on $card ($conn${edid:+, the EDID of ${edid%/edid}}), desktop on ${live:-?}, $cycles cycles"
if ! wait_for 15 enabled yes || ! wait_for 10 test -s "$T/display"; then
  echo "hotplug-proof: the test dwl did not come up — its log:" >&2; tail -n 15 "$T/dwl.err" >&2; exit 2
fi
sleep 1
# (4) the desktop's own layer clients on it, cut off from everything else as dwl is: a
# wallpaper of one colour, a bar of one colour with two modules in another
cat >"$T/bar.json" <<'BAR'
{ "layer": "top", "position": "top", "height": 27,
  "modules-left": ["custom/now", "custom/late"],
  "custom/now": { "exec": "echo now", "interval": 3600 },
  "custom/late": { "exec": "sleep 0.04; echo late", "interval": 3600 } }
BAR
printf '* { font-family: monospace; font-size: 14px; min-height: 0; border: none; }
window#waybar { background: #00ff00; color: #ff00ff; }
#custom-now { margin-right: 24px; }\n' >"$T/bar.css"
client() {
  local s; for s in "$T"/wayland-[0-9]; do break; done
  env -i PATH="$T/bin:/usr/local/bin:/usr/bin:/bin" HOME="$T" XDG_RUNTIME_DIR="$T" \
    WAYLAND_DISPLAY="${s##*/}" GDK_BACKEND=wayland NO_AT_BRIDGE=1 "$@"
}
# a passing surface on top, no zone of its own, drawing itself every frame (a CSS animation)
cat >"$T/spin.json" <<'BAR'
{ "layer": "top", "position": "bottom", "height": 27, "exclusive": false,
  "modules-right": ["custom/spin"],
  "custom/spin": { "exec": "echo spin", "interval": 3600 } }
BAR
printf '* { font-family: monospace; font-size: 14px; min-height: 0; border: none; }
window#waybar { background: #0000ff; color: #ffffff; }
#custom-spin { animation: spin 0.5s linear infinite; }
@keyframes spin { from { color: #ffffff; } to { color: #808080; } }\n' >"$T/spin.css"
client swaybg -c '#0000ff' >"$T/swaybg.log" 2>&1 & bgpid=$!
# (waybar wants a session bus: one of its own, which starts nothing — no portals)
printf '<busconfig><type>session</type><listen>unix:dir=%s</listen><auth>EXTERNAL</auth>
<policy context="default"><allow send_destination="*" eavesdrop="true"/><allow eavesdrop="true"/><allow own="*"/></policy></busconfig>\n' \
  "$T" >"$T/bus.conf"
client dbus-run-session --config-file="$T/bus.conf" -- sh -c 'waybar -c "$1/bar.json" -s "$1/bar.css" >"$1/waybar.log" 2>&1 &
waybar -c "$1/spin.json" -s "$1/spin.css" >"$1/spin.log" 2>&1 & wait' sh "$T" >/dev/null 2>&1 & barpid=$!
for b in waybar spin; do
  wait_for 15 grep -qs "Bar configured" "$T/$b.log" || { echo "hotplug-proof: the bar ($b) did not come up — its log:" >&2; tail -n 5 "$T/$b.log" >&2; exit 2; }
done
sleep 0.5
# (set up) a mode other than the preferred one; tag 3; A and B tiled in the spiral, its mfact
# raised twice; C floating at x 300 y 200, focused; the layout of Super+T
pref=$(randr | sed -n 's/^ *\([0-9]*x[0-9]*\) px, \([0-9.]*\) Hz.*preferred.*/\1@\2/p' | head -1)
kept=$(randr | sed -n 's/^ *\([0-9]*x[0-9]*\) px, \([0-9.]*\) Hz.*/\1@\2/p' | grep -v -x "$pref" | head -1)
[[ -n $kept ]] && wl wlr-randr --output "$conn" --mode "${kept%@*}@${kept#*@}Hz" 2>/dev/null
first_lt=$(last layout)
key -M logo -k 3 -m logo
{ xwin A && xwin B; } || { echo "hotplug-proof: the X11 windows did not map" >&2; exit 2; }
sleep 0.5
a0=$(geom A)
key -M logo -k l -m logo; key -M logo -k l -m logo; sleep 0.5
a_mfact=$(geom A)
xwin C || exit 2
sleep 0.5
key -M logo -M shift -k space -m shift -m logo; sleep 0.3
kill -HUP "${xp[C]}"; sleep 0.5
key -M logo -k t -m logo; sleep 0.5
want_tags=$(seltags) want_lt=$(last layout) want_mode=$(current) want_title=$(last title) want_c=$(geom C)
# (each a state the monitor would not get by itself — else a pass would prove nothing)
if [[ $want_tags != 4 || $want_lt == "$first_lt" || -z $want_mode || $want_mode == "$pref" \
      || $want_title != C || $a_mfact == "$a0" || -z $want_c ]]; then
  echo "hotplug-proof: could not set the state up (tags ${want_tags:-?}, layout ${want_lt:-?} from ${first_lt:-?}, mode ${want_mode:-?}, preferred ${pref:-?}, focus ${want_title:-?}, A ${a0:-?} → ${a_mfact:-?}, C ${want_c:-?})" >&2
  exit 2
fi
echo "  (state: tag 3, layout $want_lt, $want_mode, focus C at $want_c, A $a_mfact)"

for i in $(seq "$cycles"); do
  # 1 the monitor drops off; the X11 windows ask for new sizes with no monitor there
  unplug
  wait_for 10 gone || fail "cycle $i: the monitor did not go when the cable said so"
  for w in A B C; do kill -USR1 "${xp[$w]}"; done
  sleep 1.5
  if kill -0 "$pid" 2>/dev/null; then pass "cycle $i: X11 windows resizing with no monitor: dwl lives"
  else fail "cycle $i: dwl died with no monitor while X11 windows asked for new sizes"; exit 1; fi
  # 2 back as it was
  n=$(calls)
  plug
  wait_for 10 enabled yes || fail "cycle $i: the monitor did not come back on"
  sleep 0.7
  got="tags $(seltags) · $(last layout) · $(current) · focus $(last title) · C at $(geom C)"
  if [[ $got == "tags $want_tags · $want_lt · $want_mode · focus $want_title · C at $want_c" ]]; then
    pass "cycle $i: back as it was ($got)"
  else
    fail "cycle $i: back as $got"
  fi
  wait_for 3 more "$n" || fail "cycle $i: kawa-display did not run as it came"
done
grep -q '^sent' "$T/x.A" || fail "the X11 windows never sent their requests (xconf: $(tail -1 "$T/x.A"))"
key -M logo -k s -m logo; sleep 0.6
a_end=$(geom A)
[[ $a_end == "$a_mfact" ]] && pass "the spiral's mfact kept (A at $a_end; $a0 before Super+L)" \
  || fail "mfact lost: A at $a_end, was $a_mfact"

# 3 turned off, dropped off, back: still off until woken
wl wlopm --off "$conn" >/dev/null 2>&1
wait_for 5 enabled no || fail "wlopm --off did not turn it off"
unplug; wait_for 10 gone
n=$(calls)
plug
sleep 2
enabled no && pass "back while turned off: still off" || fail "back while turned off: lit by the cable"
[[ $(calls) == "$n" ]] && pass "kawa-display waits while it is dark" || fail "kawa-display ran while it stayed dark"
key -p Shift_L
sleep 1
enabled no && pass "a key let go leaves it dark" || fail "a key let go lit it"
key -P Shift_L -p Shift_L
wait_for 5 enabled yes && pass "a key pressed lights it" || fail "a key pressed did not light it"
[[ $(current) == "$want_mode" ]] && pass "lit at the mode it had ($want_mode)" || fail "lit at $(current), not $want_mode"
[[ $(seltags) == "$want_tags" ]] && pass "lit on the tag it showed" || fail "lit on tags $(seltags), not $want_tags"
wait_for 3 more "$n" && pass "kawa-display --hotplug ran as it lit" || fail "kawa-display did not run as it lit"
kill -0 "$pid" 2>/dev/null || fail "dwl died"
# 3b the same, lit by a client of the output protocol (wlr-randr --on — kanshi would) — once
# the key's picture is shown (turned off and dropped off mid-hold, that hold never ends: its
# monitor is gone, its frames with it)
sleep 1.5
wl wlopm --off "$conn" >/dev/null 2>&1
wait_for 5 enabled no || fail "wlopm --off did not turn it off (3b)"
unplug; wait_for 10 gone
n=$(calls)
plug
sleep 2
enabled no || fail "back while turned off (3b): lit by the cable"
wl wlr-randr --output "$conn" --on --mode "${want_mode%@*}@${want_mode#*@}Hz" >/dev/null 2>&1
wait_for 5 enabled yes && pass "wlr-randr --on lights it" || fail "wlr-randr --on did not light it"
[[ $(current) == "$want_mode" ]] && pass "lit by wlr-randr at the mode it had ($want_mode)" || fail "lit by wlr-randr at $(current), not $want_mode"
wait_for 3 more "$n" && pass "kawa-display --hotplug ran as wlr-randr lit it" || fail "kawa-display did not run as wlr-randr lit it"

# 4 the screen it lit onto: the bar (a band of #00ff00 with its two modules' words in
# #ff00ff, two runs of them) over the wallpaper (#0000ff) — then the frame log, written out
# as the test dwl ends (shown on an empty tag)
sleep 1.5
key -M logo -k 9 -m logo; sleep 1          # (an empty tag: the wallpaper, not the windows)
# look FILE — of a shot: the green band's share of row 13 (%), the module runs in it, the
# wallpaper at three places (1/0), the lock's red share of the whole screen (%)
look() {
  python3 -I - "$1" <<'PX'
import sys
d = open(sys.argv[1], 'rb').read()
parts, i = [], 0
while len(parts) < 4:                     # P6, width, height, maxval — whitespace between
    while d[i:i + 1].isspace(): i += 1
    j = i
    while not d[j:j + 1].isspace(): j += 1
    parts.append(d[i:j]); i = j
w, h = int(parts[1]), int(parts[2]); px = d[i + 1:]
at = lambda x, y: px[3 * (y * w + x):3 * (y * w + x) + 3]
band = sum(at(x, 13) == b'\x00\xff\x00' for x in range(w)) * 100 // w
cols = [any(at(x, y)[0] > 128 and at(x, y)[2] > 128 and at(x, y)[1] < 128 for y in range(27))
        for x in range(w)]
runs, prev = 0, False
for i, c in enumerate(cols):
    if c and not prev and (i < 8 or not any(cols[i - 8:i])): runs += 1
    prev = c
wall = all(at(x, y) == b'\x00\x00\xff' for x, y in ((w // 2, h // 2), (5, h - 5), (w - 5, 40)))
red = sum(px[k:k + 3] == b'\xff\x00\x00' for k in range(0, 3 * w * h, 3 * 7)) * 100 // len(range(0, 3 * w * h, 3 * 7))
print(band, runs, int(wall), red)
PX
}
if wl grim -t ppm -o "$conn" "$T/shot.ppm" 2>/dev/null; then
  read -r band runs wall _ < <(look "$T/shot.ppm")
  ((${band:-0} >= 50 && ${runs:-0} == 2 && ${wall:-0} == 1)) \
    && pass "lit onto its bar (both modules) and its wallpaper" \
    || fail "lit onto band ${band:-?} %, ${runs:-?} module runs, wallpaper ${wall:-?} (want ≥ 50, 2, 1)"
else
  fail "no shot of the screen it lit (grim)"
fi

# 5 locked: off, dropped off, back dark, a key — the lock's own picture first (gtklock, red)
printf 'window { background: #ff0000; }\n' >"$T/lock.css"
client gtklock -s "$T/lock.css" >"$T/gtklock.log" 2>&1 & lockpid=$!
lockred() { wl grim -t ppm -o "$conn" "$T/lock.ppm" 2>/dev/null && (($(look "$T/lock.ppm" | cut -d' ' -f4) >= 80)); }
if wait_for 10 lockred; then
  wl wlopm --off "$conn" >/dev/null 2>&1
  wait_for 5 enabled no || fail "wlopm --off did not turn it off (locked)"
  unplug; wait_for 10 gone
  plug
  sleep 2
  enabled no || fail "back while turned off (locked): lit by the cable"
  key -P Shift_L -p Shift_L
  wait_for 5 enabled yes && pass "locked: a key pressed lights it" || fail "locked: a key pressed did not light it"
  sleep 1.5
  if wl grim -t ppm -o "$conn" "$T/lock2.ppm" 2>/dev/null; then
    read -r band _ _ red < <(look "$T/lock2.ppm")
    ((${red:-0} >= 80 && ${band:-1} == 0)) && pass "locked: lit onto the lock (${red} % of it the lock's red, no bar)" \
      || fail "locked: lit onto ${red:-?} % lock, the bar's band ${band:-?} % (want ≥ 80, 0)"
  else
    fail "no shot of the locked screen it lit (grim)"
  fi
else
  fail "gtklock did not lock the test dwl — its log: $(tail -n 2 "$T/gtklock.log" | tr '\n' ' ')"
fi
kill "$pid" 2>/dev/null; wait "$pid" 2>/dev/null; pid=""
clientsend
want=$((cycles + 3))
while IFS= read -r line; do
  case $line in ok*) pass "${line#ok }" ;; *) fail "$line" ;; esac
done < <(python3 -I - "$T/frames.log" "$conn" "$want" "${want_mode#*@}" <<'FL'
import sys
log, conn, want, hz = sys.argv[1], sys.argv[2], int(sys.argv[3]), float(sys.argv[4])
holds, cur = [], None
for line in open(log, errors='replace'):
    f = line.split()
    if len(f) < 3 or f[2] != conn: continue
    if f[0] == 'D' and f[3] == 'held': cur = {'t0': int(f[1]), 'whole': None, 'lock': None, 'shown': None, 'F': 0, 'L': 0, 'part': 0}; holds.append(cur)
    elif cur is None or cur['shown']: continue
    elif f[0] == 'D' and f[3] == 'whole': cur['whole'] = int(f[1])
    elif f[0] == 'D' and f[3] == 'lock': cur['lock'] = int(f[1])
    elif f[0] == 'D' and f[3] == 'shown': cur['shown'] = (int(f[1]), ' '.join(f[4:]))
    elif f[0] == 'F': cur['F'] += 1
    elif f[0] == 'L': cur['L'] += 1; cur['part'] += f[-1] == '1'
print(('ok ' if len(holds) == want else '') + f"{len(holds)} times back and held (of {want}: each cable cycle, the key, wlr-randr, the key while locked)")
for n, h in enumerate(holds, 1):
    s = h['shown']
    if not s or not h['whole']: print(f"back {n}: never whole ({h})"); continue
    ms = lambda t: (t - h['t0']) / 1000
    locked = n == want
    # (the frames of what draws itself answered once a refresh, not at the processor's speed:
    # the passing surface's animation at most one picture a refresh, the rest a handful)
    paced = h['L'] <= ms(s[0]) * hz / 1000 + 15
    ok = s[1] == 'settled' and h['F'] == 0 and paced and (not locked or (h['lock'] is not None and h['lock'] <= h['whole']))
    lk = (f"the lock drawn at {ms(h['lock']):.0f} ms, " if h['lock'] is not None else "the lock never drawn, ") if locked else ""
    print(('ok ' if ok else '') + f"back {n}{' (locked)' if locked else ''}: {lk}whole at {ms(h['whole']):.0f} ms, shown {s[1]} at {ms(s[0]):.0f} ms, {h['L']} layer commits{'' if paced else ' (more than one a refresh)'} ({h['part']} new pictures of the bar and wallpaper), {h['F']} frames drawn before")
FL
)

((fails == 0)) && { echo "hotplug-proof: all passed"; exit 0; }
echo "hotplug-proof: $fails failed — the test dwl's log: $T/dwl.err (kept)"; trap - EXIT
kill "$pid" 2>/dev/null; restore
exit 1

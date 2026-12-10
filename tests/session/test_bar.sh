#!/usr/bin/env bash
# tests/session/test_bar.sh — the bar's buttons are lit (class "active") exactly while what
# they opened is on screen: kawa-bar's markers and their pids (the panel's own for its panels
# and dropdowns and the launcher — the panel's toggling: tests/menus/test_panel.sh; kawa-menu
# --launcher asks it), kawa-term --float's windows, the long-running modules woken by a poke, an opener
# killed with kill -9 (its button dark at the next poke); no tooltip while lit; and waybar's
# config and style: every opener apart from the bar, a click running only its command, no box
# (the patches are pictures), a tooltip or none (never the word "false").
. "$(dirname "$0")/../lib/harness.sh"
. "$(dirname "$0")/lib.sh"
. "$(dirname "$0")/../menus/lib.sh"

setup() {
  session_sandbox; waybar_up
  export FZ=$TMP/fz WAYLAND_DISPLAY=wayland-test
  mkdir -p "$FZ" "$TMP/bin"; : >"$FZ/answers"
  cp "$REPO/tests/menus/fake_panel" "$STUBS/kawa-panel"; chmod 755 "$STUBS/kawa-panel"   # (the menus' backend)
  . "$HOME/.config/fedokawaii/icons.sh"
  # a bar button's script, as kawa-calendar is: its rows into a dropdown (kawa-menu knows it
  # by its name)
  for s in kawa-calendar kawa-timer; do
    printf '#!/bin/bash\nprintf "a\\nb\\n" | kawa-menu --drop --width 32 "$@" >/dev/null\n' >"$TMP/bin/$s"; chmod 755 "$TMP/bin/$s"
  done
}
R=""; setrun() { R=$XDG_RUNTIME_DIR; }
alive() { sleep 300 >/dev/null 2>&1 6>&- 7>&- & P=$!; BG_PIDS+=("$P"); }   # a live opener: its pid in P
dead() { local p; sleep 0 >/dev/null 2>&1 & p=$!; wait "$p"; echo "$p"; }
until_() { local i; for ((i = 0; i < 1000; i++)); do eval "$1" && return 0; nap 0.01; done; return 1; }
wbexec() { python3 -B -c 'import json,sys; sys.path.insert(0,sys.argv[1]); import parsecheck as p
c=json.loads(p.strip_jsonc(open(sys.argv[2]).read())); print(c[sys.argv[3]][sys.argv[4]])' "$REPO/tests/static" "$REPO/configs/home/.config/waybar/config.jsonc" "$1" "${2:-exec}"; }

# ── kawa-bar: each item, lit by its marker's live pid ─────────────────────────────────
case_ "the items at rest: the arrow (it runs on, asleep until woken), the date \"Thu 06 Nov\""
setup; setrun
ARROW="{\"text\":\"$ICON_ARROW_DOWN_BAR\"}"; ARROW_LIT="{\"text\":\"$ICON_ARROW_DOWN_BAR\",\"class\":\"active\"}"
# the arrow: one line, then nothing until a wake (no frames, no timer: an idle bar draws nothing)
timeout -s TERM 1.2 kawa-bar menu >"$TMP/cat" 2>&1; eq "$?" 124 "the arrow runs on (waybar's long-running module)"
eq "$(cat "$TMP/cat")" "$ARROW" "one line at rest, no other in 1.2 s"
compgen -G "$R/kawa-bar.wake.*" >/dev/null && _no "its fifo left behind" || _ok
eq "$(LC_ALL=tr_TR.UTF-8 kawa-bar date)" "{\"text\":\"$(LC_ALL=C date '+%a %d %b')\"}" "today, in English whatever the language"
eq "$(TZ=UTC0 FAKETIME= bash -c 'printf() { if [[ $1 == -v && $3 == *"%("* ]]; then builtin printf -v "$2" "$3" 1767225600; else builtin printf "$@"; fi; }; export -f printf; kawa-bar date')" \
  '{"text":"Thu 01 Jan"}' "1 January 2026: the day in two figures: ten characters always (S171)"
eq "$(TZ=UTC0 FAKETIME= bash -c 'printf() { if [[ $1 == -v && $3 == *"%("* ]]; then builtin printf -v "$2" "$3" 1794441600; else builtin printf "$@"; fi; }; export -f printf; kawa-bar date')" \
  '{"text":"Thu 12 Nov"}' "12 November 2026: the owner's own"
kawa-bar day >/dev/null 2>&1; eq "$?" 2 "no day's kanji any more (S109.3c): kawa-bar day is no item"
alive; echo "$P kawa-calendar" >"$R/kawa-drop.open"
eq "$(kawa-bar date)" "{\"text\":\"$(LC_ALL=C date '+%a %d %b')\",\"class\":\"active\"}" "lit while the calendar is open"
rm -f "$R/kawa-drop.open"

case_ "each item and its marker: lit only while the pid in it lives (and, for a dropdown, only its own script's)"
alive; p=$P; d=$(dead)
while read -r item mark name; do
  rm -f "$R"/kawa-*.open
  rc 1 kawa-bar --lit "$item"
  if [[ $name == - ]]; then echo "$p" >"$R/$mark"; else echo "$p $name" >"$R/$mark"; fi
  rc 0 kawa-bar --lit "$item"
  if [[ $name != - ]]; then echo "$p kawa-power" >"$R/$mark"; rc 1 kawa-bar --lit "$item"; fi
  echo "$d${name/#-/}" >"$R/$mark"; [[ $name != - ]] && echo "$d $name" >"$R/$mark"; rc 1 kawa-bar --lit "$item"
  for junk in "" "-1" "0" "abc" "x $p"; do printf '%s\n' "$junk" >"$R/$mark"; rc 1 kawa-bar --lit "$item"; done
done <<'EOF'
launcher kawa-launcher.open -
date kawa-drop.open kawa-calendar
time kawa-drop.open kawa-timer
drives kawa-drop.open kawa-drives
weather kawa-drop.open kawa-weather
layout kawa-drop.open kawa-tag
memory kawa-term-btop.open -
volume kawa-panel-sound.open -
brightness kawa-panel-brightness.open -
menu kawa-panel.open -
mode kawa-drop.open kawa-quick
EOF
rm -f "$R"/kawa-*.open

case_ "lit: the arrow and the others take the class \"active\"; a module's own line keeps its classes"
alive; p=$P; echo "$p" >"$R/kawa-panel.open"
eq "$(timeout -s TERM 0.1 kawa-bar menu)" "$ARROW_LIT" "open: the arrow lit"
kawa-bar menu >"$TMP/cat" 2>&1 & cp_=$!; BG_PIDS+=("$cp_")
until_ 'compgen -G "$R/kawa-bar.wake.$cp_" >/dev/null' || _no "no fifo"
rm -f "$R/kawa-panel.open"; kawa-dwlstatus --wake
until_ '[[ $(tail -n 1 "$TMP/cat") != *active* ]]' && _ok || _no "closed and woken, the arrow still lit: $(tail -n 1 "$TMP/cat")"
echo "$p" >"$R/kawa-panel.open"; kawa-dwlstatus --wake
until_ '[[ $(tail -n 1 "$TMP/cat") == *active* ]]' && _ok || _no "opened and woken, the arrow not lit"
kill "$cp_"; wait "$cp_" 2>/dev/null
echo "$p" >"$R/kawa-panel-brightness.open"
eq "$(kawa-bar brightness -- echo '{"text":"x","class":"a"}')" '{"text":"x","class":["a","active"]}'
eq "$(kawa-bar brightness -- echo '{"text":"x","class":["a","count"]}')" '{"text":"x","class":["active","a","count"]}'
eq "$(kawa-bar brightness -- echo '{"text":"x","tooltip":"t"}')" '{"text":"x","tooltip":"","class":"active"}' "lit: no tooltip (it would show behind its menu)"
eq "$(kawa-bar weather -- echo '{"text":"x","tooltip":"a \"b\" · c","class":"hot"}')" '{"text":"x","tooltip":"a \"b\" · c","class":"hot"}' "not lit: the tooltip as it came"
echo "$p kawa-weather" >"$R/kawa-drop.open"
eq "$(kawa-bar weather -- echo '{"text":"x","tooltip":"a \"b\" · c","class":"hot"}')" '{"text":"x","tooltip":"","class":["hot","active"]}' "lit: none (quotes inside it too)"
rm -f "$R/kawa-drop.open"
eq "$(kawa-bar brightness -- true)" "" "nothing printed: nothing added (the module hidden)"
rc 3 kawa-bar brightness -- sh -c 'echo "{\"text\":\"\"}"; exit 3'
rm -f "$R/kawa-panel-brightness.open"
eq "$(kawa-bar brightness -- echo '{"text":"x","class":"a"}')" '{"text":"x","class":"a"}' "not lit: the line as it came"
case_ "the mode tile: the quiet bell while do not disturb is on, the monitor while a screen is shared — each an icon alone (14 px, no air of its own), with a tooltip that says what it is; nothing otherwise"
stub makoctl 'echo do-not-disturb'
eq "$(kawa-bar mode)" "{\"text\":\"$ICON_TILE_BELL_OFF_BAR\",\"class\":\"dnd\",\"tooltip\":\"do not disturb\"}"
stub makoctl 'printf "sharing\ndefault\n"'
eq "$(kawa-bar mode)" "{\"text\":\"$ICON_SHARE_BAR\",\"class\":\"share\",\"tooltip\":\"sharing screen\"}"
stub makoctl 'printf "do-not-disturb\nsharing\n"'
has "$(kawa-bar mode)" "\"text\":\"$ICON_SHARE_BAR\"" "both held back: the screen being shared is what shows"
stub makoctl 'echo default'; eq "$(kawa-bar mode)" '{"text":""}' "nothing held back: nothing (the module hidden)"
lacks "$(kawa-bar mode)" "$ICON_TILE_BELL_OFF_BAR"
case_ "the mode tile is lit by its own dropdown (kawa-quick dnd: kawa-drop.open naming kawa-quick), its tooltip emptied — not by quick settings' panel (the arrow's), not by another script's dropdown"
stub makoctl 'echo do-not-disturb'
alive; p=$P
echo "$p kawa-quick" >"$R/kawa-drop.open"
eq "$(kawa-bar mode)" "{\"text\":\"$ICON_TILE_BELL_OFF_BAR\",\"class\":[\"dnd\",\"active\"],\"tooltip\":\"\"}" "lit while its dropdown is open"
rc 0 kawa-bar --lit mode
echo "$p kawa-calendar" >"$R/kawa-drop.open"
eq "$(kawa-bar mode)" "{\"text\":\"$ICON_TILE_BELL_OFF_BAR\",\"class\":\"dnd\",\"tooltip\":\"do not disturb\"}" "another script's dropdown open: not lit"
rm -f "$R/kawa-drop.open"; echo "$p" >"$R/kawa-panel.open"
eq "$(kawa-bar mode)" "{\"text\":\"$ICON_TILE_BELL_OFF_BAR\",\"class\":\"dnd\",\"tooltip\":\"do not disturb\"}" "quick settings open: the arrow is lit, this tile is not"
rc 1 kawa-bar --lit mode; rc 0 kawa-bar --lit menu
rm -f "$R/kawa-panel.open"
echo "$p kawa-quick" >"$R/kawa-drop.open"; kill -9 "$p"; wait "$p" 2>/dev/null
eq "$(kawa-bar mode)" "{\"text\":\"$ICON_TILE_BELL_OFF_BAR\",\"class\":\"dnd\",\"tooltip\":\"do not disturb\"}" "its opener killed: dark at the next run"
rm -f "$R/kawa-drop.open"
stub makoctl 'printf "sharing\n"'; alive; echo "$P kawa-quick" >"$R/kawa-drop.open"
eq "$(kawa-bar mode)" "{\"text\":\"$ICON_SHARE_BAR\",\"class\":[\"share\",\"active\"],\"tooltip\":\"\"}" "the sharing monitor is the same tile: lit by the same dropdown"
rm -f "$R/kawa-drop.open"
case_ "the quiet bell's tooltip: \"do not disturb\", and — for a timed one (kawa-dnd.until: EPOCH CHOICE) — \"do not disturb until H:MM\", the hour as the clock writes it without a leading zero; an end gone by or a broken record: the plain words"
stub makoctl 'echo do-not-disturb'
end=$(( $(date +%s) + 5400 )); want=$(date -d "@$end" '+%-H:%M')
echo "$end hour" >"$R/kawa-dnd.until"
eq "$(kawa-bar mode)" "{\"text\":\"$ICON_TILE_BELL_OFF_BAR\",\"class\":\"dnd\",\"tooltip\":\"do not disturb until $want\"}" "a timed one"
[[ $want =~ ^([0-9]|1[0-9]|2[0-3]):[0-5][0-9]$ ]] && _ok || _no "the hour [$want] is not H:MM"
echo "$end morning" >"$R/kawa-dnd.until"
has "$(kawa-bar mode)" "\"tooltip\":\"do not disturb until $want\"" "the morning's the same"
for junk in "$(( $(date +%s) - 60 )) hour" "0 hour" "soon hour" "" "x"; do
  printf '%s\n' "$junk" >"$R/kawa-dnd.until"
  eq "$(kawa-bar mode)" "{\"text\":\"$ICON_TILE_BELL_OFF_BAR\",\"class\":\"dnd\",\"tooltip\":\"do not disturb\"}" "[$junk]: the plain words"
done
rm -f "$R/kawa-dnd.until"
eq "$(kawa-bar mode)" "{\"text\":\"$ICON_TILE_BELL_OFF_BAR\",\"class\":\"dnd\",\"tooltip\":\"do not disturb\"}" "no record: the plain words"
echo "$end hour" >"$R/kawa-dnd.until"; stub makoctl 'printf "sharing\n"'
eq "$(kawa-bar mode)" "{\"text\":\"$ICON_SHARE_BAR\",\"class\":\"share\",\"tooltip\":\"sharing screen\"}" "sharing: its own words, a timed record or not"
rm -f "$R/kawa-dnd.until"
case_ "misuse"
rc 2 kawa-bar; rc 2 kawa-bar frobnicate; rc 2 kawa-bar --lit; rc 2 kawa-bar drives x; rc 0 kawa-bar --help

# ── kill -9: the button dark within one poke ─────────────────────────────────────────
case_ "quick settings killed with kill -9 (no trap runs): the arrow dark at the next poke"
setup; setrun
cat_ex=$(wbexec custom/menu)
printf '#!/bin/bash\necho $$ >"$XDG_RUNTIME_DIR/kawa-panel.open"\nkawa-dwlstatus --poke 15\nexec sleep 300\n' >"$TMP/bin/kawa-panel"; chmod 755 "$TMP/bin/kawa-panel"
"$TMP/bin/kawa-panel" & kp=$!; BG_PIDS+=("$kp")
until_ '[[ -s $R/kawa-panel.open ]]'; nap 0.2
eq "$(pokes)" "15" "the arrow poked (the mode tile not: it has a dropdown of its own)"
sh -c "exec $cat_ex" >"$TMP/cat" 2>&1 & cm=$!; BG_PIDS+=("$cm")   # (the arrow runs on: its last line is what the bar shows)
until_ '[[ $(tail -n 1 "$TMP/cat") == *active* ]]' && _ok || _no "not lit while it runs"
kill -9 "$kp"; wait "$kp" 2>/dev/null
kawa-dwlstatus --poke 15; pokes >/dev/null  # the next poke, whoever sends it: the module looks again (its fifo woken)
until_ '[[ -s $TMP/cat && $(tail -n 1 "$TMP/cat") != *active* ]]' && _ok || _no "lit still: its marker is left, its pid dead"
kill "$cm"; wait "$cm" 2>/dev/null
case_ "the panel killed with kill -9 under a dropdown: its button dark at the next run (the marker's pid dead)"
alive; p=$P; echo "$p kawa-calendar" >"$R/kawa-drop.open"
d=$(LC_ALL=C date '+%a %d %b')
eq "$(kawa-bar date)" "{\"text\":\"$d\",\"class\":\"active\"}"
kill -9 "$p"; wait "$p" 2>/dev/null
eq "$(kawa-bar date)" "{\"text\":\"$d\"}" "dark at the next run"
rm -f "$R/kawa-drop.open"

# ── the launcher: the panel's, lit while it shows it ──────────────────────────────────
case_ "the launcher (Super+Space; no button on the bar): the panel's — kawa-menu --launcher asks it (\"toggle launcher\"), nothing else"
setup; setrun; menus_sandbox; setrun
reset_calls; rc 0 kawa-menu --launcher
until_ 'grep -q "^kawa-panel toggle launcher$" "$CALLS"' && _ok || _no "the panel was not asked: $(tr '\n' '|' <"$CALLS")"
eq "$(grep -c . "$CALLS")" 1 "one line, no menu of its own"
rc 2 kawa-menu --launcher --drop
case_ "the launcher's marker, there exactly while the panel shows it: written by the panel's own mark() (its pid), read by kawa-bar; dark once it is taken away, or its pid dead"
out=$(python3 -I -B - "$REPO/bin/kawa-panel" <<'EOF' 2>&1
import importlib.machinery as m, importlib.util as u, os, subprocess, sys
sys.modules["gi"] = None
l = m.SourceFileLoader("kp", sys.argv[1]); k = u.module_from_spec(u.spec_from_loader("kp", l)); l.exec_module(k)
lit = lambda: subprocess.call(["kawa-bar", "--lit", "launcher"])
k.mark("launcher", True)
print(lit(), open(k.MARKS["launcher"]).read().strip() == str(os.getpid()))
k.mark("launcher", False)
print(lit(), os.path.exists(k.MARKS["launcher"]))
EOF
)
eq "$out" "0 True
1 False"
dead >"$R/kawa-launcher.open"; rc 1 kawa-bar --lit launcher; rm -f "$R/kawa-launcher.open"

# ── the pokes and the wakes ──────────────────────────────────────────────────────────
case_ "kawa-dwlstatus --poke N pokes those alone (+15 no longer the mode tile's: it has its own dropdown); every poke wakes the long-running modules' fifos"
setup; setrun
kawa-dwlstatus --poke 15; eq "$(pokes)" "15"
kawa-dwlstatus --poke 19 20; eq "$(pokes)" "19 20"
mkfifo "$R/kawa-bar.wake.$$" "$R/kawa-bar.wake.$(dead)"; exec 6<>"$R/kawa-bar.wake.$$"
kawa-dwlstatus --wake; read -r -t 1 -u 6 && _ok || _no "--wake: no line in the live module's fifo"
eq "$(compgen -G "$R/kawa-bar.wake*" | wc -l)" 1 "the dead module's fifo taken away"
kawa-dwlstatus --poke 16; read -r -t 1 -u 6 && _ok || _no "--poke: no wake"
rc 2 kawa-dwlstatus --wake x
exec 6<&-; rm -f "$R/kawa-bar.wake.$$"

case_ "memory: not on the bar while it is calm (S172) — there, and lit, while btop's window (kawa-term --float --once btop) is open; gone at the next wake once its pid is"
printf 'MemTotal: 33554432 kB\nMemAvailable: 27262976 kB\n' >"$TMP/mi"
KAWA_PROC_MEMINFO=$TMP/mi KAWA_MEM_EVERY=30 kawa-mem >"$TMP/mem" & BG_PIDS+=($!)
until_ '[[ -s $TMP/mem ]]'; eq "$(tail -n1 "$TMP/mem")" '{"text":""}' "calm, 18 %: nothing"
alive; p=$P; echo "$p" >"$R/kawa-term-btop.open"; kawa-dwlstatus --wake
until_ 'grep -q active "$TMP/mem"' && _ok || _no "not lit after a wake: $(tail -n1 "$TMP/mem")"
has "$(tail -n1 "$TMP/mem")" '"class":["calm","active"]'; has "$(tail -n1 "$TMP/mem")" "\"text\":\"${ICON_BAR_MEMORY}6.0G\""
kill -9 "$p"; wait "$p" 2>/dev/null; kawa-dwlstatus --wake
until_ '[[ $(tail -n1 "$TMP/mem") != *active* ]]' && _ok || _no "still lit: $(tail -n1 "$TMP/mem")"
eq "$(tail -n1 "$TMP/mem")" '{"text":""}' "btop gone: off the bar again"
case_ "the time: the clock and its menu's light (kawa-timer bar); the timer a cell of its own (kawa-timer bar timer), lit with it, empty while none runs"
kawa-timer bar >"$TMP/time" & BG_PIDS+=($!)
kawa-timer bar timer >"$TMP/tcell" & BG_PIDS+=($!)
until_ '[[ -s $TMP/tcell ]]'; eq "$(tail -n1 "$TMP/tcell")" '{"text":""}' "no timer: an empty cell (waybar hides it)"
until_ '[[ -s $TMP/time ]]'
# ("07:23:05 PM", the design of 17 Nov 2026, S172: two figures always, no class at any hour; AM/PM 6 px on from
# ink to ink — the last figure's 2 px of air and 4 —, in the mood's accent, colors.sh's C_ACCENT)
. "$HOME/.config/fedokawaii/current/colors.sh"
H0="(0[1-9]|1[0-2]):[0-5][0-9]:[0-5][0-9]$ICON_GAP$ICON_GAP<span color='#$C_ACCENT'>[AP]M</span>\""
T_RE="($H0)"
TA_RE="($H0),\"class\":\"active\""
[[ $(tail -n1 "$TMP/time") =~ ^\{\"text\":\"$T_RE\}$ ]] && _ok || _no "$(tail -n1 "$TMP/time")"
alive; p=$P; echo "$p kawa-timer" >"$R/kawa-drop.open"; kawa-dwlstatus --wake
until_ '[[ $(tail -n1 "$TMP/time") == *active* ]]' && _ok || _no "not lit: $(tail -n1 "$TMP/time")"
kawa-timer start 10
until_ '[[ $(tail -n1 "$TMP/tcell") == *timer* ]]'
[[ $(tail -n1 "$TMP/tcell") =~ ^\{\"text\":\"$ICON_BAR_HOURGLASS(10:00|09:5[0-9])\",\"class\":\[\"timer\",\"active\"\]\}$ ]] && _ok || _no "the timer: $(tail -n1 "$TMP/tcell")"
[[ $(tail -n1 "$TMP/time") =~ ^\{\"text\":\"$TA_RE\}$ ]] && _ok || _no "the clock keeps to the time: $(tail -n1 "$TMP/time")"
kill -9 "$p"; wait "$p" 2>/dev/null; kawa-dwlstatus --wake
until_ '[[ $(tail -n1 "$TMP/time") != *active* && $(tail -n1 "$TMP/tcell") != *active* ]]' && _ok || _no "still lit: $(tail -n1 "$TMP/time") $(tail -n1 "$TMP/tcell")"
has "$(tail -n1 "$TMP/tcell")" '"class":"timer"'
kawa-timer cancel
until_ '[[ $(tail -n1 "$TMP/tcell") == "{\"text\":\"\"}" ]]' && _ok || _no "cancelled, still shown: $(tail -n1 "$TMP/tcell")"
case_ "the volume: not on the bar as it starts (S172); PipeWire's level, mute and default output shown as they change (pw-mon's Node and Metadata blocks) — the sign, 6 px, the value —, lit by the sound panel, and gone two seconds after the last change"
echo "Volume: 0.62" >"$TMP/vol"
stub wpctl 'cat "$TMP/vol"'
mkfifo "$TMP/pw"; exec 7<>"$TMP/pw"
stub pw-mon 'exec cat "$TMP/pw"'
kawa-volume bar >"$TMP/v" 7>&- & vp=$!; BG_PIDS+=("$vp")
until_ '[[ -s $TMP/v ]]'
eq "$(tail -n1 "$TMP/v")" '{"text":""}' "as it starts: nothing (the level is in quick settings)"
echo "Volume: 0.25 [MUTED]" >"$TMP/vol"; n=$(wc -l <"$TMP/v")
printf 'added:\n\tid: 50\n\ttype: PipeWire:Interface:Client (version 3)\n' >&7; nap 0.3
eq "$(wc -l <"$TMP/v")" "$n" "a Client (every wpctl is one) changes nothing: no loop"
printf 'changed:\n\tid: 43\n\ttype: PipeWire:Interface:Node (version 3)\n' >&7
until_ '[[ $(tail -n1 "$TMP/v") == *off* ]]' && _ok || _no "the mute not drawn: $(tail -n1 "$TMP/v")"
eq "$(tail -n1 "$TMP/v")" "{\"text\":\"${ICON_BAR_VOL_MUTE} off\",\"tooltip\":\"muted\",\"class\":\"muted\"}" "(in the slot of four letters, S206.3e)"
for l in 0.00:$ICON_BAR_VOL_0 0.01:$ICON_BAR_VOL_1 0.25:$ICON_BAR_VOL_1 0.26:$ICON_BAR_VOL_2 0.50:$ICON_BAR_VOL_2 0.51:$ICON_BAR_VOL_3 0.76:$ICON_BAR_VOL_4 1.20:$ICON_BAR_VOL_4; do
  echo "Volume: ${l%%:*}" >"$TMP/vol"; printf 'changed:\n\ttype: PipeWire:Interface:Metadata (version 3)\n' >&7
  until_ '[[ $(tail -n1 "$TMP/v") == *"\"text\":\"${l#*:}"[\ 0-9][\ 0-9][0-9]%* && $(tail -n1 "$TMP/v") != *off* ]]' && _ok || _no "at ${l%%:*}: $(tail -n1 "$TMP/v")"
done
alive; p=$P; echo "$p" >"$R/kawa-panel-sound.open"; kawa-dwlstatus --poke 16
until_ '[[ $(tail -n1 "$TMP/v") == *active* ]]' && _ok || _no "not lit by the sound panel: $(tail -n1 "$TMP/v")"
kill -9 "$p"; wait "$p" 2>/dev/null; kawa-dwlstatus --poke 16
until_ '[[ $(tail -n1 "$TMP/v") != *active* ]]' && _ok || _no "still lit: $(tail -n1 "$TMP/v")"
has "$(tail -n1 "$TMP/v")" "\"text\":\"${ICON_BAR_VOL_4}120%\"" "(still there: its two seconds are not over)"
nap 2.4; eq "$(tail -n1 "$TMP/v")" '{"text":""}' "two seconds after the last change: gone"
case_ "a pushed level that is not one (bad mute, leading zero, junk) changes nothing and never ends the module (s60f1)"
echo "Volume: 0.40" >"$TMP/vol"; printf 'changed:\n\ttype: PipeWire:Interface:Node (version 3)\n' >&7
until_ '[[ $(tail -n1 "$TMP/v") == *"40%"* ]]'
for l in "volume 40 0" "volume 1000 0" "volume abc 0" "volume 50 1 2" "volume 50 x"; do printf '%s\n' "$l" 1<>"$R/kawa-bar.volume.$vp"; done
printf '\n' 1<>"$R/kawa-bar.wake.$vp"; nap 0.5
kill -0 "$vp" 2>/dev/null && _ok || _no "the module ended on a bad push"
eq "$(tail -n1 "$TMP/v")" "{\"text\":\"${ICON_BAR_VOL_2} 40%\",\"tooltip\":\"volume 40%\"}" "(the digits at the slot's right end: nothing beside moves, S206.3e)"
printf 'volume 08 0\n' 1<>"$R/kawa-bar.volume.$vp"
until_ '[[ $(tail -n1 "$TMP/v") == *"\"text\":\"${ICON_BAR_VOL_1}  8%"* ]]' && _ok || _no "a leading zero: $(tail -n1 "$TMP/v")"
case_ "PipeWire gone (pw-mon ends): the module ends, its feeder and fifo with it (waybar starts it again)"
exec 7>&-                                    # (pw-mon's stand-in reads the end of its pipe)
until_ '! kill -0 '"$vp"' 2>/dev/null' && _ok || _no "still running"
until_ '[[ ! -e $R/kawa-bar.wake.'"$vp"' ]]' && _ok || _no "its fifo stayed"

case_ "kawa-term --float --once: its marker holds its pid while the window is open, gone after; the module woken both times"
setup; setrun
mkfifo "$R/kawa-bar.wake.$$"; exec 6<>"$R/kawa-bar.wake.$$"
stub footclient 'sleep 0.5'
kawa-term --float --once btop btop 112x33 -- btop & f=$!
until_ '[[ -s $R/kawa-term-btop.open ]]'; eq "$(cat "$R/kawa-term-btop.open")" "$f"
read -r -t 1 -u 6 && _ok || _no "not woken as it opened"
wait "$f"; [[ -e $R/kawa-term-btop.open ]] && _no "the marker stayed" || _ok
read -r -t 1 -u 6 && _ok || _no "not woken as it closed"
stub footclient 'exec sleep 31.5'; kawa-term --float --once btop btop 112x33 -- btop & f=$!
until_ '[[ -s $R/kawa-term-btop.open ]]'; s=$(pgrep -P "$f" -x sleep)   # (the window's stand-in: exactly that one ends, after)
kill -TERM "$f"; [[ -n $s ]] && kill "$s" 2>/dev/null; wait "$f" 2>/dev/null
[[ -e $R/kawa-term-btop.open ]] && _no "killed (TERM): the marker stayed" || _ok
exec 6<&-

# ── the config and the style ─────────────────────────────────────────────────────────
case_ "waybar's config: every button that opens something runs it apart (setsid -f) — or asks the panel, which takes no time (kawa-quick); no module waits on 'interval: once'; a click runs only its command (\"exec-on-event\": false)"
C=$REPO/configs/home/.config/waybar/config.jsonc
python3 -B - "$REPO/tests/static" "$C" <<'EOF' && _ok || _no "see above"
import json, sys
sys.path.insert(0, sys.argv[1]); import parsecheck as p
c = json.loads(p.strip_jsonc(open(sys.argv[2]).read())); bad = 0
openers = {"kawa-menu", "kawa-calendar", "kawa-timer", "kawa-drives", "kawa-weather", "kawa-term", "kawa-panel", "kawa-downloads", "kawa-quick"}
asks = ([], ["sound"], ["brightness"])     # kawa-quick asking the running panel through its fifo: bash alone, no time
for k, v in c.items():
    if not isinstance(v, dict): continue
    if v.get("interval") == "once": print(k, "interval once"); bad = 1
    for e in ("on-click", "on-click-right", "on-click-middle"):
        cmd = v.get(e, "")
        w = cmd.split()
        if w and w[0] in openers and not (w[0] == "kawa-quick" and w[1:] in asks): print(k, e, cmd, "— not apart from the bar"); bad = 1
        if w[:2] == ["setsid", "-f"] and w[2] not in openers: print(k, e, cmd, "— apart, but opens nothing"); bad = 1
    if k.startswith("custom/") and "on-click" in v and v.get("exec-on-event") is not False:
        print(k, "— a click runs its module's command again (exec-on-event)"); bad = 1
sys.exit(bad)
EOF
eq "$(wbexec custom/volume on-click)" "kawa-quick sound"
python3 -I - "$REPO/configs/home/.config/waybar/config.jsonc" <<'EOF' && _ok || _no "no brightness tile on the bar: it lives in quick settings alone (S87)"
import json, re, sys
c = json.loads(re.sub(r"(?m)^\s*//.*$", "", open(sys.argv[1]).read()))
sys.exit("custom/brightness" in c or any("custom/brightness" in g.get("modules", []) for g in c.values() if isinstance(g, dict)) or "custom/brightness" in c["modules-right"])
EOF
eq "$(wbexec custom/menu on-click)" "kawa-quick" "the arrow: quick settings, asked of the panel (S99)"
python3 -I - "$REPO/configs/home/.config/waybar/config.jsonc" "$REPO/configs/home/.config/waybar/style.css" <<'EOF' && _ok || _no "the gear is back, or the arrow is not the right end (S99)"
import json, re, sys
c = json.loads(re.sub(r"(?m)^\s*//.*$", "", open(sys.argv[1]).read()))
sys.exit("custom/gear" in c or c["modules-right"] != ["group/status", "custom/menu"] or "gear" in open(sys.argv[2]).read())
EOF
eq "$(wbexec custom/mode on-click)" "setsid -f kawa-quick dnd" "the mode tile: do not disturb's own dropdown, apart from the bar (a menu waits for its answer)"
eq "$(wbexec custom/volume on-click-right) | $(wbexec custom/volume on-scroll-up) | $(wbexec custom/volume on-scroll-down)" "kawa-volume mute | kawa-volume up 2 | kawa-volume down 2"
eq "$(wbexec custom/weather on-click)" "setsid -f kawa-weather --menu"
eq "$(wbexec custom/date on-click)" "setsid -f kawa-calendar"
eq "$(wbexec custom/time on-click)" "setsid -f kawa-timer"
case_ "each lit item's module answers the signal its opener pokes (the panel's: its panels, dropdowns and the launcher)"
for m in custom/date:19 custom/drives:13 custom/weather:18 custom/mode:12; do
  eq "$(wbexec "${m%:*}" signal)" "${m#*:}" "${m%:*}"
done
eq "$(python3 -I -B -c 'import importlib.machinery as m, importlib.util as u, sys
sys.modules["gi"] = None
l = m.SourceFileLoader("kp", sys.argv[1]); k = u.module_from_spec(u.spec_from_loader("kp", l)); l.exec_module(k)
print(*[f"{c}:{k.poke_sigs("menu " + c)}" for c in ("kawa-calendar", "kawa-drives", "kawa-weather", "kawa-tag", "kawa-timer", "kawa-quick", "kawa-nothing")])' "$REPO/bin/kawa-panel")" \
  "kawa-calendar:[19] kawa-drives:[13] kawa-weather:[18] kawa-tag:[9] kawa-timer:[] kawa-quick:[12] kawa-nothing:None" "the panel pokes each dropdown's button with its module's signal (the timer's: woken; do not disturb's: the mode tile's +12; a menu with no button on the bar: none)"
eq "$(python3 -I -B -c 'import importlib.machinery as m, importlib.util as u, sys
sys.modules["gi"] = None
l = m.SourceFileLoader("kp", sys.argv[1]); k = u.module_from_spec(u.spec_from_loader("kp", l)); l.exec_module(k)
print(k.POKE["launcher"], k.poke_sigs("launcher"))' "$REPO/bin/kawa-panel")" "20 [20]" "the launcher: the panel pokes the scroll's +20"
case_ "tooltips: a module either says what it is and does (a string from its JSON), or none at all (\"tooltip\": false) — never a JSON false (waybar shows the word)"
python3 -B - "$REPO/tests/static" "$C" <<'EOF' && _ok || _no "see above"
import json, sys
sys.path.insert(0, sys.argv[1]); import parsecheck as p
c = json.loads(p.strip_jsonc(open(sys.argv[2]).read())); bad = 0
says = {"custom/mode", "custom/mem", "custom/volume", "custom/weather"}
for k, v in c.items():
    if not isinstance(v, dict) or not k.startswith("custom/") or "exec" not in v and "format" not in v: continue
    if k in says:
        if "tooltip" in v: print(k, "has a tooltip of its own: none in the config"); bad = 1
    elif v.get("tooltip") is not False: print(k, "says nothing: \"tooltip\": false"); bad = 1
sys.exit(bad)
EOF
lacks "$(grep -h -- '"tooltip":false\|tooltip: false\|"tooltip": false' "$REPO"/bin/kawa-* 2>/dev/null)" tooltip "a script's JSON with a tooltip of false"
case_ "the style (the bar is a window, S172): its ground the windows', its border the thin rule's, yellow only in its corners (the stair, S221: never gold, the brass); no picture but a tooltip's stair (its frame the windows', S232); every colour one of waybar.css's tokens; one accent, no blue, no teal; every lit item recoloured, nothing else; nothing animated"
S_=$REPO/configs/home/.config/waybar/style.css
grep -q '^  background-color: @ground;$' "$S_" && grep -q '^  border: 1px solid @rule;$' "$S_" && _ok || _no "the bar's box: not the windows' ground and the thin rule's border"
eq "$(grep -o '@yellow' "$S_" | wc -l)" 32 "yellow: the sixteen blocks of the four corners, nothing else"
toks=" $(sed -n 's/^@define-color \([a-z-]*\) .*/\1/p' "$REPO/configs/home/.config/fedokawaii/themes/dark/waybar.css" | tr '\n' ' ')"
eq "$toks" " surface text ground faint muted rule yellow accent accent-text " "waybar.css: these and no more"
eq " $(sed -n 's/^@define-color \([a-z-]*\) .*/\1/p' "$REPO/configs/home/.config/fedokawaii/themes/light/waybar.css" | tr '\n' ' ')" "$toks" "light: the same names"
bad=""; for u in $(sed 's#/\*.*\*/##' "$S_" | grep -o '@[a-z-]*' | grep -v '^@import$' | sort -u); do [[ $toks == *" ${u#@} "* ]] || bad+=" $u"; done
eq "${bad:-none}" none "style.css names a colour waybar.css does not define"
eq "$(grep -o 'url(' "$S_" | wc -l)" 5 "five pictures named: the theme's colours and a tooltip's four stair corners"
grep -q '^  border: 1px solid @rule;$' <(sed -n '/^tooltip {/,/^}/p' "$S_") && _ok || _no "the tooltip's hairline: not the bar's own rule"
lacks "$(cat "$S_")" "@keyframes" "no animation in the style"
lacks "$(grep -v '^ *\(/\*\|\*\)' "$S_")" "transition" "no transition in the style"
lacks "$(grep -v '^ *\(/\*\|\*\)' "$S_")" "opacity" "nothing fades (S162.1)"
has "$(cat "$S_")" ".tag.selected, .tag.urgent { color: @accent; }" "where you are: the accent"
for m in custom-menu custom-mem custom-volume custom-weather custom-date custom-time custom-kb; do
  grep -q "#$m:hover" "$S_" && _ok || _no "#$m has no lit look"
done
python3 -I - "$S_" <<'EOF' && _ok || _no "see above"
import re, sys
css = re.sub(r"/\*.*?\*/", "", open(sys.argv[1]).read(), flags=re.S); bad = 0
for sel, body in re.findall(r"([^{}]+)\{([^}]*)\}", css):
    if ".active" in sel or ":hover" in sel:
        props = {p.split(":")[0].strip() for p in body.split(";") if ":" in p}
        if "button" not in sel and props != {"color"}: print(sel.strip(), "changes", props); bad = 1
sys.exit(bad)
EOF

done_

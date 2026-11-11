#!/usr/bin/env bash
# tests/menus/test_timer.sh — kawa-timer (a click on the bar's time): the menu, a timer and a
# stopwatch in $XDG_RUNTIME_DIR, the bar's module drawing them (a waybar restart included), the
# end's one critical notice with the bell and its chime, cancel. notify-send and pw-play are
# stand-ins; the bar runs for real, read through a pipe.
. "$(dirname "$0")/../lib/harness.sh"
. "$(dirname "$0")/lib.sh"
# shellcheck source=/dev/null
. "$REPO/configs/home/.config/fedokawaii/icons.sh"

BARS=() NB=0
setup() { menus_sandbox; stub notify-send; stub pw-play; }
st() { cat "$XDG_RUNTIME_DIR/kawa-timer" 2>/dev/null; }
rings() { pgrep -u "$UID" -f '(^|/)kawa-timer ring [0-9]+$' | grep -c .; }
bar_up() {   # bar_up [timer] — a bar's clock (or, with timer, its timer cell) of its own (as waybar starts one per monitor), its lines in $TMP/bar.N (N: 0, 1, …)
  local n=$NB; NB=$((NB + 1)); : >"$TMP/bar.$n"
  kawa-timer bar "$@" >>"$TMP/bar.$n" 2>&1 & BARS+=($!)
  for _ in {1..50}; do [[ -s $TMP/bar.$n ]] && return; sleep 0.02; done
}
bars_down() { local p; for p in "${BARS[@]}"; do kill "$p" 2>/dev/null; wait "$p" 2>/dev/null; done; BARS=(); }
on_exit 'bars_down; pkill -u "$UID" -f "(^|/)kawa-timer ring [0-9]+$" 2>/dev/null'
last() { tail -n1 "$TMP/bar.${1:-0}"; }
settles() {   # settles MS FILE PATTERN — FILE's last line matches PATTERN (a bash regex) within MS ms
  local t0=${EPOCHREALTIME/./}
  while (( (${EPOCHREALTIME/./} - t0) / 1000 < $1 )); do
    [[ $(tail -n1 "$2") =~ $3 ]] && return 0; sleep 0.01
  done
  return 1
}
within() {   # within MS FILE TEXT — TEXT shows in a line of FILE within MS milliseconds
  local t0=${EPOCHREALTIME/./}
  while (( (${EPOCHREALTIME/./} - t0) / 1000 < $1 )); do
    grep -qF -- "$3" "$2" && return 0; sleep 0.01
  done
  return 1
}

# ── the menu ─────────────────────────────────────────────────────────────────────────
case_ "the clock's menu: a heading, 5 · 10 · 25 · 45 · 60 min and a stopwatch, under the bar; no cancel while none runs"
setup; answer esc; rc 0 kawa-timer
rows=$(fz_rows)
eq "$(sed -n 1p <<<"$rows")" "part	@hourglass	timer" "the heading: the hourglass and timer"
U=$'\x1f'
eq "$(sed -n '2,6p' <<<"$rows" | tr '\n' '|')" "row		 5$U min			1|row		10$U min			2|row		25$U min			3|row		45$U min			4|row		60$U min			5|" "a row a length, aligned: no icon (the hourglass is the heading's), the figures right-aligned, the unit muted, its key at the end"
eq "$(sed -n 7p <<<"$rows")" "row	@stopwatch	stopwatch			s" "the stopwatch its own picture"
lacks "$rows" cancel; eq "$(wc -l <<<"$rows")" 7
eq "$(fz_arg drop)" set "a dropdown, as the calendar"; eq "$(fz_arg middle)" set "from the bar's middle, as the calendar"; eq "$(fz_arg select)" "" "(the panel's cursor on its first choice: 5 min)"
eq "$(fz_arg width)" "" "sized to its content"
fits
case_ "Esc, a click outside: nothing set"
for a in esc lost; do setup; answer "$a"; rc 0 kawa-timer; eq "$(st)" ""; done

case_ "25 min picked: the state says when it ends, one waiter left behind, and the menu offers cancel"
setup; answer "pick 25$U"; t0=$EPOCHSECONDS; kawa-timer
read -r k end m set <<<"$(st)"
eq "$k" timer; eq "$m" 25
(( end - t0 >= 1500 && end - t0 <= 1501 )) && _ok || _no "ends $((end - t0)) s from now, not 1500"
[[ $set =~ ^[01][0-9]:[0-5][0-9]\ [AP]M$ ]] && _ok || _no "set at [$set], not as the bar's clock writes it"
eq "$(rings)" 1 "one waiter"
answer esc; kawa-timer; has "$(fz_rows)" "row	@cross	cancel the timer			c"
T=$'\t'; [[ $(fz_rows | sed -n 2p) =~ ^sand${T}${end}${T}1500$ ]] && _ok || _no "the running timer, its sand bar under the heading: $(fz_rows | sed -n 2p)"
case_ "another timer takes the first one's place (one waiter, the new end)"
answer "pick  5$U"; kawa-timer
eq "$(rings)" 1; read -r _ end2 m _ <<<"$(st)"; eq "$m" 5; ((end2 < end)) && _ok || _no "the 25 min one still stands"
case_ "cancel from the menu: the state and the waiter gone, quietly (a timer has nothing to tell)"
answer "pick cancel"; kawa-timer
eq "$(st)" ""; eq "$(rings)" 0; not_called '^notify-send'

# ── the bar ──────────────────────────────────────────────────────────────────────────
case_ "the bar: the clock the time alone, always; the timer a cell of its own — empty while none runs, at once beside the clock when one is set (its colour the class's: style.css)"
setup; bar_up; bar_up timer
[[ $(last) =~ ^\{\"text\":\"(0[0-9]:[0-5][0-9][:\ ][0-5][0-9]\ \<span\ color=\'#[0-9a-f]{6}\'\>[AP]M\</span\>\"|1[0-2]:[0-5][0-9][:\ ][0-5][0-9]\ \<span\ color=\'#[0-9a-f]{6}\'\>[AP]M\</span\>\",\"class\":\"l1\")\}$ ]] && _ok || _no "the time (10–12 o'clock \"l1\": Sumi UI 14's 1 has a column of air the 0 has not): $(last)"
# (S73: the seconds' colon blinks: there on an even second, a space as wide on an odd one — each
# line the bar was sent, two seconds of them at least)
sleep 2.1; bad=""; n=0
while IFS= read -r l; do
  [[ $l =~ ^\{\"text\":\"[01][0-9]:[0-5][0-9](.)([0-5][0-9])\  ]] || continue
  n=$((n + 1)); c=${BASH_REMATCH[1]}; ((10#${BASH_REMATCH[2]} % 2)) && w=' ' || w=':'
  [[ $c == "$w" ]] || bad+=" ${l:9:8}"
done <"$TMP/bar.0"
((n >= 2)) && [[ -z $bad ]] && _ok || _no "the seconds' colon not blinking with the seconds ($n lines):$bad"
eq "$(last 1)" '{"text":""}' "no timer: an empty cell (waybar hides it)"
sw() { awk '/^voluntary_ctxt_switches/ { print $2 }' "/proc/$1/status"; }   # sw PID — how often it has slept and woken
a=$(sw "${BARS[1]}"); sleep 2.2; b=$(sw "${BARS[1]}")
((b - a <= 1)) && _ok || _no "no timer, yet the cell woke $((b - a)) times in 2.2 s (it waits for a wake, the clock alone ticks)"
kawa-timer start 10
within 300 "$TMP/bar.1" '"class":"timer"' && _ok || _no "no timer on the bar 0.3 s after it was set: $(last 1)"
# (8 px from the hourglass's ink to the figures': ICON_BAR_HOURGLASS, no space; 10:00, or 09:59
# should a second turn meanwhile)
[[ $(last 1) == '{"text":"'"${ICON_BAR_HOURGLASS}"@(10:00|09:59)'","class":"timer"}' ]] && _ok || _no "the hourglass and the time left: $(last 1)"
within 2500 "$TMP/bar.1" "${ICON_BAR_HOURGLASS}09:59" && _ok || _no "the second after: $(last 1)"
[[ $(last) =~ ^\{\"text\":\"(0[0-9]:[0-5][0-9][:\ ][0-5][0-9]\ \<span\ color=\'#[0-9a-f]{6}\'\>[AP]M\</span\>\"|1[0-2]:[0-5][0-9][:\ ][0-5][0-9]\ \<span\ color=\'#[0-9a-f]{6}\'\>[AP]M\</span\>\",\"class\":\"l1\")\}$ ]] && _ok || _no "the clock keeps to the time (its colon blinking, \"l1\" from 10 to 12): $(last)"
case_ "two monitors, two bars: both draw it, both at once"
bar_up timer; within 300 "$TMP/bar.2" "${ICON_BAR_HOURGLASS}09:5" && _ok || _no "the second bar: $(last 2)"
case_ "waybar restarted: the new bar reads the timer from the runtime folder"
bars_down; bar_up timer; has "$(last 3)" "\"class\":\"timer\"" ; has "$(last 3)" "${ICON_BAR_HOURGLASS}09:5"
eq "$(find "$XDG_RUNTIME_DIR" -name 'kawa-bar.wake.*' | wc -l)" 1 "the killed bars' fifos gone, the live one's there"
case_ "a stopwatch: from 0:00, counting up, the stopwatch's class (asagi); cancel says where it stood"
kawa-timer stopwatch; eq "$(rings)" 0 "the timer's waiter gone with it"
within 300 "$TMP/bar.3" "{\"text\":\"${ICON_BAR_HOURGLASS}00:00\",\"class\":\"stopwatch\"}" && _ok || _no "$(last 3)"
within 3000 "$TMP/bar.3" "${ICON_BAR_HOURGLASS}00:01" || within 1 "$TMP/bar.3" "${ICON_BAR_HOURGLASS}00:02" && _ok || _no "a second on: $(last 3)"
kawa-timer cancel
settles 300 "$TMP/bar.3" '^\{"text":""\}$' && _ok || _no "still on the bar: $(last 3)"
called "^notify-send -a desktop -- $ICON_HOURGLASS  stopwatch stopped at 00:0[1-9]$"
case_ "a stopwatch past an hour: H:MM:SS"
printf 'stopwatch %s\n' $((EPOCHSECONDS - 3723)) >"$XDG_RUNTIME_DIR/kawa-timer"
for w in "$XDG_RUNTIME_DIR"/kawa-bar.wake.*; do printf '\n' 1<>"$w"; done   # (as kawa-timer does after each change)
within 1500 "$TMP/bar.3" "${ICON_BAR_HOURGLASS}1:02:0" && _ok || _no "$(last 3)"
answer esc; kawa-timer
T=$'\t'; [[ $(fz_rows | sed -n 2p) =~ ^watch${T}[0-9]+$ ]] && _ok || _no "the stopwatch, ticking under the heading: $(fz_rows | sed -n 2p)"
has "$(fz_rows)" "row	@cross	cancel the stopwatch			c"
case_ "a state with a leading zero (\"stopwatch 0089\", a timer of \"08\" min): none runs, the bar and the menu live on (\$(( )) read it as octal)"
printf 'stopwatch 0089\n' >"$XDG_RUNTIME_DIR/kawa-timer"
for w in "$XDG_RUNTIME_DIR"/kawa-bar.wake.*; do printf '\n' 1<>"$w"; done
settles 1500 "$TMP/bar.3" '^\{"text":""\}$' && _ok || _no "$(last 3)"
printf 'timer %s 08 09:00 AM\n' $((EPOCHSECONDS + 600)) >"$XDG_RUNTIME_DIR/kawa-timer"
answer esc; kawa-timer; eq "$?" 0 "the menu"
has "$(fz_rows)" "row	@stopwatch	stopwatch			s"
kawa-timer stopwatch
settles 1500 "$TMP/bar.3" "^\\{\"text\":\"${ICON_BAR_HOURGLASS}00:0[0-2]\",\"class\":\"stopwatch\"\\}\$" && _ok || _no "the bar alive after: $(last 3)"
kawa-timer cancel
bars_down
rc 2 kawa-timer bar clock; rc 2 kawa-timer bar timer x

# ── the end ──────────────────────────────────────────────────────────────────────────
case_ "the end: one critical notice with the bell, a chime through pw-play, the state gone"
setup; e=$((EPOCHSECONDS + 1)); printf 'timer %s 25 02:05 PM\n' "$e" >"$XDG_RUNTIME_DIR/kawa-timer"
t0=${EPOCHREALTIME/./}; kawa-timer ring "$e"; sleep 0.1
(( (${EPOCHREALTIME/./} - t0) / 1000 <= 2100 )) && _ok || _no "it rang late"
called "^notify-send -a desktop -u critical -- $ICON_BELL  time is up the 25 min timer set at 02:05 PM has ended$"
eq "$(grep -c '^notify-send' "$CALLS")" 1 "exactly one notice"
called "^pw-play $XDG_RUNTIME_DIR/kawa-timer.wav$"
eq "$(st)" ""
python3 -I -c 'import wave, sys; w = wave.open(sys.argv[1]); p = w.getparams()
sys.exit(0 if (p.nchannels, p.sampwidth, p.framerate) == (1, 1, 8000) and 0.4 < p.nframes / 8000 < 0.5 else 1)' \
  "$XDG_RUNTIME_DIR/kawa-timer.wav" && _ok || _no "the chime is not a 0.46 s 8-bit WAV"
case_ "cancelled, or replaced, before the end: the waiter says nothing"
setup; e=$((EPOCHSECONDS + 1)); printf 'timer %s 5 02:05 PM\n' $((e + 600)) >"$XDG_RUNTIME_DIR/kawa-timer"
kawa-timer ring "$e"; not_called '^notify-send'; not_called '^pw-play'
rm -f "$XDG_RUNTIME_DIR/kawa-timer"; kawa-timer ring "$e"; not_called '^notify-send'

# ── the bar's wiring ─────────────────────────────────────────────────────────────────
case_ "waybar: the time's click is the timer, the date's and the day's the calendar; the timer a cell of its own, first after the music, its click the timer's menu"
wb() { python3 -B -c 'import json,sys; sys.path.insert(0,sys.argv[1]); import parsecheck as p
c=json.loads(p.strip_jsonc(open(sys.argv[2]).read())); print(eval(sys.argv[3]))' "$REPO/tests/static" "$REPO/configs/home/.config/waybar/config.jsonc" "$1"; }
eq "$(wb 'c["custom/time"]["on-click"]')" "setsid -f kawa-timer"
eq "$(wb 'c["custom/date"]["on-click"]')" "setsid -f kawa-calendar"; eq "$(wb 'c["custom/day"]["on-click"]')" "setsid -f kawa-calendar"
eq "$(wb '" ".join(c["group/when"]["modules"])')" "custom/wing-left custom/date custom/day custom/time custom/wing-right" "the clock and the music's wings, one scroll"
eq "$(wb 'c["custom/time"]["exec"]')" "kawa-timer bar"; eq "$(wb 'c["custom/timer"]["exec"]')" "kawa-timer bar timer"
eq "$(wb 'c["custom/timer"]["on-click"]')" "setsid -f kawa-timer"; eq "$(wb 'c["custom/timer"]["exec-on-event"]')" False
eq "$(wb '" ".join(c["group/status"]["modules"][:2])')" "custom/nowplaying custom/timer"
eq "$(wb 'c["custom/time"].get("interval", "")')" "" "one long-running script, no interval"

case_ "the bar's loop starts no process: each second is bash alone (no \$( ), no sleep)"
body=$(sed -n '/^bar() {/,/^}/p' "$REPO/bin/kawa-timer" | sed -n '/while :; do/,/^  done/p')
[[ -n $body ]] && _ok || _no "the loop was not found"
grep -qE '\$\([^(]' <<<"$body" && _no "a command substitution in the loop" || _ok   # (\$(( )) is arithmetic)
lacks "$body" 'sleep'; lacks "$body" '`'

case_ "misuse"
rc 2 kawa-timer start; rc 2 kawa-timer start 0; rc 2 kawa-timer start 1441; rc 2 kawa-timer start ten
rc 2 kawa-timer frobnicate; rc 0 kawa-timer --help
has "$(kawa-timer --help)" "kawa-timer start MINUTES"
rc 1 env -u XDG_RUNTIME_DIR kawa-timer bar
done_

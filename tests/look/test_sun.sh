#!/usr/bin/env bash
# tests/look/test_sun.sh — kawa-sun: light from sunrise to sunset where the PC is (/etc/fedokawaii/place:
# here Sharjah, 25.35 N 55.39 E, in Asia/Dubai; and Tokyo), dark otherwise, worked out offline (NOAA). The
# edges, in both solstices and a day between; the times against the known ones (timeanddate/NOAA, to the
# minute or two); no place: dark, and said.
. "$(dirname "$0")/../lib/harness.sh"
. "$(dirname "$0")/lib.sh"
need python3
sandbox
printf '# a comment first, as theme.sh writes it\n25.35:55.39\n' >"$TMP/place"
export KAWA_SUN_PLACE=$TMP/place TZ=Asia/Dubai
SUN="python3 -B $REPO/bin/kawa-sun"
at() { date -d "$1 +04" +%s; }
mood() { $SUN --at "$(at "$1")"; }

case_ "the edges of the day: just before sunrise dark, just after light; just before sunset light, just after dark"
for day in 2026-06-21 2026-11-11 2026-12-21; do
  set -- $(python3 -B - "$REPO/bin/kawa-sun" "$(at "$day 12:00")" <<'PY'
import importlib.machinery, importlib.util, sys
l = importlib.machinery.SourceFileLoader("ks", sys.argv[1]); s = importlib.util.spec_from_loader("ks", l)
m = importlib.util.module_from_spec(s); l.exec_module(m)
r, t = m.day_times(float(sys.argv[2]), *m.place()); print(int(r), int(t))
PY
  )
  eq "$($SUN --at $(($1 - 60)))" dark "$day: a minute before sunrise"
  eq "$($SUN --at $(($1 + 60)))" light "$day: a minute after sunrise"
  eq "$($SUN --at $(($2 - 60)))" light "$day: a minute before sunset"
  eq "$($SUN --at $(($2 + 60)))" dark "$day: a minute after sunset"
done

case_ "midnight and noon, and the day of the place (not of UTC): 23:59 and 00:01 Sharjah are dark, 12:00 light"
for day in 2026-03-20 2026-09-23 2026-11-11; do
  eq "$(mood "$day 00:01")" dark; eq "$(mood "$day 23:59")" dark; eq "$(mood "$day 12:00")" light
done

case_ "the times: 11 Nov in Sharjah, sunrise 06:20-06:39 and sunset 17:20-17:39"
t=$($SUN --at "$(at '2026-11-11 12:00')" --times)
[[ $t =~ ^06:[23][0-9]\ 17:[23][0-9]$ ]] && _ok || _no "11 Nov: $t"

case_ "another place, another zone: Tokyo (35.68 N, 139.69 E, Asia/Tokyo) on 11 Nov, sunrise 06:0x-06:2x, sunset 16:3x-16:4x"
printf '35.68:139.69\n' >"$TMP/tokyo"
t=$(KAWA_SUN_PLACE=$TMP/tokyo TZ=Asia/Tokyo $SUN --at "$(date -d '2026-11-11 12:00 +09' +%s)" --times)
[[ $t =~ ^06:[0-2][0-9]\ 16:[34][0-9]$ ]] && _ok || _no "Tokyo, 11 Nov: $t"
eq "$(KAWA_SUN_PLACE=$TMP/tokyo TZ=Asia/Tokyo $SUN --at "$(date -d '2026-11-11 23:00 +09' +%s)")" dark "Tokyo at 23:00"

case_ "no place (a PC theme.sh has not seen yet): dark, the reason on stderr, status 1"
out=$(KAWA_SUN_PLACE=$TMP/none $SUN 2>"$TMP/err"); rc=$?
eq "$out" dark; eq "$rc" 1; has "$(cat "$TMP/err")" "no place"
printf 'here\n' >"$TMP/bad"; eq "$(KAWA_SUN_PLACE=$TMP/bad $SUN 2>/dev/null)" dark "a place that is not one: dark"

case_ "a stray argument: the usage, status 2"
rc 2 $SUN --nope 2>/dev/null

done_

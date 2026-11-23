#!/usr/bin/env bash
# tests/status/test_mem.sh — kawa-mem, the bar's memory figure (a long-running script feeding
# waybar JSON). /proc/meminfo is a file the test rewrites (KAWA_PROC_MEMINFO); the wait between
# looks is cut short (KAWA_MEM_EVERY), and a line comes only when what the bar shows changes (S172: nothing while memory is calm).
. "$(dirname "$0")/lib.sh"
setup() { box; . "$HOME/.config/fedokawaii/icons.sh"; : >"$TMP/out"; }
info() { printf 'MemTotal:       %s kB\nMemFree:        1000 kB\nMemAvailable:   %s kB\n' "$1" "$2" >"$TMP/mi.tmp"; mv -f "$TMP/mi.tmp" "$TMP/mi"; }
start() { KAWA_PROC_MEMINFO=$TMP/mi KAWA_MEM_EVERY=0.05 kawa-mem >"$TMP/out" 2>"$TMP/err" & MEM=$!; }
stop() { kill "$MEM" 2>/dev/null; wait "$MEM" 2>/dev/null; }
lines() { wc -l <"$TMP/out"; }
last() { tail -n 1 "$TMP/out"; }
field() { python3 -I -c 'import json,sys; print(json.loads(sys.argv[1])[sys.argv[2]])' "$(last)" "$1"; }

case_ "calm (under 85 %): nothing on the bar — memory lives in quick settings (S172); one empty line, no more while it stays calm"
setup; info 33554432 27262976; start      # 32 GiB, 26 GiB available → 6.0G, 18 %
waitfor 5 eval '(( $(lines) >= 1 ))' || _no "no first line"
eq "$(last)" '{"text":""}'
sleep 0.3; eq "$(lines)" 1
info 33554432 19818086; sleep 0.3; eq "$(lines)" 1 "13 G of 32 (40 %): still nothing"
case_ "past 85 %: it shows — the chip, 6 px, what programs hold (MemTotal − MemAvailable) in GiB, whole from 10 G up; class high; its tooltip"
info 33554432 4194304; waitfor 5 eval '(( $(lines) >= 2 ))' || _no "no line as it went high"
eq "$(field text)" "${ICON_BAR_MEMORY} 28G"; eq "$(field class)" high; eq "$(field tooltip)" "RAM 87% of 32 GB"
eq "${ICON_BAR_MEMORY}" "${ICON_MEMORY_BAR}$ICON_GAP$ICON_GAP$ICON_GAP" "(the sign, then 6 px)"
info 16777216 1048576; waitfor 5 eval '(( $(lines) >= 3 ))' || _no "no third line"
eq "$(field text)" "${ICON_BAR_MEMORY} 15G" "(a smaller machine, 93 %; its slot four letters wide, S206.3e)"
info 8388608 838861; waitfor 5 eval '(( $(lines) >= 4 ))' || _no "no fourth line"
eq "$(field text)" "${ICON_BAR_MEMORY}7.2G" "(a tenth under 10 G)"
case_ "calm again: gone"
info 33554432 27262976; waitfor 5 eval '(( $(lines) >= 5 ))' || _no "no line as it went calm"
eq "$(last)" '{"text":""}'
case_ "every line is JSON"
json_lines "$(cat "$TMP/out")"
stop
case_ "misuse: exit 2"
rc 2 kawa-mem x

done_

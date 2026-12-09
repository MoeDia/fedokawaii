#!/usr/bin/env bash
# tests/static/test_stress.sh — tools/stress.sh's play scripts must not hang the kit: a bare `wait` there waits for
# the kit's own panel and bar too (S115.6, st01: 500 theme switches ran out of the 1800 s limit on that).
. "$(dirname "$0")/../lib/harness.sh"

case_ "stress.sh: no bare wait in the play scripts (wait on the switch's own pid)"
bare=$(grep -nE '(^|[;&|(]|do|then)[[:space:]]*wait[[:space:]]*($|[;&|)])' "$REPO/tools/stress.sh" || true)
[[ -z $bare ]] && _ok || _no "bare wait: $bare"

case_ "stress.sh: usage on a wrong case"
bash "$REPO/tools/stress.sh" nosuch >/dev/null 2>&1; [[ $? == 2 ]] && _ok || _no "exit not 2"

case_ "stress.sh: the fonts case is listed and heavy runs say how to be niced"
grep -q '^#     fonts N' "$REPO/tools/stress.sh" && grep -q 'systemd-run' "$REPO/tools/stress.sh" && _ok || _no "missing"

case_ "stress-lock.sh: parses, says how heavy runs start, names its summary"
bash -n "$REPO/tools/stress-lock.sh" && grep -q 'systemd-run' "$REPO/tools/stress-lock.sh" && grep -q 'summary.txt' "$REPO/tools/stress-lock.sh" && _ok || _no "missing"

done_

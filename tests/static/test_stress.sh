#!/usr/bin/env bash
# tests/static/test_stress.sh — tools/stress.sh's play scripts must not hang the kit: a bare `wait` there waits for
# the kit's own panel and bar too (S115.6, st01: 500 theme switches ran out of the 1800 s limit on that).
. "$(dirname "$0")/../lib/harness.sh"

case_ "stress.sh: no bare wait in the play scripts (wait on the switch's own pid)"
bare=$(grep -nE '(^|[;&|(]|do|then)[[:space:]]*wait[[:space:]]*($|[;&|)])' "$REPO/tools/stress.sh" || true)
[[ -z $bare ]] && _ok || _no "bare wait: $bare"

case_ "stress.sh: usage on a wrong case"
bash "$REPO/tools/stress.sh" nosuch >/dev/null 2>&1; [[ $? == 2 ]] && _ok || _no "exit not 2"

done_

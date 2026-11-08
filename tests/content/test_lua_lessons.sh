#!/usr/bin/env bash
# tests/content/test_lua_lessons.sh — the Lua track's lessons (docs/lessons/lua, S38.A; lu05 gives them days): each reads to
# standard 2, needs only what is taught before it, no term means two things, its example prints its output on Lua 5.4,
# its check fails before and passes after. Skipped where no Lua 5.4 is installed (the dojo's image has it).
. "$(dirname "$0")/lib.sh"
REAL_LUA=$(command -v lua 2>/dev/null)   # (found before the sandbox narrows PATH)
sandbox
[[ -n $REAL_LUA ]] || { skip "no lua here"; done_; exit 0; }
PATH=$(dirname "$REAL_LUA"):$PATH
case_ "every Lua lesson: reads, needs, terms, example, check"
out=$(python3 -B -I "$C/lua_lessons.py" "$REPO" 2>&1)
eq "$(grep -c '^FAIL' <<<"$out")" 0 "$(grep '^FAIL' <<<"$out" | head -n 5)"
[[ $(grep -c '^ok' <<<"$out") -ge 10 ]] && _ok || _no "too few checks ran: $out"
done_

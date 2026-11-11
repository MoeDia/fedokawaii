#!/usr/bin/env bash
# tests/static/test_lua55.sh — never again (S60.2, docs/research/ai-failure-modes.md F7/F8): Lua 5.5
# breaks code no linter of ours sees (luacheck stops at 5.4). tests/static/lua55.py is the gate for
# the two breaks a grep can see: `global` as a name and an assignment to a `for` control variable.
# It is first shown to catch both planted, and to pass their look-alikes.
. "$(dirname "$0")/../lib/harness.sh"
gate="$REPO/tests/static/lua55.py"
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT

case_ "the gate catches each planted break"
printf 'local global = 1\n' >"$t/g1.lua"
printf 'local t = {}\nt.global = 2\n' >"$t/g2.lua"
printf 'local function f(global) return global end\n' >"$t/g3.lua"
printf 'for i = 1, 3 do\n  i = i + 1\nend\n' >"$t/f1.lua"
printf 'for k, v in pairs({}) do\n  if v then\n    v = nil\n  end\nend\n' >"$t/f2.lua"
printf 'for i = 1, 2 do\n  local a\n  a, i = 1, 2\nend\n' >"$t/f3.lua"
printf 'for i = 1, 2 do\n  local f = function() local i = 5; i = 6 end\n  i = 3\nend\n' >"$t/f4.lua"
for f in g1 g2 g3 f1 f2 f3 f4; do
  out=$(python3 -B "$gate" "$t/$f.lua") && _no "$f.lua passed: $(cat "$t/$f.lua")" || {
    [[ -n $out ]] && _ok || _no "$f.lua failed with no finding"; }
done

case_ "the gate passes the look-alikes (comments, strings, fields, shadowing, after the loop)"
cat >"$t/ok.lua" <<'LUAEOF'
-- global is fine in a comment
--[[ global, and for i = 1 do i = 2 end, in a long comment ]]
local s = "global" .. 'for i = 1 do i = 2 end' .. [==[global]==]
for i = 1, 3 do
  local t = { i = i, x = 1 }
  local f = function() local i = 5; i = 6; return i end
  print(t, f, i == 2)
end
local i = 0
i = i + 1
for k in pairs({}) do
  local k = k .. "x"
  k = k .. "y"
end
LUAEOF
out=$(python3 -B "$gate" "$t/ok.lua") && _ok || _no "$out"

case_ "no Lua file of ours breaks under 5.5"
mapfile -t files < <(cd "$REPO" && find . -name '*.lua' -not -path './.claude/*' -not -path './.git/*' | sort)   # (run.sh: a copy, no .git)
(( ${#files[@]} > 20 )) && _ok || _no "only ${#files[@]} Lua files found"
out=$(cd "$REPO" && python3 -B "$gate" "${files[@]}") && _ok || _no "$out"

done_

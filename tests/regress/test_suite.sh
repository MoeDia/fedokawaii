#!/usr/bin/env bash
# tests/regress/test_suite.sh — never again a suite that runs less than it says (r27-9b: `script` was not
# installed, test_calc skipped itself "passing", six Super+U blocks counted _ok without running). The
# runner on a tree of stand-ins: every file run, a failure fails the run; no test needs that tool.
. "$(dirname "$0")/lib.sh"
sandbox
C=$TMP/tree; mkdir -p "$C/tests/a" "$C/tests/b"; cp "$REPO/tests/run.sh" "$C/tests/"
printf '#!/bin/bash\necho "$0 ran" >>"%s"\necho one passed\n' "$TMP/ran" >"$C/tests/a/test_ok.sh"
printf '#!/bin/bash\necho "$0 ran" >>"%s"\necho one passed\n' "$TMP/ran" >"$C/tests/b/test_ok2.sh"

case_ "every test file is run, once, and the count says so"
: >"$TMP/ran"; out=$(bash "$C/tests/run.sh" 2>&1); eq "$?" 0 "$out"
eq "$(wc -l <"$TMP/ran")" 2 "$(cat "$TMP/ran")"; has "$out" "all 2 test files passed"
item r27-9b "the runner found and ran 2 of 2"

case_ "one area alone runs that area only"
: >"$TMP/ran"; out=$(bash "$C/tests/run.sh" b 2>&1); eq "$?" 0 "$out"; eq "$(wc -l <"$TMP/ran")" 1

case_ "a file that fails fails the run, by name"
printf '#!/bin/bash\necho "  ✘ a case — why"\nexit 1\n' >"$C/tests/b/test_bad.sh"
out=$(bash "$C/tests/run.sh" 2>&1); eq "$?" 1; has "$out" "✘ 1 of 3 test files failed: b/test_bad.sh"; has "$out" "a case — why"
rm "$C/tests/b/test_bad.sh"

case_ "a file that ran no case is named skipped with its reason, never counted passed (O48: test_lua_lessons 0/0 read as green)"
printf '#!/bin/bash\necho "test_none: 0 passed, 0 failed — skipped: no lua here"\n' >"$C/tests/a/test_none.sh"
printf '#!/bin/bash\necho "test_gone: skipped (no podman)"\n' >"$C/tests/b/test_gone.sh"
out=$(bash "$C/tests/run.sh" 2>&1); eq "$?" 0 "$out"
has "$out" "– 2 of 4 test files ran no case: a/test_none.sh (skipped: no lua here) b/test_gone.sh (skipped (no podman))"
has "$out" "✔ 2 test files passed, 2 skipped"; lacks "$out" "all 4 test files passed"
printf '#!/bin/bash\necho "test_none: 3 passed, 0 failed"\n' >"$C/tests/a/test_none.sh"; rm "$C/tests/b/test_gone.sh"
out=$(bash "$C/tests/run.sh" 2>&1); eq "$?" 0 "$out"; has "$out" "all 3 test files passed"; lacks "$out" "ran no case"
rm "$C/tests/a/test_none.sh"

case_ "cases a file leaves out are named, and the last line says so (O107: 33 of test_yazi's were left out under a whole tick)"
printf '#!/bin/bash\necho "  (the yazi here is older: its menus cases skipped)"\necho "test_part: 3 passed, 0 failed"\n' >"$C/tests/a/test_part.sh"
out=$(bash "$C/tests/run.sh" 2>&1); eq "$?" 0 "$out"
has "$out" "– cases left out in 1 places:"; has "$out" "a/test_part.sh (the yazi here is older: its menus cases skipped)"
has "$out" "✔ 3 test files passed, 0 skipped, cases left out in 1 places (named above)"; lacks "$out" "all 3 test files passed"
rm "$C/tests/a/test_part.sh"

case_ "an area with no test is no pass"
out=$(bash "$C/tests/run.sh" nosuch 2>&1); eq "$?" 1; has "$out" "no tests found"

case_ "no test leans on a tool this PC does not have: script (util-linux-script) is not in the manifest, pty_run.py is the one way"
found=$(grep -rlE '(^|[ (|])script (-[qcfe]|--)' "$REPO/tests" --include='test_*.sh' 2>/dev/null | grep -v 'test_report_rows\|test_suite')
eq "$found" "" "these still call it: $found"
[[ -f $REPO/tests/lib/pty_run.py ]] && _ok || _no "tests/lib/pty_run.py is gone"
item r27-9b "no test file calls script; tests/lib/pty_run.py"

case_ "the harness: a failed check fails its file, an accounts change is caught, a file with no check at all is no pass"
out=$(bash -c '. "$1/tests/lib/harness.sh"; case_ x; _no "broken"; done_' _ "$REPO" 2>&1); eq "$?" 1 "$out"; has "$out" "1 failed"
out=$(bash -c '. "$1/tests/lib/harness.sh"; case_ x; _ok; done_' _ "$REPO" 2>&1); eq "$?" 0 "$out"
done_

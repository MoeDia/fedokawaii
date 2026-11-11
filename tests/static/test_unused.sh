#!/usr/bin/env bash
# tests/static/test_unused.sh — S59.1 (r28-s59b): no file nothing uses. tests/static/unused.py fails on a file no
# build, test, doc or lesson names (folder-read files waived in tests/static/unused.waive, with their reader). First
# shown catching planted cases in a small tree of its own, then run on the repository.
. "$(dirname "$0")/../lib/harness.sh"
gate="$REPO/tests/static/unused.py"
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
mkdir -p "$t/tools" "$t/tests/static" "$t/tests/area" "$t/configs/home" "$t/docs/lessons" "$t/.claude/notes" "$t/art/sets"
printf 'bash tools/used-tool.sh\n' >"$t/README.md"
printf '# used-tool\n' >"$t/tools/used-tool.sh"
printf 'import helpers\n' >"$t/tools/main-thing.py"
printf 'x = 1\n' >"$t/tools/helpers.py"
printf 'a\n' >"$t/configs/home/whole"; printf 'a\n' >"$t/docs/lessons/one.md"; printf 'a\n' >"$t/tests/area/test_x.sh"
printf 'tools/lonely.sh is named only in a round note\n' >"$t/.claude/notes/r28-x.md"
printf 'p\n' >"$t/art/sets/a.png"
printf 'art/sets/*.png\tREADME.md\tread by its folder\n' >"$t/tests/static/unused.waive"
printf 'named: unused.py unused.waive main-thing README.md\n' >"$t/tests/static/list.txt"; printf 'list.txt\n' >>"$t/README.md"

case_ "a tree where each file is used passes"
rc 0 python3 -B -I "$gate" "$t"

case_ "a planted file nothing names fails, by name; a round note's mention does not count"
printf 'echo\n' >"$t/tools/lonely.sh"
out=$(python3 -B -I "$gate" "$t"); r=$?
eq "$r" 1; has "$out" "unused: tools/lonely.sh"
lacks "$out" "used-tool"; lacks "$out" "helpers.py"; lacks "$out" "a.png"
rm "$t/tools/lonely.sh"

case_ "a file that names only itself fails"
printf '# tools/self-named.sh — self-named.sh\n' >"$t/tools/self-named.sh"
out=$(python3 -B -I "$gate" "$t"); has "$out" "unused: tools/self-named.sh"
rm "$t/tools/self-named.sh"

case_ "a waiver matching no file, or whose reader is gone, fails"
printf 'art/gone/*.png\tREADME.md\tx\nart/sets/*.png\tgone.sh\tx\n' >>"$t/tests/static/unused.waive"
out=$(python3 -B -I "$gate" "$t"); r=$?
eq "$r" 1; has "$out" "art/gone/*.png matches no file"; has "$out" "its reader gone.sh is gone"

case_ "a copy without .git leaves out what a .gitignore leaves out (a build's output), as git does"
mkdir -p "$t/docs/proj/target/debug"; printf 'target/\n' >"$t/docs/proj/.gitignore"; printf 'x\n' >"$t/docs/proj/target/debug/a.o"
printf '.gitignore\n' >>"$t/README.md"; sed -i '$d' "$t/tests/static/unused.waive"; sed -i '$d' "$t/tests/static/unused.waive"
rc 0 python3 -B -I "$gate" "$t"

case_ "misuse: exit 2"
rc 2 python3 -B -I "$gate" "$t/nope"

case_ "the repository: every file used (or waived with its reader)"
out=$(python3 -B -I "$gate" "$REPO"); r=$?
eq "$r" 0 "$out"
done_

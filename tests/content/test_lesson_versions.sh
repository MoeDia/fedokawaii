#!/usr/bin/env bash
# tests/content/test_lesson_versions.sh — every lesson names its software and version (r28-lv02):
# tools/lesson-versions.py fails on a lesson with no "software:" line, a name not in
# docs/lessons/software.tsv, or a version older than the one installed; the parser refuses a bad line.
. "$(dirname "$0")/lib.sh"
sandbox
check() { python3 -B -I "$REPO/tools/lesson-versions.py" "$@" 2>&1; }
D=$TMP/vl; mkdir -p "$D"
lesson() {   # lesson [SOFTWARE-LINE]
  printf -- '---\nid: a\ntitle: a\npart: 1\nminutes: 10\n%s---\n' "${1:+$1
}" >"$D/a.md"
}

case_ "every lesson in the tree has a version line: the shipped ones, and those not in days yet (a folder of their own)"
out=$(check) && eq "$out" "" || _no "the tree fails: $out"
lesson; W=$TMP/w; mkdir -p "$W/wip"; cp "$D/a.md" "$W/wip/b.md"; out=$(check "$W" "$W/wip") && _no "passed: $out" || has "$out" "b.md: no version line"

case_ "the update's step and the monthly look read the shipped lessons (docs/lessons), not the folder of those not in days"
for f in setup.sh configs/home/.config/systemd/user/kawa-lessons-upkeep.service; do
  eq "$(grep -oE 'lesson-versions\.py.*' "$REPO/$f" | grep -c 'docs/lessons"\{0,1\}$')" 1 "$f: $(grep 'lesson-versions.py' "$REPO/$f" | tail -1)"
done

case_ "a round, or \"current\", is no version: not in the software line, not in checked"
lesson "software: fedokawaii r28"; out=$(python3 -B -I "$REPO/lib/lessons.py" "$D" 2>&1) && _no "parsed: $out" || has "$out" "a round is no version"
for v in r28 current latest main; do
  sed "s/^\(- .*\), [^ ]*: http/\1, $v: http/" "$REPO/docs/lessons/git-remote.md" >"$D/git-remote.md"
  out=$(python3 -B -I -c 'import sys; sys.path.insert(0, sys.argv[1] + "/lib"); import lessons; lessons.parse(open(sys.argv[2]).read(), "git-remote")' "$REPO" "$D/git-remote.md" 2>&1) && _no "$v passed" || has "$out" "no version: " "$v: $out"
done
rm -f "$D/git-remote.md"

case_ "no version line fails, with the lesson's name"
lesson; out=$(check "$D") && _no "passed: $out" || has "$out" "a.md: no version line"

case_ "a name not in the table fails"
lesson "software: nosuch 1.0"; out=$(check "$D") && _no "passed: $out" || has "$out" "nosuch is not in"

case_ "a version older than the installed one fails"
lesson "software: python 2.7"; out=$(check "$D") && _no "passed: $out" || has "$out" "teaches python 2.7"

case_ "a version newer than the installed one passes"
lesson "software: python 99.1"; out=$(check "$D") && eq "$out" "" || _no "refused: $out"

case_ "--bump writes the installed version into a stale lesson, and the check then passes"
lesson "software: python 2.7"; out=$(check --bump "$D")
has "$out" "a.md: python 2.7 -> " && has "$(cat "$D/a.md")" "software: python 3." && check "$D" >/dev/null || _no "bump: $out"

case_ "--bump leaves a current lesson as it is"
lesson "software: python 99.1"; out=$(check --bump "$D"); eq "$out" "" && has "$(cat "$D/a.md")" "python 99.1"

case_ "the parser refuses a software line that is not NAME VERSION"
lesson "software: Bash"; out=$(python3 -B -I "$REPO/lib/lessons.py" "$D" 2>&1) && _no "parsed: $out" || has "$out" "software is"

done_

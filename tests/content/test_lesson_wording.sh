#!/usr/bin/env bash
# tests/content/test_lesson_wording.sh — the lessons' wording rules (S62, r28-s61c,
# docs/research/learning-wording.md): tools/lesson-wording.py passes the tree and refuses each rule's break.
. "$(dirname "$0")/lib.sh"
sandbox
check() { python3 -B -I "$REPO/tools/lesson-wording.py" "$@" 2>&1; }
D=$TMP/wl; mkdir -p "$D"
lesson() {   # lesson IDEA-PARAGRAPH: a day of two lessons; the first one's idea is that paragraph
  local f
  printf -- '---\nid: a\ntitle: a\npart: 1\nminutes: 10\n---\n## idea\n%s\n\n## exercise\nOpen it.\n\n' "$1" >"$D/a.md"
  printf -- '---\nid: b\ntitle: b\npart: 2\nminutes: 15\n---\n## idea\nA file.\n\n## exercise\nOpen it.\n\n' >"$D/b.md"
  for f in a b; do printf -- '## check\n```check\nask: Which key?\nanswer: U\nproof: true\n```\n' >>"$D/$f.md"; done
  printf '1\ta\tb\n' >"$D/days.tsv"
}

case_ "every lesson in the tree keeps the rules"
out=$(check) && eq "$out" "" || _no "the tree fails: $out"

case_ "a title or a next line never counts the desks but as they are (TAGCOUNT, src/dwl/config.h)"
n=$(sed -n 's/^#define TAGCOUNT (\([0-9]*\)).*/\1/p' "$REPO/src/dwl/config.h"); eq "$n" 3 "the desks of config.h"
bad=$(grep -nHiE '^(title: |Next: ).*\b(one|two|four|five|six|seven|eight|nine|ten|[0-9]+) (desks|workspaces)' "$REPO"/docs/lessons/*.md "$REPO"/docs/lessons/wip/*.md 2>/dev/null | sed "s|$REPO/||")
eq "$bad" "" "a wrong count of the desks"

case_ "plain words pass"
lesson "A file holds text. Open it with nvim."; out=$(check "$D") && eq "$out" "" || _no "refused: $out"

case_ "an undefined abbreviation fails, a known one passes"
lesson "The tool speaks JSON to the API."; out=$(check "$D") && _no "passed: $out" || has "$out" "W1: ## idea: JSON is not defined"
lesson "Plug the USB drive into the PC."; out=$(check "$D") && eq "$out" "" || _no "refused: $out"

case_ "a language's own words pass in a lesson of that software, and nowhere else"
lesson "Type DROP TABLE and press Enter."; out=$(check "$D") && _no "passed: $out" || has "$out" "DROP is not defined"
sed -i 's/^minutes: 10$/minutes: 10\nsoftware: postgresql 18/' "$D/a.md"; out=$(check "$D") && eq "$out" "" || _no "refused: $out"

case_ "e.g., in order to and a double negative fail"
for bad in "Files, e.g. notes." "Type ls in order to see." "That is not unusual."; do
  lesson "$bad"; out=$(check "$D") && _no "passed: $bad" || has "$out" "## idea:"
done

case_ "a paragraph over 150 words fails"
lesson "$(printf 'One two three four five. %.0s' {1..31})"; out=$(check "$D") && _no "passed" || has "$out" "W4: ## idea: a paragraph of 155 words"

done_

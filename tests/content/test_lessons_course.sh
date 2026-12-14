#!/usr/bin/env bash
# tests/content/test_lessons_course.sh — the whole course, not a lesson at a time (sa12): every written lesson
# sits in its syllabus day and part, needs only what is taught before it, a day is 25 to 30 minutes, Part 2's
# runs replayed in day order from an empty dojo each fail before their steps and pass after, every ask's proof
# passes against the repo. The folder is docs/lessons once days.tsv is there, else its wip (lessons not yet in days).
. "$(dirname "$0")/lib.sh"
LESSONS_LUA_BIN=$(for b in lua nvim herdr; do c=$(PATH=$PATH:$HOME/.local/bin command -v $b 2>/dev/null) && dirname "$c"; done | sort -u | paste -sd:)   # (before the sandbox narrows PATH; herdr is setup's, in ~/.local/bin, which a unit's PATH lacks)
export LESSONS_LUA_BIN
LESSONS_TEXTUAL_PATH=$(python3 -c 'import os, textual; print(os.path.dirname(os.path.dirname(textual.__file__)))' 2>/dev/null || true)
export LESSONS_TEXTUAL_PATH   # (the same: python3 -I in the course run would not find it)
sandbox
# the course so far (docs/lessons) and the lessons still waiting (wip/), checked together
F=$TMP/all; mkdir -p "$F"; cp "$REPO"/docs/lessons/*.md "$F/"; [[ ! -d $REPO/docs/lessons/wip ]] || cp "$REPO"/docs/lessons/wip/*.md "$F/"
case_ "every lesson's check, in the syllabus order"
out=$(python3 -B -I "$C/lessons_course.py" "$F" "$REPO/docs/lessons/syllabus.tsv" "$REPO" 2>&1)
eq "$(grep -c '^FAIL' <<<"$out")" 0 "$(grep '^FAIL' <<<"$out" | head -n 5)"
[[ $(grep -c '^ok day [0-9]* [a-z0-9-]*: ' <<<"$out") -gt 40 ]] && _ok || _no "too few checks ran: $out"

case_ "Super+U is taught as it is (bin/kawa-system: five rows, each its letter): no upkeep menu, no tab or arrow in it, no row it does not have"
was() { grep -nHoE 'upkeep menu|\[\[Super\+U\]\][^.]{0,40}(tab|settings|repair|snapshots|inventory|verify|\[\[Down\]\] (to|until|twice|five)|\[\[Tab\]\])|^Super\+U +upkeep|^Super\+U .* tab$' "$@" | sed 's,.*/,,'; }
eq "$(was "$F"/*.md)" "" "a lesson teaches the old menu"
printf 'Press [[Super+U]], move with [[Down]] to snapshots.\nSuper+U          the upkeep menu opens on its system tab\nThe answer: [[Super+U]], repair.\n' >"$TMP/old.md"
eq "$(was "$TMP/old.md" | wc -l)" 3 "the old words pass"
for l in "undo last update:n" update:u learn:l typing:t chess:c; do has "$(<"$REPO/bin/kawa-system")" "\"\" \"\" ${l#*:}" "the letter of ${l%:*} is not ${l#*:}"; done

case_ "a broken lesson is caught: a check that already passes, a need not taught yet, a day too long, an example that prints otherwise"
W=$TMP/course; mkdir -p "$W"; cp "$F"/*.md "$W/"
sed -i 's/^needs: .*/needs: [nothing-here]/' "$W/variables.md"
sed -i 's/^minutes: .*/minutes: 25/' "$W/numbers.md"
sed -i 's/^I am learning Python$/I am learning C/' "$W/first-print.md"
out=$(python3 -B -I "$C/lessons_course.py" "$W" "$REPO/docs/lessons/syllabus.tsv" "$REPO" 2>&1)
has "$out" "variables needs nothing-here" "no complaint about the need"
has "$out" "minutes, a day is" "no complaint about the day"
has "$out" "FAIL day 1 first-print: example prints its output: printed" "no complaint about the example"
done_

#!/usr/bin/env bash
# tests/content/test_learn.sh — the lessons (Super+U → learn, S234.4): the old Guide PDF gone; kawa-learn in a
# terminal of its own (learn_pty.py reads back what it draws), on three days of fixtures/lessons: the Start screen
# (`day N of T` and its key, nothing else), the lesson it begins, its checks, the quiet line at the end, every key and
# window size, the record kept across a kill and a bad file, the reader never falling over. (S234.4 removed the
# room, the day's list, the handbook and its tour, the progress, badges, week and map pages: their cases went with them.)
. "$(dirname "$0")/lib.sh"
sandbox
export KAWA_LEARN=$REPO/docs/lessons PATH=$REPO/bin:$PATH
FIX=$C/fixtures/lessons
ST=$XDG_STATE_HOME/fedokawaii
stub bat 'cat'
pty() { python3 -B -I "$C/learn_pty.py" "$@"; }
screens() { sed -n '/^--- screen/,$p'; }

# ── the old Guide ─────────────────────────────────────────────────────────────────────────
case_ "the Guide PDF and every reference to it are gone (the handbook's source stays, the technical reference)"
[[ ! -e "$REPO/docs/Fedokawaii-Guide"".pdf" ]] && _ok || _no "the PDF is there"
[[ -s $REPO/docs/fedokawaii-guide.md ]] && _ok || _no "its source went too"
out=$(grep -rIl --exclude-dir=.git --exclude-dir=.claude --exclude=CLAUDE.md 'Guide\.pdf' "$REPO" 2>/dev/null); eq "$out" "" "still named in: $out"
out=$(grep -rIlE --exclude=test_learn.sh --exclude=test_menu.sh --exclude-dir=.git --exclude-dir=.claude 'fedokawaii guide\b' "$REPO/bin" "$REPO/system" "$REPO/configs" "$REPO/tests" "$REPO/README.md" 2>/dev/null); eq "$out" "" "the command still named in: $out"

# ── the daily lessons, in their window ────────────────────────────────────────────────────
export KAWA_TOOLKIT=$REPO KAWA_LEARN=$FIX
today=$(date +%F); DOJO=$HOME/dojo
rec() { printf '%s\t%s\n' "$1" "$2" >>"$ST/days"; }
clean() { rm -rf "$ST" "$DOJO"; mkdir -p "$ST"; }

case_ "every lesson laid out at 120, 88, 60, 40, 20 and 9 columns: nothing wider than the window, no word lost"
out=$(python3 -B -I "$C/learn_walk.py" "$REPO" "$FIX" 120 88 60 40 20 9 2>&1) && _ok || _no "$(tail -n 6 <<<"$out")"

case_ "S90.2: every real lesson (docs/lessons) laid out at 120, 60 and 20: no [[key]] markup left raw on screen, its keys keycaps"
out=$(python3 -B -I "$C/learn_walk.py" "$REPO" "$REPO/docs/lessons" 120 60 20 2>&1) && _ok || _no "$(tail -n 6 <<<"$out")"

case_ "the Start screen (S234.4): 'day N of T' and the Start key with its word, a blank row between, nothing else: no heading, list, hint, count or footer"
clean; s=$(pty 118x40 '!dump' | screens)
rows=$(sed '1d' <<<"$s" | sed '/^--- cursor/,$d')
eq "$(grep -c '[^ ]' <<<"$rows")" 2 "more than two lines on the Start screen: $s"
has "$s" "day 1 of 3"; has "$s" "start"; has "$s" $'\U000ff001\U000ff065\U000ff06e\U000ff074\U000ff065\U000ff072\U000ff002   start'
for w in "the panel" "learning" "lessons" "review" "handbook" "progress" "esc" "Traceback" "…"; do lacks "$s" "$w"; done
case_ "centred on the cell grid: the first line on row 19 of 40, the key two rows under it, centred; the line on the key's axis, the nearest cell (as typing and chess)"
a=$(grep -n 'day 1 of 3' <<<"$rows" | cut -d: -f1); b=$(grep -n 'start' <<<"$rows" | cut -d: -f1)
eq "$a" 19 "the first line's row"; eq "$b" 21 "the key's row"
l=$(sed -n "${a}p" <<<"$rows"); [[ $l =~ ^(\ *)day ]] && eq "${#BASH_REMATCH[1]}" 54 "day N of T: 54 columns in (the key's 51 + 3: its 10 cells' middle nearest the key's ink)" || _no "[$l]"
l=$(sed -n "${b}p" <<<"$rows"); [[ $l =~ ^(\ *). ]] && eq "${#BASH_REMATCH[1]}" 51 "the key: 51 columns in (15 of it)" || _no "[$l]"
case_ "N is the days practised, today counted once; T the course's days, N never past it (S234.4)"
clean; s=$(pty 118x40 '!dump' | screens); has "$s" "day 1 of 3" "the very first open: today is day 1"
rec 2026-01-01 the-panel; s=$(pty 118x40 '!dump' | screens); has "$s" "day 2 of 3" "one earlier day, today the second"
rec 2026-01-01 first-print; s=$(pty 118x40 '!dump' | screens); has "$s" "day 2 of 3" "two lessons of one day are one day"
rec "$today" the-keys; s=$(pty 118x40 '!dump' | screens); has "$s" "day 2 of 3" "practised today too: still the second, today is counted once"
rec 2026-01-02 names; s=$(pty 118x40 '!dump' | screens); has "$s" "day 3 of 3" "a third date, the third day"
clean; printf '2026-01-05\tthe-panel#1\tright\n' >"$ST/reviews"; s=$(pty 118x40 '!dump' | screens); has "$s" "day 2 of 3" "a card answered is a day practised"
for d in 06 07 08; do printf '2026-01-%s\tthe-panel#1\tright\n' $d >>"$ST/reviews"; done; s=$(pty 118x40 '!dump' | screens); has "$s" "day 3 of 3" "capped at T"
case_ "Esc and q on the Start screen leave the app; any other key but Enter does nothing"
clean; o=$(pty 118x40 '\x1b' 2>&1); eq "$?" 0 "$o"; o=$(pty 118x40 q 2>&1); eq "$?" 0 "$o"
s=$(pty 118x40 j k x ' ' '\t' '!dump' | screens); has "$s" "day 1 of 3"; lacks "$s" "the panel"
case_ "every size down to a single cell draws, and closes"
for z in 1x1 2x2 5x3 10x4 20x5 30x6 46x8 99x10 100x12 240x70; do
  o=$(pty "$z" j '\t' '\r' j s '\r' '\x1b' 2>&1); rc=$?
  eq "$rc" 0 "$z: exit $rc: ${o: -300}"
done

case_ "a lesson: its idea, a table, the exercise, the check; the answer only on s; the end says what Enter does"
clean; s=$(pty 118x40 '\r' '!wait' '0.5' '!dump' | screens)
has "$s" "the panel"; has "$s" "one key"; has "$s" "exercise"; has "$s" "Which key opens the panel?"; lacks "$s" "day 1" "no day on a lesson's heading"
has "$s" "answer it"; lacks "$s" "closes it Super"
out=$(pty 118x40 '\r' '!wait' '0.5' s '!dump' | screens); has "$out" "answer"; has "$out" "Super+U"
case_ "an ask: a wrong answer is not stamped, and said; the right one, in any case or spacing, is"
clean; s=$(pty 118x40 '\r' '!wait' '0.5' '\r' 'x' 'y' '\r' '!wait' '0.2' '!dump' | screens); has "$s" "not yet"; has "$s" "xy"
[[ ! -s $ST/days ]] && _ok || _no "a wrong answer stamped: $(cat "$ST/days")"
pty 118x40 '\r' '!wait' '0.5' '\r' 's' 'u' 'p' 'e' 'r' ' ' '+' ' ' 'u' '\r' '!wait' '0.2' >/dev/null
eq "$(cat "$ST/days")" "$today"$'\t'"the-panel"
case_ "Esc while answering: back to the page, nothing kept, nothing typed taken for a key"
clean; pty 118x40 '\r' '!wait' '0.5' '\r' 'q' '\x1b' '!wait' '0.2' >/dev/null; rc=$?; eq "$rc" 0; [[ ! -s $ST/days ]] && _ok || _no "stamped"
case_ "a run check: nothing there, said; the wrong output, shown; the right one stamps; Enter goes on to the other of the pair"
clean; rec "$today" the-panel
s=$(pty 118x40 '\r' '!wait' '0.5' 'G' '\r' '!wait' '0.5' '!dump' | screens); has "$s" "not yet"; has "$s" "is not there yet"; lacks "$(cat "$ST/days")" first-print
mkdir -p "$DOJO/hello"; echo 'print("nope")' >"$DOJO/hello/hello.py"
s=$(pty 118x40 '\r' '!wait' '0.5' 'G' '\r' '!wait' '0.5' '!dump' | screens); has "$s" "nope"; lacks "$(cat "$ST/days")" first-print
echo 'import sys; sys.exit(4)' >"$DOJO/hello/hello.py"
s=$(pty 118x40 '\r' '!wait' '0.5' 'G' '\r' '!wait' '0.5' '!dump' | screens); has "$s" "status 4"
echo 'print("hello")' >"$DOJO/hello/hello.py"
s=$(pty 118x40 '\r' '!wait' '0.5' 'G' '\r' '!wait' '0.5' '!dump' | screens); has "$s" "done"; lacks "$s" "not yet"
has "$(cat "$ST/days")" first-print; eq "$(cut -f1 "$ST/days" | sort -u)" "$today"
s=$(pty 118x40 '\r' '!wait' '0.4' '!dump' | screens); has "$s" "today's lesson is done"; lacks "$s" "the keys" "both of the day stamped: Start has nothing to begin, one quiet line"
case_ "the pair walked: its first done, Enter opens the other; the second done, Enter ends the day with one quiet line (no number), then the Start screen"
clean; rec "$today" first-print
s=$(pty 118x40 '\r' '!wait' '0.5' 'G' '\r' 'S' 'u' 'p' 'e' 'r' '+' 'U' '\r' '!wait' '0.2' '\r' '!wait' '0.2' '!dump' | screens); has "$s" "today's lesson is done"
eq "$(sed '1d' <<<"$s" | sed '/^--- cursor/,$d' | grep -c '[^ ]')" 1 "the quiet line alone on the screen"
clean; rec "$today" first-print
s=$(pty 118x40 '\r' '!wait' '0.5' 'G' '\r' 'S' 'u' 'p' 'e' 'r' '+' 'U' '\r' '!wait' '0.2' '\r' '!wait' '0.2' '\r' '!wait' '0.3' '!dump' | screens); has "$s" "day 1 of 3"; has "$s" "start"; lacks "$s" "today's lesson is done" "a key ends the line at once"
clean; rec "$today" first-print
s=$(pty 118x40 '\r' '!wait' '0.5' 'G' '\r' 'S' 'u' 'p' 'e' 'r' '+' 'U' '\r' '!wait' '0.2' '\r' '!wait' 2 '!dump' | screens); has "$s" "start"; lacks "$s" "today's lesson is done" "the line goes by itself in a second and a half"
clean; s=$(pty 118x40 '\r' '!wait' '0.5' 'G' '\r' 'S' 'u' 'p' 'e' 'r' '+' 'U' '\r' '!wait' '0.2' '!dump' | screens); has "$s" "next: a program that says hello"
case_ "Esc in a lesson asks nothing: the Start screen, the lesson's place kept"
clean; s=$(pty 118x20 '\r' '!wait' '0.5' G '\x1b' '!wait' '0.2' '!dump' | screens); has "$s" "day 1 of 3"; lacks "$s" "Which key opens"
case_ "one day a date: a day done on an earlier date gives the next; done today, it stays and the next waits (Start opens what the run chooses)"
clean; rec 2026-01-01 the-panel; rec 2026-01-01 first-print
s=$(pty 118x40 '\r' '!wait' '0.5' '!dump' | screens); has "$s" "the keys" "day 2's first lesson"; lacks "$s" "Which key opens the panel"
clean; rec "$today" the-panel; rec "$today" first-print
s=$(pty 118x40 '\r' '!wait' '0.3' '!dump' | screens); has "$s" "today's lesson is done" "done today: nothing more, the next waits for its date"; lacks "$s" "a name for a value"
case_ "the place Super+U's row reads, and the words of --place"
clean; rec 2026-01-01 the-panel; rec 2026-01-01 first-print; kawa-learn --place >"$TMP/words"
has "$(cat "$TMP/words")" "day 2 of 3 · next: the keys"
eq "$(cat "$ST/learn.place")" $'2\t3\tthe keys\t10\t50'
case_ "every day done: Start has nothing to begin, its quiet line, every key still works"
clean; for i in the-panel first-print the-keys names keeping-it-well-and-why-a-long-name-wraps loops; do rec 2026-01-01 "$i"; done
printf '%s\tthe-panel#1\tright\n' "$today" >"$ST/reviews"
s=$(pty 118x40 '!dump' '\r' '!dump' '\x1b' '!dump' | screens); has "$s" "day 2 of 3"; has "$s" "today's lesson is done"; lacks "$s" "next"
eq "$(kawa-learn --place)" "day 3 of 3"
case_ "part 2 alone (syllabus day 59 on): the day one lesson, Start opens it, --text and --place"
cp -r "$FIX" "$TMP/l3"; sed 's/^id: names/id: solo/; s/^title: .*/title: a day of its own/; s/^minutes: .*/minutes: 25/' "$FIX/names.md" >"$TMP/l3/solo.md"
printf '4\t-\tsolo\n' >>"$TMP/l3/days.tsv"
clean; for i in the-panel first-print the-keys names keeping-it-well-and-why-a-long-name-wraps loops; do rec 2026-01-01 "$i"; done
printf '%s\tthe-panel#1\tright\n' "$today" >"$ST/reviews"
s=$(KAWA_LEARN=$TMP/l3 pty 118x40 '!dump' | screens); has "$s" "day 2 of 4"
s=$(KAWA_LEARN=$TMP/l3 pty 118x40 '\r' '!wait' '0.5' '!dump' | screens); has "$s" "a day of its own"; lacks "$s" "a name for a value"; lacks "$s" "Traceback"; lacks "$s" "…"
s=$(KAWA_LEARN=$TMP/l3 pty 118x40 '\r' '!wait' '0.5' l h n p '!dump' '\x1b' '!dump' | screens); has "$s" "day 2 of 4"; lacks "$s" "Traceback"
out=$(KAWA_LEARN=$TMP/l3 kawa-learn --text 2>&1); has "$out" "a day of its own — day 4 of 4"
eq "$(KAWA_LEARN=$TMP/l3 kawa-learn --place)" "day 4 of 4 · next: a day of its own"
rec 2026-01-02 solo; eq "$(KAWA_LEARN=$TMP/l3 kawa-learn --place)" "day 4 of 4" "its one lesson finishes the day"

case_ "s60e3: --text: --cols without a number is a usage error (2), under 8 columns laid out at 8, on a terminal with no keyboard (stdin not a tty) it stops after the lesson"
clean; out=$(kawa-learn --text --cols x 2>&1); rc=$?; eq "$rc" 2; has "$out" "usage: kawa-learn --text"
eq "$(kawa-learn --text --cols 3 2>&1)" "$(kawa-learn --text --cols 8 2>&1)" "3 columns is not laid out as 8"
stub less 'cat >/dev/null'
rc=$(python3 -B -I -c '
import os, pty, subprocess, sys
m, s = pty.openpty()
try:
    print(subprocess.run(sys.argv[1:], stdin=subprocess.DEVNULL, stdout=s, stderr=s, timeout=20).returncode)
except subprocess.TimeoutExpired:
    print("hung")' kawa-learn --text)
eq "$rc" 0 "no keyboard: $rc"
case_ "a lesson by name; none by a wrong name; a record that cannot be read: its bad lines passed over"
clean; s=$(pty 118x40 --arg names '!wait' '0.5' '!dump' | screens); has "$s" "a name for a value"
rc 2 kawa-learn nonsense </dev/null
clean; printf 'rubbish\n2026-01-01\tthe-panel\nx\ty\tz\n' >"$ST/days"; s=$(pty 118x40 '!dump' | screens); has "$s" "day 2 of 3"
has "$(cat "$ST/days")" "rubbish" "the file is only added to"
case_ "where you stopped: closed mid-lesson it opens there; opened from the other, it starts at its top"
clean; pty 118x20 '\r' '!wait' '0.5' G q q >/dev/null; [[ $(cut -f1 "$ST/learn.at") == the-panel ]] && _ok || _no "not kept: $(cat "$ST/learn.at" 2>/dev/null)"
n=$(cut -f2 "$ST/learn.at"); ((n > 0)) && _ok || _no "the block: $n"
case_ "a window resized under a lesson: nothing over the edge"
clean; pty 118x40 '\r' '!wait' '0.5' =40x12 '!wait' '0.1' =9x5 '!wait' '0.1' =118x40 >/dev/null; eq "$?" 0
case_ "the mouse on the Start screen: a click on the key (row 21, columns 52 to 66) begins; anywhere else, the wheel or motion alone, nothing; in a lesson nothing is taken from the terminal"
clean; s=$(pty 118x40 '\x1b[<0;56;21M' '!wait' '0.5' '!dump' | screens); has "$s" "Which key opens the panel?"
s=$(pty 118x40 '\x1b[<0;56;21m' '\x1b[<0;56;5M' '\x1b[<0;40;21M' '\x1b[<0;67;21M' '\x1b[<64;56;21M' '\x1b[<35;56;21M' '!wait' '0.4' '!dump' | screens); has "$s" "day 1 of 3"; lacks "$s" "Which key"
case_ "Start begun again after a lesson was left: the lesson opens where it was"
clean; s=$(pty 118x20 '\r' '!wait' '0.5' G '\x1b' '\r' '!wait' '0.4' '!dump' | screens); has "$s" "Which key opens the panel?" "back near its end, not at its top"; lacks "$s" "one key"
case_ "the theme switches under it: foot's word that it did, nothing falls"
clean; pty 118x40 '\x1b[?997;2n' '\r' '!wait' '0.5' '\x1b[?997;1n' >/dev/null; eq "$?" 0
case_ "a folder for the state that cannot be written: the page goes on, the stamp lasts the window"
clean; chmod 500 "$ST"; o=$(pty 118x40 '\r' '!wait' '0.5' '\r' 'S' 'u' 'p' 'e' 'r' '+' 'U' '\r' '!wait' '0.2' 2>&1); rc=$?; chmod 700 "$ST"; eq "$rc" 0 "${o: -200}"

case_ "as plain text: no escape, today's by itself, one by name, never its answer; a wrong name said"
clean; out=$(kawa-learn --text 2>&1); has "$out" "the panel — day 1 of 3"; lacks "$out" $'\e'; has "$out" "Which key opens"
lacks "$out" "the panel, on its first section  Super+U\$"
out=$(kawa-learn --text names --cols 60); has "$out" "a name for a value — day 2 of 3"; lacks "$out" 'print(name)'
eq "$(awk '{ if (length($0) > 60) print }' <<<"$out" | wc -l)" 0 "wider than asked"
out=$(kawa-learn --text nonsense 2>&1); eq "$?" 1; has "$out" "no lesson nonsense"
out=$(TERM=linux kawa-learn --text the-panel --cols 40); lacks "$out" "—"; lacks "$out" "│"

case_ "no page in a browser (S63: learning is the terminal's alone): --page is misuse"
clean; out=$(kawa-learn --page the-panel 2>&1); eq "$?" 2; has "$out" "usage: kawa-learn [ID | --part start | --text [ID] | --place]"
lacks "$(cat "$REPO/bin/kawa-learn")" "helium" "Helium is not called"

case_ "the lessons missing: said, with what puts them back; none yet: said; no terminal: said"
out=$(KAWA_LEARN=$TMP/none kawa-learn 2>&1); eq "$?" 1; has "$out" "fedokawaii repair"
out=$(KAWA_LEARN=$REPO/docs/lessons kawa-learn --place 2>&1); rc=$?; [[ $rc == 0 || $out == *"no lessons in"* ]] && _ok || _no "$out"
out=$(kawa-learn </dev/null 2>&1); eq "$?" 2; has "$out" "needs a terminal"
out=$(KAWA_TOOLKIT=$TMP/none kawa-learn --place 2>&1); eq "$?" 1; has "$out" "lessons.py cannot be read"
done_

case_ "the course as it ships: every day's lessons as text in time; a term fence a word's box, a file fence its name over the code, a hint fence cut at a space, no fence shown raw"
out=$(KAWA_LEARN=$REPO/docs/lessons kawa-learn --place 2>&1); eq "$?" 0 "$out"
for id in $(grep -v '^#' "$REPO/docs/lessons/days.tsv" | cut -f2,3 | tr '\t' '\n' | grep -vx -- -); do
  out=$(KAWA_LEARN=$REPO/docs/lessons timeout 10 kawa-learn --text "$id" --cols 60 </dev/null 2>&1); rc=$?
  # (a fence raw is a line that starts with one; a command may hold the three backticks: day 117's sed)
  { [[ $rc == 0 ]] && ! grep -qE '^[[:space:]│·]*```' <<<"$out"; } || { _no "$id: exit $rc: ${out:0:200}"; continue; }
  [[ $(awk 'length > 60' <<<"$out") == "" ]] || _no "$id: a line over 60 columns"
done
out=$(KAWA_LEARN=$REPO/docs/lessons kawa-learn --text bash-first-script --cols 60 </dev/null 2>&1)
has "$out" "shebang: the first line"; has "$out" "hello.sh"
[[ $out != *"↳"* ]] && _ok || _no "a hint cut inside a word: $(grep -m1 -B1 '↳' <<<"$out")"
case_ "the checks' own rules: an answer whatever its case, spaces, quotes; a run stopped at its limit, its group gone, what it printed kept"
python3 -B -c '
import os, sys, tempfile, time
sys.path.insert(0, sys.argv[1] + "/lib")
import lessons as l
assert l.same_answer(" super + u.", "Super+U") and l.same_answer("`Super+U`", "Super+U") and not l.same_answer("", "x") and not l.same_answer("", "") and not l.same_answer("` .", "''") and not l.same_answer("Super+I", "Super+U")
d = tempfile.mkdtemp(); os.mkdir(d + "/f"); l.RUN_SECONDS = 1
c = {"in": "f", "expect": "a\nb", "exit": 3}
got = l.run_check({**c, "run": "printf \"a\\nb\\n\"; echo oops >&2; exit 3"}, d); assert got["passed"] and got["err"] == "oops\n", got
got = l.run_check({**c, "run": "printf a; exit 3"}, d); assert not got["passed"] and got["status"] == 3, got
t = time.monotonic(); got = l.run_check({**c, "run": "echo a; sleep 60 & wait"}, d); assert got["status"] is None and got["out"] == "a\n" and time.monotonic() - t < 3, got
t = time.monotonic(); got = l.run_check({**c, "run": "exec >&- 2>&-; sleep 60"}, d); assert got["status"] is None and time.monotonic() - t < 3, got
got = l.run_check({**c, "run": "yes"}, d); assert got["status"] is None and not got["passed"]
assert l.run_check({**c, "in": "g", "run": "true"}, d)["status"] == "no folder"
' "$REPO" && _ok || _no "the checks"
case_ "the design's page: the stamp's inks are the mood's own"
has "$(cat "$REPO/bin/kawa-learn")" '"accent_hi" if hot else "accent" if done else "edge2"'
case_ "ten seconds of anything: keys, the mouse, sizes from one cell to the whole screen — no Traceback"
out=$(pty 118x40 '!fuzz' 10 "$RANDOM" 2>&1); r=$?; ((r == 0)) && _ok || _no "exit $r: ${out: -600}"
case_ "S60.3: its kept files of every size and shape (missing, a folder, unreadable, 4 MB, noise, not UTF-8, impossible dates, other digits) — the room, --place and --text: no Traceback, no hang"
out=$(python3 -B -I "$C/learn_state_fuzz.py" "$REPO" "$REPO/docs/lessons" --rounds 30 --seed "$RANDOM" 2>&1); r=$?; ((r == 0)) && _ok || _no "exit $r: ${out: -900}"
case_ "s60d2c: a kill between open and os.replace leaves learn.at.<pid>: the next write clears the dead writers' strays, never a live one's"
python3 -B -c '
import importlib.machinery, importlib.util, os, random, signal, subprocess, sys, tempfile, time
ld = importlib.machinery.SourceFileLoader("kl", sys.argv[1]); sp = importlib.util.spec_from_loader("kl", ld); l = importlib.util.module_from_spec(sp); ld.exec_module(l)
d = tempfile.mkdtemp(); at = os.path.join(d, "learn.at")
for n in range(60):
    pid = os.fork()
    if pid == 0:
        while True:
            l.write_file(at, "x\t%d\n" % n * 2000)
    time.sleep(random.random() / 200); os.kill(pid, signal.SIGKILL); os.waitpid(pid, 0)
live = subprocess.Popen(["sleep", "30"]); open(f"{at}.{live.pid}", "w").close(); open(at + ".old", "w").close()
l.write_file(at, "a\t1\n")
left = sorted(os.listdir(d)); live.kill()
assert left == sorted(["learn.at", "learn.at.old", f"learn.at.{live.pid}"]), left
assert open(at).read() == "a\t1\n"
' "$REPO/bin/kawa-learn" && _ok || _no "strays left"
case_ "S60.3: a record's date is a real day in ASCII digits, 1970 to 9000 (2026-13-45 crashed the room)"
python3 -B -I -c 'import sys; sys.path.insert(0, sys.argv[1]); import lessons as l
assert l.is_date("2026-11-11") and l.is_date("2024-02-29") and l.is_date("9000-12-31")
assert not any(map(l.is_date, ["2026-13-45", "2026-02-29", "0000-00-00", "9999-12-31", "1969-12-31", "２０２６-１１-１１", "2026-11-1"]))' "$REPO/lib" && _ok || _no "is_date"

case_ "a chord or a [[key]] in a lesson's words is drawn as keycaps (ends U+FF001/U+FF002, letters U+FF000 + sign); code stays words"
python3 -B -c '
import importlib.machinery, importlib.util, sys
ld = importlib.machinery.SourceFileLoader("kl", sys.argv[1]); sp = importlib.util.spec_from_loader("kl", ld); l = importlib.util.module_from_spec(sp); ld.exec_module(l)
r = l.inline("Press Super+Escape or `Ctrl+C`.")
assert r[1][0] == "\U000ff001\U0010039b\U001003ab\U001003e5\U001003f3\U001003e3\U000ff002", r   # (S246.2: the tile dropped 2 rows as a whole: its ink centred)
assert ("Ctrl+C", l.mix("", l.BAND)) in r, r
r = l.inline("Then [[Enter]], or [[Super+Return]]; `[[ -n $x ]]` stays code.")
assert r[1] == ("\U000ff001" + "".join(chr(0xff000 + ord(c)) for c in "enter") + "\U000ff002", l.MUTED), r
assert r[3][0] == "\U000ff001\U000ff01b\U000ff02b" + "".join(chr(0xff000 + ord(c)) for c in "enter") + "\U000ff002", r   # (Super and a capital-high word: not moved)
assert ("[[ -n $x ]]", l.mix("", l.BAND)) in r and not any("[[" in t for t, _ in r if "$" not in t), r
' "$REPO/bin/kawa-learn" && _ok || _no "the chord's caps"

case_ "one form each (S233): a letter in a chord as it is typed (Super+Q is q, a capital with Shift alone); a chord one keycap, Super and Shift their pictures, as screen_tile (design-system §7 Keys); a level ten cells of pips (U+FF00F lit in the words' ink, U+FF010 faint), no segments"
python3 -B -c '
import importlib.machinery, importlib.util, sys
ld = importlib.machinery.SourceFileLoader("kl", sys.argv[1]); sp = importlib.util.spec_from_loader("kl", ld); l = importlib.util.module_from_spec(sp); ld.exec_module(l)
t = lambda k: "\U000ff001" + "".join(chr(0xff000 + ord(c)) for c in k) + "\U000ff002"
assert l.tiles("Super+Q") == "\U000ff001\U0010031b\U0010032b\U00100371\U000ff002", l.tiles("Super+Q")
assert l.tiles("Super+Shift+Q") == "\U000ff001\U0010039b\U001003ab\U0010039c\U001003ab\U001003d1\U000ff002", l.tiles("Super+Shift+Q")
assert l.tiles("Ctrl+C") == t("ctrl+c") and l.tiles("+") == "\U000ff001\U001003ab\U000ff002", (l.tiles("Ctrl+C"), l.tiles("+"))
assert l.tiles("G") == t("G") and l.tiles("Return") == t("enter")
assert l.tile("enter") == (t("enter"), l.MUTED), l.tile("enter")
assert not hasattr(l, "lit") and not hasattr(l, "POINTER"), "the pointer of a row is the panels own, not one of a text screen any more"
assert l.pips(3, 10) == [("\U000ff00f" * 3, ""), ("\U000ff010" * 7, l.FAINT)]
src = open(sys.argv[1]).read()
assert "READ_OFF" not in src and "BAND_EDGE" not in src and "(\"\u2500\" *" not in src.split("def item(")[1] and "▄" not in src
' "$REPO/bin/kawa-learn" && _ok || _no "one form each"

case_ "too small says so; a window of 40 x 10 and over draws the Start screen"
clean
s=$(pty 39x10 '!dump' | screens); has "$s" "make the window bigger"; has "$s" "39 × 10 now, 40 × 10 at least"; lacks "$s" "day 1"
s=$(pty 40x9 '!dump' =40x10 '!dump' | screens); has "$s" "40 × 9 now"; has "$s" "day 1 of 3"
s=$(pty 20x10 '!dump' | screens); has "$s" "make the window"; lacks "$s" "…"
case_ "Super+Q is a hang-up: the lesson's place is kept (learn.at), the next start is the Start screen"
clean; python3 -B -I "$C/learn_pty.py" 118x40 '\r' '!wait' 0.5 '!hup' >/dev/null; [[ $(cut -f1 "$ST/learn.at") == the-panel ]] && _ok || _no "no place kept: $(cat "$ST/learn.at" 2>/dev/null)"
[[ ! -e $ST/learn.screen ]] && _ok || _no "a part kept: it is the Start screen every time"
s=$(python3 -B -I "$C/learn_pty.py" 118x40 '!wait' 0.5 '!dump' | screens); has "$s" "day 1 of 3"; lacks "$s" "Super+U"
# (F16, v9 rule 1: never bold — the Start screen and a lesson's page)
for k in '!dump' "\r"; do eq "$(pty 118x40 "$k" '!dump' | grep '^--- bold')" "--- bold 0" "bold after '$k'"; done
s=$(pty 118x40 --arg --part --arg start '!dump' | screens); has "$s" "day 1 of 3"
rc 2 kawa-learn --part nonsense </dev/null
rc 2 kawa-learn --part badges </dev/null
# (docs/figures are the book's pictures: kawa-learn no longer draws them, S234.4; the files stay as they are)
case_ "docs/figures: every picture named by the guide, PNG, under 6 MB together"
for f in "$REPO"/docs/figures/*.png; do n=${f##*/}; grep -qF "<!-- fig:${n%.png} |" "$REPO/docs/fedokawaii-guide.md" && [[ $(head -c 8 "$f" | od -An -tx1 | tr -d ' ') == 89504e470d0a1a0a ]] && _ok || _no "$n: not a picture of the guide, or not PNG"; done
sz=$(du -cb "$REPO"/docs/figures/*.png | tail -1 | cut -f1); ((sz < 6 * 1024 * 1024)) && _ok || _no "the pictures weigh $sz bytes"

done_

#!/usr/bin/env bash
# tests/content/test_learn.sh — the lessons (Super+U → learning → lessons): the old Guide
# PDF gone; kawa-learn in a terminal of its own (learn_pty.py reads back what it draws), on three days of
# fixtures/lessons: the pair, its checks, every key and window size, the record kept across a kill and a
# bad file, the reader never falling over.
. "$(dirname "$0")/lib.sh"
sandbox
export KAWA_LEARN=$REPO/docs/lessons PATH=$REPO/bin:$PATH
FIX=$C/fixtures/lessons
ST=$XDG_STATE_HOME/fedokawaii
stub bat 'cat'
pty() { rm -f "$ST/learn.screen"; python3 -B -I "$C/learn_pty.py" "$@"; }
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

case_ "the day: today's pair, a mark on the first to do, what comes next told, how far; no ellipsis"
clean; s=$(pty 118x40 l '!dump' | screens)
has "$s" "day 1"; has "$s" "1 of 3"; has "$s" "the panel"; has "$s" "a program that says hello"; has "$s" "10 min"
has "$s" "next"; has "$s" "the keys"; has "$s" "a name for a value"; has "$s" "day 2"
has "$s" "takes"; has "$s" "you answer"; has "$s" "0 of 3"; lacks "$s" "…"; lacks "$s" "Traceback"
case_ "§7, by the columns: a row's name from 9, the time at the block's end, the pane beside it"
l=$(grep -F 'a program that says hello' <<<"$s" | head -n 1); [[ $l =~ ^(.*)a\ program ]] && eq "${#BASH_REMATCH[1]}" 11 "two of margin, its name at 9: [$l]" || _no "[$l]"
[[ $l =~ 15\ min ]] && _ok || _no "no time on the row: [$l]"
case_ "too narrow for a pane: the pair alone, the same rows; and every size down to a single cell draws, and closes"
s=$(pty 60x20 l '!dump' | screens); has "$s" "the panel"; has "$s" "days"; lacks "$s" "takes"
for z in 1x1 2x2 5x3 10x4 20x5 30x6 46x8 99x10 100x12 240x70; do
  o=$(pty "$z" j '\t' '\r' j s '\r' '\x1b' 2>&1); rc=$?
  eq "$rc" 0 "$z: exit $rc: ${o: -300}"
done

case_ "a lesson: its idea, a table, the exercise, the check; the answer only on s; the end says what Enter does"
clean; s=$(pty 118x40 '\r' '!wait' '0.5' '!dump' | screens)
has "$s" "the panel"; has "$s" "one key"; has "$s" "exercise"; has "$s" "Which key opens the panel?"; has "$s" "day 1"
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
s=$(pty 118x40 '\r' '!wait' '0.5' 'G' '\r' '!wait' '0.5' '!dump' | screens); has "$s" "the day"; lacks "$s" "not yet"
has "$(cat "$ST/days")" first-print; eq "$(cut -f1 "$ST/days" | sort -u)" "$today"
s=$(pty 118x40 l '!dump' | screens); has "$s" "day 1"; has "$s" "the keys"
case_ "the pair walked: its first done, Enter opens the other; the second done, Enter is the day"
clean; rec "$today" first-print
s=$(pty 118x40 '\r' '!wait' '0.5' 'G' '\r' 'S' 'u' 'p' 'e' 'r' '+' 'U' '\r' '!wait' '0.2' '!dump' | screens); has "$s" "the day"
clean; s=$(pty 118x40 '\r' '!wait' '0.5' 'G' '\r' 'S' 'u' 'p' 'e' 'r' '+' 'U' '\r' '!wait' '0.2' '!dump' | screens); has "$s" "next: a program that says hello"
case_ "one day a date: a day done on an earlier date gives the next; done today, it stays and the next waits"
clean; rec 2026-01-01 the-panel; rec 2026-01-01 first-print
s=$(pty 118x40 l '!dump' | screens); has "$s" "the keys"; has "$s" "2 of 3"
s=$(pty 118x40 l h '!dump' | screens); has "$s" "the panel"; has "$s" "1 of 3" "← a day before"
s=$(pty 118x40 l l '!dump' | screens); has "$s" "2 of 3" "→ past today: stays"; lacks "$s" "3 of 3"
clean; rec "$today" the-panel; rec "$today" first-print
s=$(pty 118x40 l '!dump' | screens); has "$s" "1 of 3"; has "$s" "the keys"; has "$s" "stamped"
s=$(pty 118x40 l l '!dump' | screens); lacks "$s" "2 of 3" "the next waits for its date"
case_ "the place Super+U's row reads, and the words of --place"
clean; rec 2026-01-01 the-panel; rec 2026-01-01 first-print; kawa-learn --place >"$TMP/words"
has "$(cat "$TMP/words")" "day 2 of 3 · next: the keys"
eq "$(cat "$ST/learn.place")" $'2\t3\tthe keys\t10\t50'
case_ "every day done: nothing next, every key still works"
clean; for i in the-panel first-print the-keys names keeping-it-well-and-why-a-long-name-wraps loops; do rec 2026-01-01 "$i"; done
s=$(pty 118x40 l '!dump' j '\r' '\x1b' '!dump' | screens); has "$s" "3 of 3"; has "$s" "3 of 3"; lacks "$s" "next"
eq "$(kawa-learn --place)" "day 3 of 3"
case_ "part 2 alone (syllabus day 59 on): the day one lesson, every key on it and in it, --text and --place"
cp -r "$FIX" "$TMP/l3"; sed 's/^id: names/id: solo/; s/^title: .*/title: a day of its own/; s/^minutes: .*/minutes: 25/' "$FIX/names.md" >"$TMP/l3/solo.md"
printf '4\t-\tsolo\n' >>"$TMP/l3/days.tsv"
clean; for i in the-panel first-print the-keys names keeping-it-well-and-why-a-long-name-wraps loops; do rec 2026-01-01 "$i"; done
s=$(KAWA_LEARN=$TMP/l3 pty 118x40 l '!dump' j k G g '\t' '!dump' | screens); has "$s" "4 of 4"; has "$s" "a day of its own"; has "$s" "25 min"
lacks "$s" "a name for a value"; lacks "$s" "Traceback"; lacks "$s" "…"
s=$(KAWA_LEARN=$TMP/l3 pty 118x40 '\r' '!wait' '0.5' l h n p '!dump' '\x1b' '!dump' | screens); has "$s" "a day of its own"; lacks "$s" "Traceback"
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
clean; printf 'rubbish\n2026-01-01\tthe-panel\nx\ty\tz\n' >"$ST/days"; s=$(pty 118x40 l '!dump' | screens); has "$s" "day 1"
has "$(cat "$ST/days")" "rubbish" "the file is only added to"
case_ "where you stopped: closed mid-lesson it opens there; opened from the other, it starts at its top"
clean; pty 118x20 '\r' '!wait' '0.5' G q q >/dev/null; [[ $(cut -f1 "$ST/learn.at") == the-panel ]] && _ok || _no "not kept: $(cat "$ST/learn.at" 2>/dev/null)"
n=$(cut -f2 "$ST/learn.at"); ((n > 0)) && _ok || _no "the block: $n"
case_ "a window resized under a lesson: nothing over the edge"
clean; pty 118x40 '\r' '!wait' '0.5' =40x12 '!wait' '0.1' =9x5 '!wait' '0.1' =118x40 >/dev/null; eq "$?" 0
case_ "the mouse on the day: a row clicked opens it; in a lesson nothing is taken from the terminal"
clean; s=$(pty 118x40 l '\x1b[<0;20;5M' '!wait' '0.5' '!dump' | screens); has "$s" "A program is a file"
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
clean; out=$(kawa-learn --page the-panel 2>&1); eq "$?" 2; has "$out" "usage: kawa-learn [ID | --part NAME | --text [ID] | --place]"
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
assert r[1][0] == "\U000ff001" + "".join(chr(0xff000 + ord(c)) for c in "super") + "\U000ff002\U000ff001" + "".join(chr(0xff000 + ord(c)) for c in "esc") + "\U000ff002", r
assert ("Ctrl+C", l.mix("", l.BAND)) in r, r
r = l.inline("Then [[Enter]], or [[Super+Return]]; `[[ -n $x ]]` stays code.")
assert r[1] == ("\U000ff001" + "".join(chr(0xff000 + ord(c)) for c in "enter") + "\U000ff002", l.MUTED), r
assert r[3][0] == "\U000ff001" + "".join(chr(0xff000 + ord(c)) for c in "super") + "\U000ff002\U000ff001" + "".join(chr(0xff000 + ord(c)) for c in "enter") + "\U000ff002", r
assert ("[[ -n $x ]]", l.mix("", l.BAND)) in r and not any("[[" in t for t, _ in r if "$" not in t), r
' "$REPO/bin/kawa-learn" && _ok || _no "the chord's caps"

case_ "one form each (S233): a letter in a chord as it is typed (Super+Q is q, a capital with Shift alone); the cursor's row the one pointer U+FF011; a level ten cells of pips (U+FF00F lit in the words' ink, U+FF010 faint), no segments"
python3 -B -c '
import importlib.machinery, importlib.util, sys
ld = importlib.machinery.SourceFileLoader("kl", sys.argv[1]); sp = importlib.util.spec_from_loader("kl", ld); l = importlib.util.module_from_spec(sp); ld.exec_module(l)
t = lambda k: "\U000ff001" + "".join(chr(0xff000 + ord(c)) for c in k) + "\U000ff002"
assert l.tiles("Super+Q") == t("super") + t("q"), l.tiles("Super+Q")
assert l.tiles("Super+Shift+Q") == t("super") + t("shift") + t("Q"), l.tiles("Super+Shift+Q")
assert l.tiles("G") == t("G") and l.tiles("Return") == t("enter")
r = l.lit(l.POINTER, [("  ", ""), ("x", l.MUTED)], {1})
assert r[0] == ("\U000ff011", l.mix(l.SELECT, l.ACCENT)), r
assert l.pips(3, 10) == [("\U000ff00f" * 3, ""), ("\U000ff010" * 7, l.FAINT)]
src = open(sys.argv[1]).read()
assert "READ_OFF" not in src and "BAND_EDGE" not in src and "(\"\u2500\" *" not in src.split("def item(")[1] and "▄" not in src
' "$REPO/bin/kawa-learn" && _ok || _no "one form each"

case_ "the room (S63.A.1): every part in one list, a letter goes there, Esc comes back, Super+Q resumes, too small says so"
clean; s=$(pty 118x40 '!dump' | screens)
for w in learning start lessons review progress handbook "first tour" "0 of 3 days" "the panel"; do has "$s" "$w"; done
for w in "the week" badges "concept map"; do lacks "$s" "$w" "S154.5: few choices on the screen: $w is its letter's (Super+/), no row"; done; lacks "$s" "close" "no footer of the keys every list has (§7 Footer)"
s=$(pty 118x40 m '!dump' '\x1b' '!dump' | screens); has "$s" "concept map"
s=$(pty 118x40 w '!dump' | screens); has "$s" "Cepeda"
s=$(pty 118x40 l '\x1b' '!dump' | screens); has "$s" "start"
# (Super+Q is a hang-up: the next start is the part he was in, a lesson at its place)
clean; python3 -B -I "$C/learn_pty.py" 118x40 '\r' '!wait' 0.5 '!hup' >/dev/null; eq "$(cat "$ST/learn.screen")" page
s=$(python3 -B -I "$C/learn_pty.py" 118x40 '!wait' 0.5 '!dump' '!hup' | screens); has "$s" "the panel"; has "$s" "Super+U"; lacks "$s" "handbook"
python3 -B -I "$C/learn_pty.py" 118x40 '\x1b' '!wait' 0.2 '!hup' >/dev/null; eq "$(cat "$ST/learn.screen")" day
s=$(python3 -B -I "$C/learn_pty.py" 118x40 '!dump' | screens); has "$s" "day 1 of 3"; lacks "$s" "handbook"
python3 -B -I "$C/learn_pty.py" 118x40 '\x1b' '!wait' 0.2 '!hup' >/dev/null; eq "$(cat "$ST/learn.screen")" home
s=$(pty 39x10 '!dump' | screens); has "$s" "make the window bigger"; has "$s" "39 × 10 now, 40 × 10 at least"; lacks "$s" "lessons"
s=$(pty 40x9 '!dump' =40x10 '!dump' | screens); has "$s" "40 × 9 now"
s=$(pty 20x10 '!dump' | screens); has "$s" "make the window"; lacks "$s" "…"
# (s61e2: progress and badges, the room at a part, a short window scrolls the list under the cursor)
clean; rec 2026-01-01 the-panel
s=$(pty 118x40 p '!dump' | screens); has "$s" "1 of 6 lessons"; has "$s" "1 of 3"; has "$s" "white belt"; has "$s" "to the yellow belt"
s=$(pty 118x40 b '!dump' | screens); has "$s" "the first seal"; has "$s" "1 of 10"; lacks "$s" "Traceback"
s=$(pty 118x40 '!dump' | screens); has "$s" "progress"; has "$s" "17 %"
# (F16, v9 rule 1: never bold — the home with today's card, a lesson's page, progress, badges)
for k in '!dump' "s" "p" "b"; do eq "$(pty 118x40 "$k" '!dump' | grep '^--- bold')" "--- bold 0" "bold after '$k'"; done
s=$(pty 118x40 --arg --part --arg badges '!dump' | screens); has "$s" "the first seal"
s=$(pty 40x10 G '!dump' | screens); has "$s" "first tour"
rc 2 kawa-learn --part nonsense </dev/null
# (B4 G3-07, §7 Cursor: the name and picture text_on_select (25), every other ink its own: a mark and a value as at rest; no bare key letter before it, S2.8)
clean
tile() { python3 -I -c 'import sys; print("\U000ff001" + "".join(chr(0xff000 + ord(c)) for c in sys.argv[1]) + "\U000ff002", end="")' "$1"; }   # (a key as §7 draws it)
cur() { pty 118x40 "$@" '!wait' 0.3 '!dump' | sed -n '/^--- cursor/{n;p}'; }
e=$'\U000ff011':16                           # (the one pointer, §7: U+FF011 in the accent, the cursor's column)
eq "$(cur)" "$e 󾀻  start:25" "the room's cursor row (its value is the card's title, said once: B4 G3-28)"
eq "$(cur l)" "$e 󾃻:20 󾀯  the panel:25 10 min:21" "a lesson's cursor row (the next one: its seal in accent_text)"
eq "$(cur h j j)" "$e 1:22 What this is:25" "the handbook's cursor row (a chapter: its number faint)"
# (s61e4: the first tour, a page per key from the handbook's §6.3, Enter on into ch. 7; the handbook's chapters, a reader on the lesson's layout)
clean; s=$(pty 118x40 f '!dump' | screens); has "$s" "first tour"; has "$s" "1 of 7"; has "$s" "$(tile super) is the Windows key" "the handbook's keys in bold drawn as keys (§7 Keys)"; has "$s" "$(tile enter) next"
s=$(pty 118x40 f '\r' '\r' '\r' '\r' '!dump' | screens); has "$s" "5 of 7"; has "$s" "the arrow at the right end of the bar"; has "$s" "close it with"
s=$(pty 118x40 f '\r' '\r' '\r' '\r' '\r' '\r' '!dump' '\r' '!wait' 0.5 '!dump' | screens); has "$s" "7 of 7"; has "$s" "next: Windows, workspaces and keys"; has "$s" "ch. 7"; has "$s" "Tiling, in pictures"
grep -qx toured "$ST/learn.guide" && _ok || _no "the tour's end not kept"
s=$(pty 118x40 '!dump' | screens); has "$s" "Windows, workspaces and keys"; lacks "$s" "first tour" "its row goes once it was seen"
s=$(pty 118x40 h '!dump' | screens); has "$s" "handbook"; has "$s" "Part I — Before you start"; has "$s" "What this is"
s=$(pty 118x40 h g '\r' '!wait' 0.5 G '!dump' '\x1b' '!dump' | screens); has "$s" "How to read this book"; has "$s" "next: Part I — Before you start"; has "$s" "1 of 58 read"
clean; python3 -B -I "$C/learn_pty.py" 118x40 h g j j '\r' '!wait' 0.5 ' ' ' ' '!hup' >/dev/null; eq "$(cat "$ST/learn.screen")" reader
s=$(python3 -B -I "$C/learn_pty.py" 118x40 '!wait' 0.5 '!dump' | screens); has "$s" "ch. 1"; lacks "$s" "Part I — Before"
s=$(pty 40x10 f '\r' '\r' '\r' '\r' '\r' '\r' '!dump' h '!dump' | screens); has "$s" "7 of 7"; lacks "$s" "…"; lacks "$s" "Traceback"
s=$(KAWA_GUIDE=$TMP/none pty 118x40 h '!dump' '\x1b' f '!dump' | screens); has "$s" "cannot be read"; lacks "$s" "Traceback"
# (s61e5: the handbook's pictures, docs/figures/NAME.png, a sixel where the window says its cells' pixels:
# whole pixels (1248 px at 1/2, 624 → 63 of 88 columns, centred), drawn while wholly in sight; else the caption alone)
case_ "the handbook's pictures: a sixel centred over its rows, gone when it leaves the view, back with it; no size, the caption"
mkdir -p "$TMP/figs"; cp "$REPO/docs/projects/tui/docs/screenshot.png" "$TMP/figs/desktop-dark.png"
clean; s=$(KAWA_FIGURES=$TMP/figs LEARN_PTY_CELL=10x20 pty 118x40 h g '\r' '!wait' 0.6 '!sixels' '!dump' j '!wait' 0.3 '!sixels' '!dump' k '!wait' 0.3 '!sixels')
eq "$(grep -c '^sixel' <<<"$s")" 2 "drawn, wiped, drawn again: $(grep '^sixel' <<<"$s")"; has "$s" "sixel 4 28"
has "$s" "The desktop on the dark theme"; lacks "$s" "Traceback"
l=$(sed -n '/^--- screen/,$p' <<<"$s" | sed -n 6p); [[ -z ${l// } ]] && _ok || _no "the picture's rows not kept blank: [$l]"
clean; s=$(KAWA_FIGURES=$TMP/figs pty 118x40 h g '\r' '!wait' 0.6 '!sixels' '!dump'); lacks "$s" "sixel "
l=$(grep -F 'The desktop on the dark theme' <<<"$s"); [[ $l =~ ^\ +.\ \ The ]] && _ok || _no "no picture icon before the caption: [$l]"
# (s61e6: the pictures themselves, by the kit (tools/figures.py): each one a fig: of the guide, PNG, the set under 6 MB)
case_ "docs/figures: every picture named by the guide, PNG, under 6 MB together; the reader draws the real one"
for f in "$REPO"/docs/figures/*.png; do n=${f##*/}; grep -qF "<!-- fig:${n%.png} |" "$REPO/docs/fedokawaii-guide.md" && [[ $(head -c 8 "$f" | od -An -tx1 | tr -d ' ') == 89504e470d0a1a0a ]] && _ok || _no "$n: not a picture of the guide, or not PNG"; done
sz=$(du -cb "$REPO"/docs/figures/*.png | tail -1 | cut -f1); ((sz < 6 * 1024 * 1024)) && _ok || _no "the pictures weigh $sz bytes"
clean; s=$(KAWA_FIGURES=$REPO/docs/figures LEARN_PTY_CELL=10x20 pty 118x40 h g '\r' '!wait' 0.6 '!sixels'); has "$s" "sixel "
# (s61e6e: the whole book, every chapter laid out in the reader's own code: each picture of the guide has its rows, fits the
# view and makes its sixel; PENDING = the guide's pictures not yet made, each a row of the plan: empty it as they come)
case_ "the handbook's pictures, chapter by chapter at 118x40 and 80x24: each fits its view and makes a sixel; none missing"
PENDING=""
want=$(grep -c '^<!-- fig:' "$REPO/docs/fedokawaii-guide.md"); want=$((want - $(wc -w <<<"$PENDING")))
for sz in 118x40 80x24; do
  out=$(KAWA_LEARN=$FIX python3 -B -I "$C/learn_figs.py" "$REPO" "$REPO/docs/figures" $sz 10x20 2>&1) && _ok || _no "$sz: $out"
  eq "$(tail -n 1 <<<"$out")" "figures $want" "$sz: the walk saw: $(tail -n 3 <<<"$out")"
done

done_

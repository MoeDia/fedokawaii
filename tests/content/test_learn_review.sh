#!/usr/bin/env bash
# tests/content/test_learn_review.sh — kawa-learn's review (sb03b, S234.4): Start opens on a due card while none was
# answered today (you type, Enter shows the answer, y/n keep it in the record), no count on screen, the lesson at
# the last card; the words from a lesson, the explain-it-back note (e) written once and never over his words. A
# standard-2 course from test_lessons.sh. (S234.4 removed the map, the week and rank, the badges and the progress
# pages: nothing of the record is shown, and their cases with them.)
. "$(dirname "$0")/lib.sh"
sandbox
export PATH=$REPO/bin:$PATH KAWA_TOOLKIT=$REPO
ST=$XDG_STATE_HOME/fedokawaii
L=$TMP/course
pty() { python3 -B -I "$C/learn_pty.py" "$@"; }
screens() { sed -n '/^--- screen/,$p'; }
. <(awk '/^one_(ask|run|std2)\(\)/{p=1} p{print} /^}/{p=0}' "$C/test_lessons.sh")
mkdir -p "$L" "$ST" "$HOME/notes"
one_ask panel 10; one_run first-print 15; one_std2; one_ask panel2 10
printf '1\tpanel\tfirst-print\n2\tpanel2\tstd-two\n' >"$L/days.tsv"
export KAWA_LEARN=$L
EDITOR=true; export EDITOR
yesterday=$(date -d yesterday +%F)

case_ "nothing is done, nothing due: Start is the lesson at once, no review"
s=$(pty 118x40 '\r' '!wait' 0.4 '!dump' | screens); lacks "$s" "review"; has "$s" "answer it"

case_ "a lesson done yesterday: its card is due; Start is the review; you type, Enter shows the answer; y writes right into the record; no count on screen"
for i in panel first-print panel2 std-two; do printf '%s\t%s\n' "$yesterday" $i; done >"$ST/days"
s=$(pty 118x40 '!dump' '\r' '!dump' x '\r' '!dump' y '!dump' | screens); has "$s" "review"; has "$s" "show the answer"; has "$s" "right"
lacks "$s" "1 of 5"; lacks "$s" "2 of 5"; lacks "$s" "due"; lacks "$s" "to see again"
has "$(cat "$ST/reviews")" "std-two#1	right"
case_ "a card answered today: Start is no longer the review but the lesson; a wrong one is written wrong"
s=$(pty 118x40 '\r' '!wait' 0.4 '!dump' | screens); lacks "$s" "show the answer"
rm "$ST/reviews"; pty 118x40 '\r' '\r' n >/dev/null; has "$(cat "$ST/reviews")" "std-two#1	wrong"

case_ "a day opens on its review (S19.0b): Start, with cards due and none answered today, is the review; at the last card the lesson follows at once (no results page); Esc is the Start screen, asking nothing; then Start is the lesson"
rm -f "$ST/reviews"; printf '%s\tpanel\n%s\tfirst-print\n%s\tstd-two\n' "$yesterday" "$yesterday" "$yesterday" >"$ST/days"
s=$(pty 118x40 '\r' '!dump' | screens); has "$s" "review"
s=$(pty 118x40 '\r' '\r' y '\r' y '\r' y '\r' y '\r' y '!wait' 0.5 '!dump' | screens); has "$s" "answer it"; lacks "$s" "right"; lacks "$s" "5 right"
eq "$(grep -c . "$ST/reviews")" 5 "five answers kept"
s=$(pty 118x40 '\r' '!wait' 0.5 '!dump' | screens); has "$s" "answer it"; lacks "$s" "review "$'\xf3\xbf\x80\x8e'
rm -f "$ST/reviews"; s=$(pty 118x40 '\r' '\x1b' '!dump' | screens); has "$s" "start"; has "$s" "day 2 of 2"; lacks "$s" "review"
rm -f "$ST/reviews"; for i in panel first-print panel2 std-two; do printf '%s\t%s\n' "$yesterday" $i; done >"$ST/days"

case_ "the review ends the day with nothing after it: the quiet line, then the Start screen"
rm -f "$ST/reviews"; for i in panel first-print panel2 std-two; do printf '%s\t%s\n' "$yesterday" $i; done >"$ST/days"
s=$(pty 118x40 '\r' '!dump' | screens); has "$s" "show the answer" "a card is due and none was answered today"
s=$(pty 118x40 '\r' '\r' y '\r' y '\r' y '\r' y '\r' y '!dump' | screens); has "$s" "the review is done"; lacks "$s" "right"
s=$(pty 118x40 '\r' '\r' y '\r' y '\r' y '\r' y '\r' y '!wait' 2 '!dump' | screens); has "$s" "day 2 of 2"; has "$s" "start"; lacks "$s" "the review is done"
rm -f "$ST/reviews"; for i in panel first-print panel2 std-two; do printf '%s\t%s\n' "$yesterday" $i; done >"$ST/days"

all() { KAWA_LEARN=$REPO/docs/lessons pty 118x40 "$@" | screens; }
last=$(tail -1 "$REPO/docs/lessons/days.tsv" | cut -f3)
today=$((40 + 1))
case_ "the words (S18.4): v from a lesson; every term of the course with its meaning and the day it is taught; a letter jumps; Esc goes back to the lesson"
rm -f "$ST/days" "$ST/reviews"
s=$(all '\r' '!wait' 0.4 v '!dump'); has "$s" "words"; has "$s" "inside a shell function, the first"; lacks "$s" "Traceback"
s=$(all '\r' '!wait' 0.4 v n '!dump'); has "$s" "normal mode"; has "$s" "Neovim's resting mode: each key is a command"; has "$s" " $(awk -F'\t' '$2 == "nvim-never-stuck" || $3 == "nvim-never-stuck" {print $1}' "$REPO/docs/lessons/days.tsv")"
lacks "$s" "day 41 of"; lacks "$s" "567"
s=$(all '\r' '!wait' 0.4 v '\x1b' '!dump'); lacks "$s" "words"; has "$s" "hint" "back on the lesson"
s=$(all '\r' '!wait' 0.4 v '\x1b' '\x1b' '!dump'); has "$s" "day 1 of"; has "$s" "start"

case_ "no word to be read is faint (design-system §1) on the review and the words"
faint=$(KAWA_LEARN=$REPO/docs/lessons python3 -B -I - "$REPO" <<'P'
import sys, importlib.machinery, importlib.util
repo = sys.argv[1]
sys.path.insert(0, repo + "/lib")
ld = importlib.machinery.SourceFileLoader("kl", repo + "/bin/kawa-learn")
spec = importlib.util.spec_from_loader("kl", ld); m = importlib.util.module_from_spec(spec); ld.exec_module(m)
app = m.App(m.Course())
for screen in m.ASIDES:
    app.screen, app.rv = screen, {"cards": [next(iter(app.course.deck))], "i": 0, "shown": True, "typed": ""}
    for runs in app.aside_lines(88)[2]:
        for t, ink in runs:
            if ink == m.FAINT and any(x.isalnum() for x in t):
                print(screen, repr(t))
P
)
eq "$faint" "" "faint words: $(head -3 <<<"$faint")"

case_ "the review's line you type on is every field's (the chevron in the words' vermilion at the rows' icon column, the one caret U+FF012 in the accent after what is typed, two columns from it whatever the wrap does: §7), its picture its own (the quiz's speech, not the seal of a day done)"
got=$(KAWA_LEARN=$REPO/docs/lessons python3 -B -I - "$REPO" <<'P'
import sys, importlib.machinery, importlib.util
repo = sys.argv[1]
sys.path.insert(0, repo + "/lib")
ld = importlib.machinery.SourceFileLoader("kl", repo + "/bin/kawa-learn")
spec = importlib.util.spec_from_loader("kl", ld); m = importlib.util.module_from_spec(spec); ld.exec_module(m)
app = m.App(m.Course()); app.screen = "review"
for shown in (False, True):
    app.rv = {"cards": [next(iter(app.course.deck))], "i": 0, "shown": shown, "typed": "logo"}
    icon, _, body = app.aside_lines(88)
    line = next(r for r in body if any(t == "logo" for t, _ in r))
    print(icon, line == [("\u00a0", ""), (app.icon("CHEVRON_RIGHT"), m.ACCENT_TEXT), ("\u00a0\u00a0", ""), ("logo", "")] + ([] if shown else [("\U000FF012", m.ACCENT)]))
P
)
eq "$got" $'SPEECH True\nSPEECH True'
case_ "the words: a term and its meaning on one row, 20 columns and the rest; a row of paper between two letters; a long term above its meaning; no count on its heading"
s=$(all '\r' '!wait' 0.4 v a '!dump'); has "$s" "absolute path       a path that starts with /"; has "$s" "argument "
s=$(all '\r' '!wait' 0.4 v e '!dump'); lacks "$s" "   day"; n=$(grep -cE '^ {15}[a-zA-Z$]' <<<"$s"); ((n >= 18)) && _ok || _no "fewer than 18 terms on 34 rows: $n"

case_ "the explain-it-back note: made for a lesson done, never over his words, none for one not done"
rm -f "$HOME/notes/"* "$ST/days"; pty 118x40 --arg panel2 '!wait' 0.3 G e >/dev/null; [[ ! -e $HOME/notes/explain-panel2.md ]] && _ok || _no "a note for a lesson not done"
for i in panel first-print panel2 std-two; do printf '%s\t%s\n' "$yesterday" $i; done >"$ST/days"; pty 118x40 --arg panel2 '!wait' 0.3 G e >/dev/null; has "$(cat "$HOME/notes/explain-panel2.md")" "- [ ] I wrote it"
echo mine >>"$HOME/notes/explain-panel2.md"; pty 118x40 --arg panel2 '!wait' 0.3 G e >/dev/null; has "$(cat "$HOME/notes/explain-panel2.md")" "mine"

case_ "every fourth lesson asks for it at its end once it is stamped (S20.5: e, its note), until the note is there"
rm -f "$HOME/notes/"*; printf '%s\tlogin-and-screen\n%s\tfirst-print\n%s\tsix-keys\n%s\tvariables\n' "$yesterday" "$yesterday" "$yesterday" "$yesterday" >"$ST/days"
s=$(all --arg variables '!wait' 0.4 G '!dump'); has "$s" "in your own words"
KAWA_LEARN=$REPO/docs/lessons pty 118x40 --arg variables '!wait' 0.4 G e >/dev/null; has "$(cat "$HOME/notes/explain-variables.md")" "## Checklist"
s=$(all --arg variables '!wait' 0.4 G '!dump'); lacks "$s" "in your own words"
s=$(all --arg six-keys '!wait' 0.4 G '!dump'); lacks "$s" "in your own words"

case_ "small windows: the review and the words resized to 9x5 and 40x12 puts nothing over the edge and falls over nowhere"
for k in 'r' 'v'; do
  o=$(pty 118x40 '\r' '!wait' 0.3 $([[ $k == v ]] && echo v) =9x5 '!wait' '0.1' =40x12 '!wait' '0.1' '\r' y '\x1b' 2>&1 >/dev/null); eq "$?" 0 "$k"; eq "$o" "" "$k: $(head -c 200 <<<"$o")"
done
done_

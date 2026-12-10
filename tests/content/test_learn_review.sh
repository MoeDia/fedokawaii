#!/usr/bin/env bash
# tests/content/test_learn_review.sh — kawa-learn's review screen (sb03b): r on the day shows a due card, Enter
# the answer (you type first), y/n keep it in the record; the concept map (m), the week and the rank (a), the quiet line of the
# day, the explain-it-back note (e) written once and never over his words. A standard-2 course from test_lessons.sh.
. "$(dirname "$0")/lib.sh"
sandbox
export PATH=$REPO/bin:$PATH KAWA_TOOLKIT=$REPO
ST=$XDG_STATE_HOME/fedokawaii
L=$TMP/course
pty() { rm -f "$ST/learn.screen"; python3 -B -I "$C/learn_pty.py" "$@"; }
screens() { sed -n '/^--- screen/,$p'; }
. <(awk '/^one_(ask|run|std2)\(\)/{p=1} p{print} /^}/{p=0}' "$C/test_lessons.sh")
mkdir -p "$L" "$ST" "$HOME/notes"
one_ask panel 10; one_run first-print 15; one_std2; one_ask panel2 10
printf '1\tpanel\tfirst-print\n2\tpanel2\tstd-two\n' >"$L/days.tsv"
export KAWA_LEARN=$L
EDITOR=true; export EDITOR
yesterday=$(date -d yesterday +%F)

case_ "nothing is done: the review says nothing is due, the day's line says so"
s=$(pty 118x40 '!dump' r '!dump' | screens); has "$s" "nothing due"; has "$s" "nothing is due"

case_ "a lesson done yesterday: its card is due; you type, Enter shows the answer; y writes right into the record"
for i in panel first-print panel2 std-two; do printf '%s\t%s\n' "$yesterday" $i; done >"$ST/days"
s=$(pty 118x40 '!dump' r '!dump' x '\r' '!dump' y '!dump' | screens); has "$s" "due"; has "$s" "1 of 5"; has "$s" "show the answer"; has "$s" "right"; has "$s" "2 of 5"
has "$(cat "$ST/reviews")" "std-two#1	right"
case_ "a card answered today waits: three are left; a wrong one is written wrong"
s=$(pty 118x40 r '!dump' | screens); has "$s" "1 of 4"
rm "$ST/reviews"; pty 118x40 r '\r' n >/dev/null; has "$(cat "$ST/reviews")" "std-two#1	wrong"

case_ "a day opens on its review (S19.0b): start, with cards due and none answered today, is the review; at its end Enter is the lesson, Esc the room; then start is the lesson"
rm -f "$ST/reviews"; printf '%s\tpanel\n%s\tfirst-print\n%s\tstd-two\n' "$yesterday" "$yesterday" "$yesterday" >"$ST/days"
s=$(pty 118x40 s '!dump' | screens); has "$s" "1 of 5"
s=$(pty 118x40 s '\r' y '\r' y '\r' y '\r' y '\r' y '!dump' '\r' '!wait' 0.5 '!dump' | screens); has "$s" "5 right, 0 to see"; has "$s" "next: "; has "$s" "day 2"; lacks "$(tail -38 <<<"$s")" "5 right"
s=$(pty 118x40 s '!wait' 0.5 '!dump' | screens); has "$s" "day 2"; lacks "$s" "review "$'\xf3\xbf\x80\x8e'
rm -f "$ST/reviews"; s=$(pty 118x40 s '\x1b' '!dump' | screens); has "$s" "start"; has "$s" "lessons"
rm -f "$ST/reviews"; for i in panel first-print panel2 std-two; do printf '%s\t%s\n' "$yesterday" $i; done >"$ST/days"

case_ "the map lists every lesson with its state; the week page names the rank and the science"
s=$(pty 118x40 m '!dump' | screens); has "$s" "concept map"; has "$s" "practising"; has "$s" "done"
s=$(pty 118x40 w '!dump' | screens); has "$s" "this week"; has "$s" "yellow belt"; has "$s" "Cepeda"
case_ "why it works: each study it cites has its link, whole on its line (S20.8)"
for d in 10.1207/s1532690xci0201_3 10.1111/j.1467-9280.2006.01693.x 10.1037/0033-2909.132.3.354 10.1017/9781316941355; do has "$s" "doi.org/$d" "no link: $d"; done
case_ "S90.4: the week as seven framed days, today's stamped; the belts' ladder; the badges and the next; the room's today card"
has "$s" " of 7 days"; has "$s" "┌───┬───┬───┬───┬───┬───┬───┐"; has "$s" "to the orange belt"; has "$s" "next"
s=$(pty 118x40 '!dump' | screens); has "$s" "today"; has "$s" "┌──────"

case_ "cm1: the map lists a lesson's boxed terms under it, each with its own mark and state"
for i in panel first-print panel2 std-two; do printf '%s\t%s\n' "$yesterday" $i; done >"$ST/days"; rm -f "$ST/reviews"
s=$(pty 118x40 m '!dump' | screens); has "$s" "a list keeps its order"; has "$s" "  list"
for d in 9 5 2; do printf '%s\tstd-two#t1\tright\n' "$(date -d "-$d days" +%F)"; done >"$ST/reviews"
s=$(pty 118x40 m '!dump' | screens); has "$s" "learned"
case_ "the map and the words scroll: the whole course, its last lesson on End; the map opens with today's pair in sight"
all() { KAWA_LEARN=$REPO/docs/lessons pty 118x40 "$@" | screens; }
last=$(tail -1 "$REPO/docs/lessons/days.tsv" | cut -f3); t=$(sed -n 's/^title: //p' "$REPO/docs/lessons/$last.md")
s=$(all m '!dump'); lacks "$s" "$t"; has "$s" "day 2"; lacks "$s" " new"; s=$(all m G '!dump'); has "$s" "$t"; s=$(all m G g '!dump'); has "$s" "Logging in, and what the screen shows"; lacks "$s" "$t"
done_to=40; today=$((done_to + 1))
awk -F'\t' -v y="$yesterday" -v n="$done_to" '!/^#/ && $1 <= n {if ($2 != "-") print y "\t" $2; print y "\t" $3}' "$REPO/docs/lessons/days.tsv" >"$ST/days"
t41=$(sed -n 's/^title: //p' "$REPO/docs/lessons/$(awk -F'\t' -v t="$today" '$1 == t {print $3}' "$REPO/docs/lessons/days.tsv").md"); s=$(all m '!dump'); has "$s" "$t41" "the map opens away from today"

case_ "the words (S18.4): v from the room, the day and a lesson; every term of the course with its meaning and the day it is taught; a letter jumps; Esc goes back"
n=$(python3 -B -c 'import sys; sys.path.insert(0, sys.argv[1] + "/lib"); import lessons; print(len(lessons.load(sys.argv[1] + "/docs/lessons")["glossary"]))' "$REPO")
s=$(all v '!dump'); has "$s" "words"; has "$s" "$n"; has "$s" "inside a shell function, the first"
s=$(all v n '!dump'); has "$s" "normal mode"; has "$s" "Neovim's resting mode: each key is a command"; has "$s" " $(awk -F'\t' '$2 == "nvim-never-stuck" || $3 == "nvim-never-stuck" {print $1}' "$REPO/docs/lessons/days.tsv")"
s=$(all l v '!dump' '\x1b' '!dump'); has "$s" "inside a shell function, the first"; has "$s" "day $today of"
s=$(all l '\r' v '!dump' '\x1b' '!dump'); has "$s" "inside a shell function, the first"; has "$s" "$(sed -n 's/^title: //p' "$REPO/docs/lessons/$(awk -F'\t' -v t="$today" '$1 == t {print ($2 == "-" ? $3 : $2)}' "$REPO/docs/lessons/days.tsv").md")"

case_ "no word to be read is faint (design-system §1) on the room's pages: the words, the map, the week, the badges, the progress"
faint=$(KAWA_LEARN=$REPO/docs/lessons python3 -B -I - "$REPO" <<'P'
import sys, importlib.machinery, importlib.util
repo = sys.argv[1]
sys.path.insert(0, repo + "/lib")
ld = importlib.machinery.SourceFileLoader("kl", repo + "/bin/kawa-learn")
spec = importlib.util.spec_from_loader("kl", ld); m = importlib.util.module_from_spec(spec); ld.exec_module(m)
app = m.App(m.Course())
for screen in m.ASIDES:
    app.screen, app.rv = screen, {"cards": [], "i": 0, "shown": False, "typed": "", "right": 0, "wrong": 0}
    for runs in app.aside_lines(88)[3]:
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
    app.rv = {"cards": [next(iter(app.course.deck))], "i": 0, "shown": shown, "typed": "logo", "right": 0, "wrong": 0}
    icon, _, _, body = app.aside_lines(88)
    line = next(r for r in body if any(t == "logo" for t, _ in r))
    print(icon, line == [("\u00a0", ""), (app.icon("CHEVRON_RIGHT"), m.ACCENT_TEXT), ("\u00a0\u00a0", ""), ("logo", "")] + ([] if shown else [("\U000FF012", m.ACCENT)]))
P
)
eq "$got" $'SPEECH True\nSPEECH True'
case_ "the words: a term and its meaning on one row, 20 columns and the rest; a row of paper between two letters; a long term above its meaning"
s=$(all v a '!dump'); has "$s" "absolute path       a path that starts with /"; has "$s" "argument "
s=$(all v e '!dump'); has "$s" "   day"; n=$(grep -cE '^ {15}[a-zA-Z$]' <<<"$s"); ((n >= 18)) && _ok || _no "fewer than 18 terms on 34 rows: $n"

case_ "the explain-it-back note: made for a lesson done, never over his words, none for one not done"
rm -f "$HOME/notes/"* "$ST/days"; pty 118x40 l e >/dev/null; [[ ! -e $HOME/notes/explain-panel2.md ]] && _ok || _no "a note for a lesson not done"
for i in panel first-print panel2 std-two; do printf '%s\t%s\n' "$yesterday" $i; done >"$ST/days"; pty 118x40 l e >/dev/null; has "$(cat "$HOME/notes/explain-panel2.md")" "- [ ] I wrote it"
echo mine >>"$HOME/notes/explain-panel2.md"; pty 118x40 l e >/dev/null; has "$(cat "$HOME/notes/explain-panel2.md")" "mine"

case_ "every fourth lesson asks for it at its end once it is stamped (S20.5: e, its note), until the note is there"
rm -f "$HOME/notes/"*; printf '%s\tlogin-and-screen\n%s\tfirst-print\n%s\tsix-keys\n%s\tvariables\n' "$yesterday" "$yesterday" "$yesterday" "$yesterday" >"$ST/days"
s=$(all l h j '\r' G '!dump'); has "$s" "in your own words"
KAWA_LEARN=$REPO/docs/lessons pty 118x40 l h j '\r' G e >/dev/null; has "$(cat "$HOME/notes/explain-variables.md")" "## Checklist"
s=$(all l h j '\r' G '!dump'); lacks "$s" "in your own words"
s=$(all l h '\r' G '!dump'); has "$s" "next"; lacks "$s" "in your own words"

case_ "small windows: every screen resized to 9x5 and 40x12 puts nothing over the edge and falls over nowhere"
for k in r m w v; do
  o=$(pty 118x40 $k =9x5 '!wait' '0.1' =40x12 '!wait' '0.1' '\r' y '\x1b' 2>&1 >/dev/null); eq "$?" 0 "$k"; eq "$o" "" "$k: $(head -c 200 <<<"$o")"
done
done_

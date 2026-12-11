#!/usr/bin/env bash
# tests/content/test_typing.sh — kawa-typing (Super+U, learning → typing). The course's table against its document,
# then the program itself in a pseudo-terminal of its own (typing_cases.py, typing_pty.py): a scripted typist at known
# speeds, accuracy exactly as injected, rollover, resume after a kill, damaged state, every size.
. "$(dirname "$0")/lib.sh"
sandbox
KW=$REPO/configs/home/.local/lib/fedokawaii/kawatype
DOC=$REPO/docs/learn/typing/curriculum.md

case_ "the options: help, the table, a wrong one, no terminal, a file that is not there or holds nothing"
rc 0 kawa-typing --help
has "$(kawa-typing --help)" "kawa-typing FILE"
rc 2 kawa-typing --nonsense
rc 2 kawa-typing --seed
out=$(kawa-typing 2>&1 </dev/null); eq "$?" 1; has "$out" "terminal"
out=$(TERM=foot tty_run 80 kawa-typing "$TMP/nothing" 2>&1); has "$out" "No such file"
printf '\n\n  \n' >"$TMP/empty"; out=$(TERM=foot tty_run 80 kawa-typing "$TMP/empty" 2>&1); has "$out" "nothing in it to type"
out=$(TERM=linux tty_run 80 kawa-typing 2>&1); has "$out" "foot"

case_ "S234.4: no --status (it told the lesson and the last test's speed: nothing of that is shown any more); the Start screen is what the bare command opens"
rc 2 kawa-typing --status
has "$(kawa-typing --help)" "the Start screen"

case_ "the course: as many lessons as its document says, stage by stage"
table=$(kawa-typing --course)
total=$(grep -oE '\*\*[0-9]+\*\*' "$DOC" | tr -d '*' | head -n1)
eq "$(wc -l <<<"$table")" "$total" "the lessons against curriculum.md's total"
while IFS=$'\t' read -r name count; do
  eq "$(grep -cE "^ *[0-9]+  $name {2,}[a-z]" <<<"$table")" "$count" "stage $name: curriculum.md says $count"
done < <(sed -n '/^## The stages/,/^## A key/p' "$DOC" | sed -En 's/^\| [0-9]+ \| ([^|]+) \|.*\| ([0-9]+) \| [^|]+ \| [^|]+ \|$/\1\t\2/p')

case_ "the course: a lesson's goal is never under its minimum; a meet has none; every id once"
python3 -IB - "$REPO/configs/home/.local/lib/fedokawaii" <<'PY' >"$TMP/course.out" 2>&1
import random, sys
sys.path.insert(0, sys.argv[1])
from kawatype import course
ids = [l.id for l in course.LESSONS]
assert len(ids) == len(set(ids)), 'a lesson id twice'
for l in course.LESSONS:
    assert l.low <= l.goal, l.id
    assert (l.kind == 'meet') == (l.goal == 0), l.id
    for s in range(6):
        t = course.text_for(l, random.Random(s))
        assert len(t) >= 8, l.id
        assert t.isascii(), l.id
        if l.stage < 8:          # (nothing before it is met)
            assert set(t) <= set(l.known) | {' '}, (l.id, set(t) - set(l.known))
        if l.kind in ('drill', 'words', 'mix') and any(not c.isalpha() for c in l.keys):
            assert set(t) & {c for c in l.keys if not c.isalpha()}, ('its mark is missing', l.id)
print('fine')
PY
eq "$(cat "$TMP/course.out")" "fine"

case_ "S234.4: T on the Start screen is the course's planned days: its lessons at the pace halfway from their minimum to their goal (a meet 5 wpm, a check its minute), over the 17 minutes of a 20-minute day the lessons have (the warm-up and the test take the rest)"
python3 -IB - "$REPO/configs/home/.local/lib/fedokawaii" <<'PY' >"$TMP/t.out" 2>&1
import math, sys
sys.path.insert(0, sys.argv[1])
from kawatype import course
m = sum(l.limit / 60 if l.limit else l.size / 5 / ((l.low + l.goal) / 2 if l.goal else 5) for l in course.LESSONS)
assert course.PLANNED_DAYS == math.ceil(m / 17), (course.PLANNED_DAYS, m)
print(course.PLANNED_DAYS if 10 <= course.PLANNED_DAYS <= 60 else 'a day count that cannot be right')
PY
eq "$(cat "$TMP/t.out")" "24"

case_ "the inks: as the palette has them (tools/wada-palette.py), nothing written by hand"
python3 -IB - "$REPO" <<'PY' >"$TMP/inks.out" 2>&1
import importlib.util, sys
repo = sys.argv[1]
spec = importlib.util.spec_from_file_location('w', repo + '/tools/wada-palette.py')
m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
P = m.palette()[0]
for line in open(repo + '/configs/home/.local/lib/fedokawaii/kawatype/inks.txt'):
    if line.startswith('#'): continue
    t, d, l = line.split()
    if t == 'paper_ink':
        assert (d, l) == (P['dark']['lo'], P['light']['strong']), t
    elif t == 'paper_mark':   # (the little finger's: Wada's, the fourth paper of the prompt's combination)
        assert d == l == m.w('Grenadine Pink'), t
    elif t.startswith('dash_'):   # (the board's dashes: dark the paper, light toward 3 : 1; their own case, G3-02)
        assert d == (m.w('Grenadine Pink') if t == 'dash_mark' else P['dark']['gold' if t == 'dash_thumb' else 'paper_' + t[5:]]), t
    else:
        assert (d, l) == (P['dark'][t], P['light'][t]), t
print('fine')
PY
eq "$(cat "$TMP/inks.out")" "fine"

case_ "the art as its tool makes it: inks, Sumi UI's letters (tools/build-typing-inks.py)"
mkdir -p "$TMP/art"
if python3 -IB "$REPO/tools/build-typing-inks.py" --out "$TMP/art" 2>/dev/null; then
  for f in inks.txt glyphs.txt; do cmp -s "$TMP/art/$f" "$KW/$f" && _ok || _no "$f differs: run tools/build-typing-inks.py"; done
else skip "no Pillow here"; fi

case_ "the terminal's colours it names are the ones screen.sh names"
grep -q 'ACCENT, ON_ACCENT, EDGE, EDGE2, ACCENT_TEXT, MUTED, FAINT, STRONG, SELECT, ON_SELECT = 16, 17, 18, 19, 20, 21, 22, 23, 24, 25' "$KW/app.py" && _ok || _no "app.py's numbers moved"
for pair in ACCENT_TEXT:20 ACCENT:16 MUTED:21 FAINT:22 STRONG:23 STITCH:19; do
  has "$(cat "$REPO/configs/home/.config/fedokawaii/screen.sh")" "INK_${pair%:*}=\$'\\e[38;5;${pair#*:}m'"
done

case_ "S234.4 the Start screen: the whole window is two lines and a blank between, on the 10 × 20 cell grid, the key centred and the line on its axis (the nearest cell): day N of T (the words muted, the numbers strong), then the one keycap for enter, three spaces, start (muted); nothing else; N counts the days practised, today included, never past T"
mkdir -p "$TMP/s1c/fedokawaii"; cp "$REPO/configs/home/.config/fedokawaii/keytile.tsv" "$TMP/s1c/fedokawaii/"
out=$(XDG_STATE_HOME=$TMP/s1s XDG_CONFIG_HOME=$TMP/s1c python3 -I - "$KW/.." "$TMP/s1x" <<'PY'
import re, sys, time; sys.path.insert(0, sys.argv[1])
from kawatype import app as A, course
class T:
    def __init__(self): self.out = []
    def write(self, b): self.out.append(b)
def shown(cols, rows):
    a = A.App(T(), {}); a.size = (cols, rows, 10, 20)
    s = A.Start(a); s.layout(); a.t.out.clear(); s.draw()
    text = ''.join(a.t.out)
    parts = re.findall(r'\x1b\[(\d+);(\d+)H((?:\x1b\[[0-9;]*m|[^\x1b])*)', text)
    return [(int(r), int(c), re.sub(r'\x1b\[[0-9;]*m', '', t), re.findall(r'38;5;(\d+)m', t)) for r, c, t in parts], s
for cols, rows in ((81, 39), (60, 21), (80, 24)):
    got, s = shown(cols, rows)
    x, y = (cols - 15) // 2, (rows - 3) // 2
    key = '\U000FF001' + ''.join(chr(0xFF000 + ord(c)) for c in 'enter') + '\U000FF002'
    line = 'day 1 of ' + str(course.PLANNED_DAYS)
    x1 = x + round((15.5 - len(line)) / 2)      # (the key's ink a quarter cell right of its cells' middle: the line's nearest)
    print(cols, rows, [(r, c, t) for r, c, t, _ in got] == [(y + 1, x1 + 1, line), (y + 3, x + 1, key + '   start')],
          got[0][3] == ['21', '23', '21', '23'] and set(got[1][3]) == {'21'})
st = A.store.Store(sys.argv[2])
for ago in (3, 5, 9):
    st.progress['days'].append(time.strftime('%Y-%m-%d', time.localtime(time.time() - ago * 86400)))
print(A.day_of(st), end=' ')            # (three days before, today not yet practised: today is the fourth)
st.mark_day(); print(A.day_of(st), end=' ')       # (today practised: still the fourth)
st.progress['days'] += [f'2020-01-{d:02d}' for d in range(1, 31)] * 3
print(A.day_of(st) == course.PLANNED_DAYS)       # (never past T)
PY
)
eq "$out" "$(printf '%s\n' '81 39 True True' '60 21 True True' '80 24 True True' '4 4 True')"
case_ "S234.4: the Start screen's Enter and a click on its key begin; Esc leaves; nothing else does (tests/content/typing_cases.py case_start_screen plays it in a terminal)"
case_ "the finger line (S91, S92): f lights the left index, F it and the right little (its shift), space a thumb; untyped text 7:1; the one keycap over the finger when he hesitates"
python3 -IB - "$REPO/configs/home/.local/lib/fedokawaii" "$TMP/fl" <<'PY2' >"$TMP/fl.out" 2>&1
import sys
sys.path.insert(0, sys.argv[1])
from kawatype import art, canvas, keys, store
def lit(c):
    return sorted(f for _, f in keys.needs(c))
assert lit('f') == [3] and lit('F') == [3, 9] and lit(' ') == [5], (lit('f'), lit('F'))
for dark in (True, False):
    fi = art.Fingers(dark)
    fi.lit, fi.cap = dict(keys.needs('f')), True
    pic = canvas.Picture(art.KEY_W * 2, fi.h * 2, (8, 18))
    fi.paint(pic, 2)
    y = (art.CAP_H + art.STRIP_AIR + art.DOT_Y[3] + 1) * 2
    x = art.DOT_X[3] * 2
    assert pic.rows[y][x - 1] == art.INK['accent'], 'the index dot not lit'
    assert pic.rows[y][art.DOT_X[6] * 2 - 1] == 0, 'a finger at rest filled'
    assert any(pic.rows[0][art.DOT_X[3] * 2 - 4:art.DOT_X[3] * 2 + 4]), 'no key-cap over the finger'
    # (the one keycap, §7 Keys: no fill, its frame, lip and letter muted, its corners left out)
    cap = {v for r in pic.rows[:art.CAP_H * 2] for v in r} - {0}
    assert cap == {art.INK['muted']}, ('the key-cap not the one keycap', cap)
    top = [x for x, v in enumerate(pic.rows[0]) if v]
    assert pic.rows[2][top[0] - 2] == art.INK['muted'] and not pic.rows[0][top[0] - 2], 'its corner not left out'
st = store.Store(sys.argv[2])
st.mark_day()
st.save()
assert store.Store(sys.argv[2]).progress['days'] == [st.today()], 'the day practised not kept'
print('fine')
PY2
eq "$(cat "$TMP/fl.out")" "fine"

case_ "no kanji, no \"…\", no capitals in what it says (docs/design-system.md §2, §13)"
lacks "$(/usr/bin/grep -nP '[\x{3040}-\x{30ff}\x{4e00}-\x{9fff}…]' "$KW"/*.py)" ":" "kanji or an ellipsis in the code"

# the program itself: each line of typing_cases.py's a check here
while IFS= read -r line; do
  case $line in
    ok\ *) case_ "${line#ok }"; _ok ;;
    FAIL\ *) case_ "${line#FAIL }"; _no "${line#FAIL }" ;;
    [0-9]*\ failed) ;;
    *) case_ "typing_cases.py"; _no "$line" ;;
  esac
done < <(python3 -IB "$C/typing_cases.py" 2>&1)

done_

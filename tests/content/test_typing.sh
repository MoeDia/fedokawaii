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

case_ "--status, for Super+U's pane: where you are, in a line or two"
mkdir -p "$XDG_STATE_HOME/fedokawaii/typing"
echo '{"lessons":{"home.fj.meet":{"seals":0,"best":0,"tries":1},"home.fj.drill":{"seals":3,"best":20,"tries":1}}}' >"$XDG_STATE_HOME/fedokawaii/typing/progress.json"
echo '{"d":1793800000,"l":"free.test","k":"test","w":41.2,"r":43,"a":98.1,"s":60}' >"$XDG_STATE_HOME/fedokawaii/typing/history.jsonl"
eq "$(kawa-typing --status)" $'lesson 3 of '"$(kawa-typing --course | wc -l)"$'\nlast test 41 wpm, 98 %'
rm -rf "$XDG_STATE_HOME/fedokawaii"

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

case_ "the plan's words fit the column under them whole (the keyboard at 2×, 61 columns at JetBrains Mono 16's 10 px): no sentence cut short (B3 F17)"
python3 -IB - "$REPO/configs/home/.local/lib/fedokawaii" <<'PY' >"$TMP/plan.out" 2>&1
import math, sys
sys.path.insert(0, sys.argv[1])
from kawatype import app, art
room = math.ceil(art.KEY_W * 2 / 10)
print([w for w in app.PLAN_WORDS.values() if app.width(w) > room] or 'fine')
PY
eq "$(cat "$TMP/plan.out")" "fine"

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

case_ "B4 G3-02: the board's finger dashes are marks, 3:1 on the ground in both moods (dark its paper; light the paper toward a deep Wada ink of its own hue), the lit key's face the paper itself (art.Keyboard)"
python3 -IB - "$REPO" <<'PY' >"$TMP/dash.out" 2>&1
import importlib.util, sys
repo = sys.argv[1]
sys.path.insert(0, repo + '/configs/home/.local/lib/fedokawaii')
from kawatype import art, canvas, keys
spec = importlib.util.spec_from_file_location('w', repo + '/tools/wada-palette.py')
m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
hexes = {}
for line in open(repo + '/configs/home/.local/lib/fedokawaii/kawatype/inks.txt'):
    if not line.startswith('#'):
        t, d, l = line.split(); hexes[art.INK[t]] = (t, d, l)
bad = []
for dark in (True, False):
    ground = hexes[art.INK['ground']][1 if dark else 2]
    fi = art.Fingers(dark, True)
    fi.lit, fi.heat = {}, {}
    pic = canvas.Picture(art.KEY_W, fi.h, (8, 18))
    fi.paint(pic, 1)
    for name in keys.PLACE:
        left, r, w = keys.box(name)
        face_w = w if left + w == art.KEY_W else w - 1
        ink = pic.rows[r * 20 + 16][left + face_w // 2]
        t, d, l = hexes[ink]
        c = m.contrast(d if dark else l, ground)
        if c < 3:
            bad.append(f"{'dark' if dark else 'light'} {name} {t} {c:.2f}")
print(bad or 'fine')
PY
eq "$(cat "$TMP/dash.out")" "fine"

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

case_ "B4 G3-03 (S91.1a \"no big drawn keyboard\", S92.4 the faint board off until asked): the course's lists keep the finger line at its place, alive, and draw the board over it only once Ctrl+B asked for it; the result keeps the board (what slipped is shown on it)"
out=$(XDG_STATE_HOME=$TMP/b4s XDG_CONFIG_HOME=$TMP/b4c python3 -I - "$KW/.." <<'PY'
import sys; sys.path.insert(0, sys.argv[1])
from kawatype import app as A, art
class T:
    def write(self, *a): pass
a = A.App(T(), {}); a.size = (192, 53, 10, 20)
for board in (False, True):
    a.store.progress['board'] = board
    h = A.Home(a, 'course'); h.layout(); h.fingers.lit, h.fingers.heat = {}, {}; h.fingers.paint(h.pic, h.place.scale)
    k = h.place.scale
    top = sum(any(r) for r in h.pic.rows[:art.KEY_H * k])          # (the board's rows: ink on them)
    dots = sum(any(r) for r in h.pic.rows[art.KEY_H * k:])         # (the finger line's)
    print(board, h.fingers.board, top > 0, dots > 0)
PY
)
eq "$out" "$(printf '%s\n' 'False False False True' 'True True True True')"
has "$(sed -n '/^class Result/,/^def \|^class [A-Z]/p' "$KW/app.py")" "self.fingers.board = True" "the result: the board, what slipped on it"
case_ "B4 G3-07 (§7 Cursor: the words text_on_select, every other ink its own): the cursor's row of a list: its name and picture 25, its value in its own inks (a meter, a count), all on the tint"
out=$(XDG_STATE_HOME=$TMP/g7s XDG_CONFIG_HOME=$TMP/g7c python3 -I - "$KW/.." <<'PY'
import re, sys; sys.path.insert(0, sys.argv[1])
from kawatype import app as A
class T:
    def write(self, *a): pass
a = A.App(T(), {}); a.size = (192, 53, 10, 20)
h = A.Home(a, 'course'); h.layout()
got = []
h.at = lambda row, x, s: got.append(s)
for i in range(len(h.rows)):
    got.clear(); h.cursor = i; h.draw_row(i)
    fg = bg = None; runs = []
    for m in re.finditer(r'\x1b\[([0-9;]*)m|([^\x1b]+)', got[0]):
        if m[1] is not None:
            p = [int(v or 0) for v in m[1].split(';')]
            if p == [0]: fg = bg = None
            elif p[:2] == [38, 5]: fg = p[2]
            elif p[:2] == [48, 5]: bg = p[2]
        else:
            runs += [(t, fg, bg) for t in re.split(r' {2,}', m[2].strip()) if t]
    edge = runs[0] == ('\U000FF011', 16, 24)
    runs = runs[1:]
    r = h.rows[i]
    name = [f for t, f, b in runs if r.name.startswith(t)]
    icon = [f for t, f, b in runs if t == r.icon.strip()]
    other25 = [t for t, f, b in runs if f == 25 and not r.name.startswith(t) and t != r.icon.strip()]
    nobg = [t for t, f, b in runs if b != 24]
    print(i, edge, name[:1] == [25], icon[:1] == [25], other25 or 'none', nobg or 'tinted')
PY
)
lacks "$out" "False" "no pointer (U+FF011) in the accent first, or a name or its picture not 25"
eq "$(grep -cv ' none tinted$' <<<"$out")" "0" "an ink other than the name's at 25, or a run off the tint: $out"
case_ "the finger line (S91, S92): f lights the left index, F it and the right little (its shift), space a thumb; untyped text 4.5:1; the board off until asked, then kept"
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
    y = (fi.top_h + art.STRIP_AIR + art.DOT_Y[3] + 1) * 2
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
assert st.progress['board'] is False
st.progress['board'] = True
st.save()
assert store.Store(sys.argv[2]).progress['board'] is True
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

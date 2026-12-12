#!/usr/bin/env bash
# tests/content/test_lesson_page.sh — lp1: the page of a standard-2 lesson holds every section of
# docs/lesson-standard.md in its order (remember, example, idea, exercise, check, behind, mistakes, quiz, next);
# a standard-1 lesson's page stays idea, exercise, check.
. "$(dirname "$0")/lib.sh"
sandbox
export PATH=$REPO/bin:$PATH KAWA_TOOLKIT=$REPO KAWA_LEARN=$REPO/docs/lessons
page() { python3 -B -I - "$REPO" "$1" <<'P'
import sys, importlib.machinery, importlib.util
repo, lid = sys.argv[1:3]
sys.path.insert(0, repo + "/lib")
ld = importlib.machinery.SourceFileLoader("kl", repo + "/bin/kawa-learn")
spec = importlib.util.spec_from_loader("kl", ld); m = importlib.util.module_from_spec(spec); ld.exec_module(m)
import lessons
le = lessons.load(repo + "/docs/lessons")["lessons"][lid]
sys.stdout.write(m.page_text(le))
P
}
case_ "a standard-2 lesson's page: the sections in the standard's order"
s=$(page bash-exit-codes 2>&1)
prev=0; for h in remember example idea exercise check 'behind the scenes' mistakes quiz next; do
  n=$(grep -n "^## $h\$" <<<"$s" | head -1 | cut -d: -f1)
  [[ $n && $n -gt $prev ]] && { _ok; prev=$n; } || _no "## $h missing or out of order (line '${n:-none}')"
done
case_ "every lesson of the course and of wip: its page has each section in the order, none empty; the last layer its hints and answer"
out=$(python3 -B -I - "$REPO" <<'P'
import sys, os, re, importlib.machinery, importlib.util
repo = sys.argv[1]
sys.path.insert(0, repo + "/lib")
ld = importlib.machinery.SourceFileLoader("kl", repo + "/bin/kawa-learn")
spec = importlib.util.spec_from_loader("kl", ld); m = importlib.util.module_from_spec(spec); ld.exec_module(m)
import lessons
order = ["remember", "example", "idea", "exercise", "check", "behind the scenes", "mistakes", "quiz", "next"]
n = bad = 0
for d in ("docs/lessons", "docs/lessons/wip"):
    for f in sorted(os.listdir(f"{repo}/{d}") if os.path.isdir(f"{repo}/{d}") else []):
        if not f.endswith(".md"): continue
        p = f"{repo}/{d}/{f}"; text = open(p, encoding="utf-8").read()
        if "\nstandard: 2" not in text: continue
        le = lessons.parse(text, p); n += 1
        want = [h for h in order if h != "remember" or le["remember"]]
        parts = re.split(r"(?m)^## (%s)$" % "|".join(order), m.page_text(le)); got = [h for h in parts[1::2] if h in order]
        if got != want: bad += 1; print(f, got)
        for h, b in zip(parts[1::2], parts[2::2]):
            if not b.strip(): bad += 1; print(f, h, "empty")
        full = m.page_text(le, m.layers(le))
        if "## answer" not in full: bad += 1; print(f, "no answer in the last layer")
        hints = [m.page_text(le, k) for k in range(m.layers(le) + 1)]
        if m.layers(le) < 3 or len(set(hints)) != len(hints): bad += 1; print(f, "its layers are not two hints and the answer, each its own")
print(n, "lessons", bad, "bad")
P
)
[[ ${out##*$'\n'} =~ ^(1[2-9]|2[0-9])[0-9]\ lessons\ 0\ bad$ ]] && _ok || _no "$out"
case_ "the quiz questions are on the page, their answers are not"
q=$(awk '/^## quiz/{p=1;next} /^## /{p=0} p' "$REPO/docs/lessons/bash-exit-codes.md" | grep '^q: ' | head -1)
tail=$(awk '/^## quiz/{p=1;next} /^## /{p=0} p' <<<"$s" | grep -v '^$')
eq "$(wc -l <<<"$tail")" "3" "the quiz section is not three numbered questions: $tail"
[[ $tail != *"a: "* ]] && _ok || _no "an answer line on the page"
# (the picture: a sixel of the steps shown so far; Space the next step while it is wholly in sight, never by
# itself; Backspace a step back; after the last Space moves the page; no cell size: its words in its place)
L=bash-exit-codes
run() { LEARN_PTY_CELL=${CELL:-10x20} python3 -B "$C/learn_pty.py" "$@"; }
state() { rm -rf "$XDG_STATE_HOME"; }
# (the page is put where the picture is wholly in sight: from the top, j until a sixel comes)
seen=$(state; run 100x40 --arg "$L" '!wait' 0.6 '!walk' j 70 '!wait' 0.6 '!sixels' '!dump')
case_ "the picture is drawn as a sixel, its first step alone; the footer says the key (S234.4: no count of steps on it, the pips under the picture are the level)"
# (the keys' tiles by keytile.py itself: each sign dropped or raised with its tile, S246.2)
caps=$(python3 -B - "$REPO" <<'P'
import importlib.util, sys
spec = importlib.util.spec_from_file_location("keytile", sys.argv[1] + "/configs/home/.local/lib/fedokawaii/keytile.py")
kt = importlib.util.module_from_spec(spec); spec.loader.exec_module(kt)
table = kt.load(sys.argv[1] + "/configs/home/.config/fedokawaii/keytile.tsv")
print("".join(kt.tile([ord(c) for c in k], table) for k in ("space", "bksp")))
P
)
has "$seen" "sixel "; has "$seen" "$caps step"; lacks "$seen" "of 3"; lacks "$seen" "<svg"; lacks "$seen" "data-step"
case_ "nothing moves by itself: a second later no new sixel"
s=$(state; run 100x40 --arg "$L" '!wait' 0.6 '!walk' j 70 '!wait' 0.6 '!sixels' '!wait' 1 '!dump' '!sixels')
eq "$(grep -c '^sixel' <<<"${s##*--- cursor}")" 0 "a sixel by itself"
case_ "Space: the next step, the page still; a third, then Space moves the page; Backspace a step back"
s=$(state; run 100x40 --arg "$L" '!wait' 0.6 '!walk' j 70 '!wait' 0.6 '!dump' ' ' '!wait' 0.4 '!sixels' '!dump')
eq "$(grep '^sixel' <<<"$s" | tail -n 2 | uniq | wc -l)" 1 "the step's own sixel drawn once more, in its place: $(grep '^sixel' <<<"$s" | tail -n 2)"
# (the line under the picture is a level, a cell of pips a step: lit or not, a pip is a pip — the page itself the same)
pip() { sed $'s/\U000ff00f/o/g; s/\U000ff010/o/g'; }
a=$(awk '/^--- screen/{n++} n==1' <<<"$s" | sed -n 4,20p | pip); b=$(awk '/^--- screen/{n++} n==2' <<<"$s" | sed -n 4,20p | pip); eq "$b" "$a" "the page moved with the step"
case_ "the line under a picture: a level, a cell of pips a step, those seen lit (§4 Meter), no rule pieces"
has "$s" $'\U000ff00f\U000ff00f\U000ff010'; lacks "$s" "────"
s=$(state; run 100x40 --arg "$L" '!wait' 0.6 '!walk' j 70 '!wait' 0.6 ' ' ' ' '!wait' 0.4 '!dump' '\x7f' '!wait' 0.4 '!dump')
eq "$(awk '/^--- screen/{n++} n==1' <<<"$s" | pip | grep -c 'ooo')" 1 "three pips under the picture"
case_ "no cell size: the picture's own words in its place, the steps' key not offered"
s=$(state; CELL=0x0 run 100x40 --arg "$L" '!wait' 0.6 '!walk' j 70 '!wait' 0.6 '!sixels' '!dump')
lacks "$(grep '^sixel' <<<"$s")" "sixel"; has "$(tr -s ' \n' ' ' <<<"$s")" "grep ends with a code"; lacks "$s" "bksp"
case_ "the hints are layers on s: none, the nudge, the bigger one, the answer with the quiz's, then none"
lay() { python3 -B -I - "$REPO" "$L" "$1" <<'P'
import sys, importlib.machinery, importlib.util
repo, lid, n = sys.argv[1:4]
sys.path.insert(0, repo + "/lib")
ld = importlib.machinery.SourceFileLoader("kl", repo + "/bin/kawa-learn")
spec = importlib.util.spec_from_loader("kl", ld); m = importlib.util.module_from_spec(spec); ld.exec_module(m)
import lessons
le = lessons.load(repo + "/docs/lessons")["lessons"][lid]
sys.stdout.write(m.page_text(le, int(n)))
P
}
for n in 0 1 2 3; do o=$(lay $n); eq "$(grep -c '^```hint' <<<"$o")" "$((n < 2 ? n : 2))" "layer $n: hints"; eq "$(grep -c '^## answer' <<<"$o")" "$((n == 3))" "layer $n: the answer"; eq "$(grep -c 'double$' <<<"$(awk '/^## remember/{p=1;next} /^## /{p=0} p' <<<"$o")")" "$((n == 3))" "layer $n: the quiz's answer"; done
case_ "every lesson's picture is XML the drawing reads: its size, steps 1 to N with no gap, only the marks it draws"
python3 -B -I - "$REPO" <<'P' && _ok || _no "a picture the page cannot draw"
import sys, glob, re, importlib.machinery, importlib.util
repo = sys.argv[1]
sys.path.insert(0, repo + "/lib")
ld = importlib.machinery.SourceFileLoader("kl", repo + "/bin/kawa-learn")
spec = importlib.util.spec_from_loader("kl", ld); m = importlib.util.module_from_spec(spec); ld.exec_module(m)
bad = n = 0
for f in sorted(glob.glob(repo + "/docs/lessons/**/*.md", recursive=True)):
    for b in re.findall(r"^```picture\n(.*?)\n```", open(f).read(), re.M | re.S):
        n += 1
        try:
            p = m.Picture(b)
            steps = p.steps
            svg = p.svg(steps, 880, 10, dict(ground="000000", text="111111", muted="222222", faint="333333", accent_text="444444", text_on_select="555555"))
            assert p.words and steps >= 2 and sorted(p.numbers) == list(range(1, steps + 1)), "steps"
        except Exception as e:
            bad += 1; print(f, repr(e))
print(n, "pictures")
sys.exit(bool(bad) or not n)
P
case_ "every lesson's picture: no word on a box's edge, another word or a line (a stroke of mark strikes out), 3 units from its box's sides"
out=$(python3 -B -I - "$REPO" <<'P'
import sys, glob, re, itertools, importlib.machinery, importlib.util
repo = sys.argv[1]
sys.path.insert(0, repo + "/lib")
ld = importlib.machinery.SourceFileLoader("kl", repo + "/bin/kawa-learn")
spec = importlib.util.spec_from_loader("kl", ld); m = importlib.util.module_from_spec(spec); ld.exec_module(m)

def crosses(t, a, b):
    lo, hi = 0.0, 1.0
    for o, d, least, most in ((a[0], b[0] - a[0], t[1], t[3]), (a[1], b[1] - a[1], t[2], t[4])):
        if not d:
            if not least < o < most:
                return False
        else:
            x, y = sorted(((least - o) / d, (most - o) / d))
            lo, hi = max(lo, x), min(hi, y)
    return lo < hi

for f in sorted(glob.glob(repo + "/docs/lessons/**/*.md", recursive=True)):
    for b in re.findall(r"^```picture\n(.*?)\n```", open(f).read(), re.M | re.S):
        p = m.Picture(b)
        words, whole, lines, boxes = [], [], [], []
        for _, e in p.parts:
            r = p.reach(e)
            if e.tag == "text":
                s = "".join(e.itertext()); (x, y), (x1, y1) = r
                whole.append((s, x, y, x1, y1))
                for w in re.finditer(r"\S+", s):
                    words.append((w[0], x + 8 * w.start() + 1, y + 1, x + 8 * w.end() - 1, y1 - 1))
            elif e.tag == "rect":
                (x, y), (x1, y1) = r
                boxes.append((x, y, x1, y1))
                lines += [((x, y), (x1, y)), ((x1, y), (x1, y1)), ((x, y1), (x1, y1)), ((x, y), (x, y1))]
            elif e.tag == "line" and e.get("class") != "mark":
                lines.append(tuple(r))
            elif e.tag == "path" and e.get("class") != "mark":
                at = first = None
                for op, x, y in p.corners(e.get("d")):
                    if op == "M":
                        first = at = (x, y)
                    else:
                        to = first if op == "Z" else (x, y)
                        lines.append((at, to)); at = to
        said = f.split("/docs/lessons/")[1]
        for t, u in itertools.combinations(words, 2):
            if t[0] != u[0] and t[1] < u[3] and u[1] < t[3] and t[2] < u[4] and u[2] < t[4]:
                print(said, t[0], "on", u[0])
        for t in words:
            if any(crosses(t, *l) for l in lines):
                print(said, t[0], "on a line")
        for (x, y, x1, y1), t in itertools.product(boxes, whole):
            if t[1] >= x and t[3] <= x1 and t[2] >= y - 5 and t[4] <= y1 + 5 and min(t[1] - x, x1 - t[3]) < 3:
                print(said, t[0], "at its box's side")
P
)
eq "$out" "" "a word where it cannot be read"
case_ "a Tab in a lesson's code is drawn to its stop, its columns counted (a long tabbed line folds whole), and none reaches the terminal"
tabs=$(python3 -B -I - "$REPO" <<'P'
import sys, importlib.machinery, importlib.util
repo = sys.argv[1]
sys.path.insert(0, repo + "/lib")
ld = importlib.machinery.SourceFileLoader("kl", repo + "/bin/kawa-learn")
spec = importlib.util.spec_from_loader("kl", ld); m = importlib.util.module_from_spec(spec); ld.exec_module(m)
pg = m.Page("```text\na\tb\n\t\t\t" + "x" * 30 + "\n```", {}, "t")
pg.layout(40)
for ln in pg.lines if hasattr(pg, "lines") else pg.layout(40):
    print(repr(m.plain(getattr(ln, "runs", ln))))
P
)
has "$tabs" "a       b" "a Tab is not at its stop: $tabs"; lacks "$tabs" '\t' "a Tab is drawn: $tabs"
eq "$(awk 'length($0) > 42' <<<"$tabs")" "" "a line over the page's 40 columns: $tabs"

case_ "a failed check is said at the page's end, where the view goes (judge): the last section, whatever the standard"
late=$(python3 -B -I - "$REPO" <<'P'
import sys, importlib.machinery, importlib.util
repo = sys.argv[1]
sys.path.insert(0, repo + "/lib")
ld = importlib.machinery.SourceFileLoader("kl", repo + "/bin/kawa-learn")
spec = importlib.util.spec_from_loader("kl", ld); m = importlib.util.module_from_spec(spec); ld.exec_module(m)
import lessons
for lid, le in lessons.load(repo + "/docs/lessons")["lessons"].items():
    for layer in (0, m.layers(le)):
        heads = [x for x in m.page_text(le, layer, {"words": "360"}).split("\n") if x.startswith("## ")]
        if heads.count("## not yet") != 1 or heads[-1] != "## not yet":
            print(lid, layer, heads[-2:])
P
)
eq "$late" "" "not yet is not the last section: $(head -2 <<<"$late")"
done_

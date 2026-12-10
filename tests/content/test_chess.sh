#!/usr/bin/env bash
# tests/content/test_chess.sh — kawa-chess whole, in a terminal of its own (chess_pty.py), against a stand-in Stockfish
# (fake_stockfish.py) and, when one is here, the real one (KAWA_TEST_STOCKFISH, or on PATH): the screens, a lesson, a
# game to its end and its PGN, a kill mid-game, a review, 200 puzzles, an exam, sizes from 60 × 20 to full, both moods.
. "$(dirname "$0")/lib.sh"
sandbox
export CHESS_TMP=$TMP/chess
mkdir -p "$CHESS_TMP"
REAL_SF=${KAWA_TEST_STOCKFISH:-$(command -v stockfish 2>/dev/null)}
export REAL_SF
py() { python3 -I -B - "$C" "$CHESS_TMP"; }

case_ "it opens on the Start screen (S234.4): day N of T and the Start key, in the middle of the window, nothing else; no tab, no heading, no board; nothing but Enter and Esc answers; Esc leaves; no traceback"
eq "$(py <<'PY'
import sys
sys.path.insert(0, sys.argv[1])
from chess_lib import *
home, env = make_home(sys.argv[2] + "/a")
t = open_app(env)
rows = [(r, ln) for r, ln in enumerate(t.text()) if ln.strip()]
(r1, l1), (r2, l2) = rows
left, top = (126 - 15) // 2, (33 - 3) // 2
at = (r1, l1.index("day"), r2, l2.index("enter"))
words = (l1.strip(), l2.split())
# (the key a tile: U+FF001, the letters, U+FF002; three columns, the word; every word muted, the numbers strong)
cells = "".join(t.grid[r2][left:left + 15])
tile = cells[0] == "\U000ff001" and cells[6] == "\U000ff002" and cells[7:10] == "   " and cells[10:] == "start"
ink = lambda r, c: (t.ink[r][c] or "").split(";")[-1].rstrip("m")
d = l1.index("day")             # (the line on the key's axis: the cell nearest, S234.4's one axis)
inks = (ink(r1, d), ink(r1, d + 4), ink(r1, d + 5), ink(r1, d + 11), ink(r2, left), ink(r2, left + 10))
for key in ("\t", "\x1b[B", "\x1b[C", "x", " ", "?", "\x7f"):
    t.send(key); t.pump(0.05)
same = [ln for ln in t.text() if ln.strip()] == [l1, l2]
t.send("\x1b"); t.ended()
print(at, words, tile, inks, same, t.sixels, t.alive(), t.status, repr(crash_text(home)))
PY
)" "(15, 57, 17, 56) ('day 1 of 365', ['enter', 'start']) True ('21', '23', '21', '23', '21', '21') True 0 False 0 ''"

case_ "a lesson: pages in order, squares to find, a move to find with a wrong one first; no page counter; Esc leaves to Start and the place is kept"
eq "$(py <<'PY'
import sys, json
sys.path.insert(0, sys.argv[1])
from chess_lib import *
home, env = make_home(sys.argv[2] + "/b")
t = open_app(env)
start(t, 0.3)
a = t.find("the board") and not t.find(" of 6") and not t.find("1 of")
t.send("\r"); t.pump(0.2)
b = t.find("e4")
t.send("a1"); t.pump(0.1)
wrong = t.find("That is a1")
for s in ("e4", "a1", "h8", "d5", "g2", "b7"):
    t.send(s); t.pump(0.04)
c = not t.find("That is")
t.send("\x1b"); t.pump(0.2)
back = t.find("day 1 of 365") and not t.find("the board")        # (Esc leaves to the Start screen, asks nothing)
t.send("\x1b"); t.ended()
t.close()
t = open_app(env)              # (left in the middle: Start takes it up where it was)
start(t, 0.3)
st = json.loads((state(home) / "progress.json").read_text())
d = st["lessons"]["the-board"] == 1 and t.find("e4")
print(a, b, wrong, c, back, d, repr(crash_text(home)))
t.close()
PY
)" "True True True True True True ''"

case_ "a game against the stand-in: typed moves, an illegal one, the end, the PGN; a kill -9 mid-game loses nothing; Start takes the game up again; Esc leaves it kept; no menu, no resign; a mate: one quiet line, then Start"
eq "$(py <<'PY'
import os, signal, sys, json
sys.path.insert(0, sys.argv[1])
from chess_lib import *
home, env = make_home(sys.argv[2] + "/c")
t = open_app(env)
start_free_game(t)
t.send("Kf"); t.pump(0.15)
illegal = t.find("no such move")
t.send("\x7f\x7f\x7f"); t.pump(0.1)
t.send("e4"); t.pump(0.1); t.send("\r"); t.pump(1.8)
moved = current(home)
two = moved and len(moved["moves"]) >= 1
# killed outright, in the middle
os.kill(t.pid, signal.SIGKILL); t.pump(0.2); t.alive()
t = open_app(env)
onstart = t.find("day 1 of 365") and not t.find("e4")
start(t, 0.4)
back = t.find("e4")
# twelve moves more
for _ in range(12):
    saved = current(home)
    pos = position_of(saved)
    if pos.turn != saved["spec"]["colour"]:
        t.pump(1.6)
        continue
    t.send(B.uci(pos.legal()[-1])); t.pump(0.02); t.send("\r"); t.pump(0.3)
t.pump(1.6)
t.send("\x1b"); t.pump(0.3)                    # (Esc: out to Start at once, the game kept)
kept = current(home) is not None and t.find("day 1 of 365") and not t.find("resign") and not t.find("draw")
start(t, 0.4)
again = t.find("1.") and current(home) is not None
# a mate in one: the quiet line, the PGN, the record, then the Start screen again
t.send("\x1b"); t.pump(0.2)
(state(home) / "current.json").write_text(json.dumps({"spec": dict(title="x", goal="", fen="6k1/5ppp/8/8/8/8/5PPP/R5K1 w - - 0 1", line=[], colour=0, elo=500, clock=None, hints=0, threats=False, opponent="x", no=None), "moves": [], "clock": None, "times": [], "hints_used": 0}))
start(t, 0.3)
t.send("Ra8"); t.pump(0.05); t.send("\r"); t.pump(0.5)
quiet = t.find("well played") and not t.find("checkmate") and not t.find("you won")
rows = [ln for ln in t.text() if ln.strip()]
lone = len(rows) == 1 and rows[0].index("well played") == (126 - len("well played")) // 2 and [r for r, ln in enumerate(t.text()) if ln.strip()] == [15]      # (the Start line's row, (33 - 3) // 2)
t.pump(1.4)
home_again = t.find("day 1 of 365") and not t.find("well played")
pgn = sorted(state(home).glob("games/*.pgn"))
tags, game = B.read_pgn(pgn[-1].read_text())
rec = json.loads((state(home) / "progress.json").read_text())["played"]["free1"]
print(illegal, bool(two), onstart, back, kept, again, quiet, lone, home_again, len(pgn), tags["Result"] == game.result == "1-0", current(home) is None, rec["score"], repr(crash_text(home)))
t.close()
PY
)" "True True True True True True True True True 1 True True win ''"

case_ "a whole game by keys alone (S90.3): the plan's game 1 begins at Start, once the lesson is done; a game from the first move to mate by arrows and Enter, every move taken, then one quiet line and Start"
eq "$(py <<'PY'
import random, sys, json
sys.path.insert(0, sys.argv[1])
from chess_lib import *
home, env = make_home(sys.argv[2] + "/k1")
plan_to(home, 1, "game")
t = open_app(env)
start(t, 0.6)
today = (current(home) or {"spec": {}})["spec"].get("no") == 1
t.close()
home, env = make_home(sys.argv[2] + "/k2")
t = open_app(env)
start_free_game(t, level_steps=-20)
played = play_by_arrows(t, home, random.Random(1))
t.pump(0.4)
won = t.find("well played") and not t.find("you won")
t.pump(1.6)
pgn = sorted(state(home).glob("games/*.pgn"))
tags, game = B.read_pgn(pgn[0].read_text())
print(today, played is not None and played[0] > 3, played and played[1], won, len(pgn), tags["Result"], "#" in pgn[0].read_text(),
      current(home) is None, t.find("day 1 of 365"), repr(crash_text(home)))
t.close()
PY
)" "True True 0 True 1 1-0 True True True ''"

case_ "a wrong key stays wrong: Kf3 with no king move is never f3; Enter plays nothing while the line says no such move"
eq "$(py <<'PY'
import sys
sys.path.insert(0, sys.argv[1])
from chess_lib import *
home, env = make_home(sys.argv[2] + "/c2")
t = open_app(env)
start_free_game(t)
played = lambda: (current(home) or {"moves": []})["moves"]
t.send("Kf3"); t.pump(0.2)
a = t.find("Kf3") and t.find("no such move")
t.send("\r"); t.pump(0.5)
b = not played()
t.send("\x7f"); t.pump(0.2)
c = not t.find("no such move")
t.send("Nf"); t.pump(0.1); t.send("4"); t.pump(0.2)
d = t.find("Nf4") and t.find("no such move")
t.send("\r"); t.pump(0.5)
e = not played()
t.send("\x7f"); t.pump(0.1); t.send("3"); t.pump(0.1); t.send("\r"); t.pump(0.8)
f = played()[:1] == ["g1f3"]
print(a, b, c, d, e, f, repr(crash_text(home)))
t.close()
PY
)" "True True True True True True ''"

case_ "the game's screen carries no metric: no title with its number, no level, no material count, no hint count; the opponent's name and the clocks only"
eq "$(py <<'PY'
import sys, json
sys.path.insert(0, sys.argv[1])
from chess_lib import *
home, env = make_home(sys.argv[2] + "/c3")
plan_to(home, 1, "game")
t = open_app(env)
start(t, 0.8)
text = "\n".join(t.text())
import re
bad = [w for w in ("of 730", "level", "left", "+1", "+3", "resign", "draw", "menu", "esc") if w in text]
print(bad, bool(re.search(r"\b(kodama|tanuki)\b", text)), t.find("hint"), repr(crash_text(home)))
t.close()
PY
)" "[] True True ''"

case_ "the review: the game read, your own judgement first, a move to find, the answer by ?, no summary and no count; what it learnt kept hidden; the quiet line, then Start"
eq "$(py <<'PY'
import sys, json
sys.path.insert(0, sys.argv[1])
from chess_lib import *
home, env = make_home(sys.argv[2] + "/d")
st = state(home); (st / "games").mkdir(parents=True)
# a game in which White leaves a queen for nothing on move 3, played as White
pgn = '[Event "x"]\n[White "you"]\n[Black "opp"]\n[Result "0-1"]\n\n1. e4 e5 2. Qg4 Nf6 3. Qg5 Nxe4 4. d3 Nxg5 0-1\n'
(st / "games/1.pgn").write_text(pgn)
(st / "progress.json").write_text(json.dumps({"day": 1, "items": {"1/lesson-the-board": "x", "1/game1": "x"}, "played": {"1": {"score": "loss", "elo": 500, "t": 1, "me": 0, "times": [3, 3, 3, 3], "check": "safe", "goal": "be safe", "accuracy": None}}}))
t = open_app(env)
t.send("\r")
judge = t.wait("take back", 90)              # (a real engine reads the game: on a busy PC, a while)
metric = False
t.send("\r")
moment = t.wait("find a better move", 10)
t.send("?")                                  # (the answer at once)
shown = t.wait("the move:", 10)
bad_word = t.find(": a inaccuracy")
for _ in range(6):
    metric = metric or t.find("moment") or t.find("accuracy") or t.find("blunders") or t.find("one thing to remember")
    t.send("\r")
    for _wait in range(200):
        if t.find("find a better move") or t.find("game reviewed"):
            break
        t.pump(0.05)
    if t.find("game reviewed"):
        break
    bad_word = bad_word or t.find(": a inaccuracy")
    t.send("?"); t.wait("the move:", 10)
    bad_word = bad_word or t.find(": a inaccuracy")
quiet = t.find("game reviewed")
t.pump(1.8)
p = json.loads((st / "progress.json").read_text())
rec = p["played"]["1"]
print(judge, moment, shown, quiet, not metric, not bad_word, rec["accuracy"] is not None, rec["takeaway"], p["items"].get("1/review1") is not None, t.find("day 1 of 365"), repr(crash_text(home)))
t.close()
PY
)" "True True True True True True True  True True ''"

case_ "puzzles by script, right and wrong by turns: the rating moves, what was missed is due, nothing repeats early, nothing counted on the screen (test_chess_destroy: 200)"
eq "$(py <<'PY'
import sys, json, pathlib, time
sys.path.insert(0, sys.argv[1])
from chess_lib import *
root = pathlib.Path(sys.argv[2]) / "e"
home, env = make_home(root)
plan_to(home, 9, "puzzles")
t = open_app(env)
start(t, 0.3)
trace = root / "trace"
done = 0; seen = 0; ids = []
start_r = json.loads((state(home) / "progress.json").read_text()).get("puzzle", {"r": 650})["r"]
metric = False
end = time.time() + 120
while done < 12 and time.time() < end and t.alive():
    t.pump(0.03)
    lines = trace.read_text().splitlines() if trace.exists() else []
    if len(lines) <= seen:
        continue
    seen = len(lines)
    _, pid, fen, moves, rating = lines[-1].split("\t")
    ids.append(pid)
    solve = done % 2 == 0
    pos = B.Position(fen)
    line = moves.split()
    pos.push(B.from_uci(line[0]))
    t.pump(0.75)                      # (the opponent's first move lands)
    metric = metric or t.find("rating") or t.find(" of ") or t.find("solved:") or t.find("left")
    if solve:
        for i in range(1, len(line), 2):
            t.send(line[i]); t.pump(0.01); t.send("\r"); t.pump(0.3)
            if i + 1 < len(line):
                t.pump(0.75)
    else:
        wrong = next(m for m in pos.legal() if B.uci(m) != line[1])
        t.send(B.uci(wrong)); t.pump(0.01); t.send("\r"); t.pump(0.05)
        t.send("?"); t.pump(0.1)
        t.send("\r"); t.pump(0.15)
    done += 1
t.send("\x1b"); t.pump(0.1); lone = t.find("day 1 of 365"); t.send("\x1b"); t.pump(0.1)
t.close()
p = json.loads((state(home) / "progress.json").read_text())
print(done >= 12, p["puzzle"]["r"] != start_r, len(p["due"]) > 0, len(set(ids)) >= done - 5, p["tries"] > 0, not metric, lone, repr(crash_text(home)))
PY
)" "True True True True True True True ''"

case_ "the plan holds: an exam not passed is put off to another day, sixteen of twenty passes; a gate game lost is given again at the next Start; the week's report is no screen"
eq "$(py <<'PY'
import sys, json, pathlib, time
sys.path.insert(0, sys.argv[1])
from chess_lib import *
import course as C, lesson as L
root = pathlib.Path(sys.argv[2]) / "x"
home, env = make_home(root)
st = state(home); st.mkdir(parents=True)
items = {f"28/{k}": "x" for k in ("game55", "review55", "puzzles28", "game56", "review56")}
(st / "progress.json").write_text(json.dumps({"day": 28, "items": items}))
trace = root / "trace"
def play_exam(right):
    """Twenty puzzles: the first `right` solved, the rest given up."""
    seen = len(trace.read_text().splitlines()) if trace.exists() else 0
    for n in range(20):
        end = time.time() + 12
        while time.time() < end:
            t.pump(0.03)
            lines = trace.read_text().splitlines() if trace.exists() else []
            if len(lines) > seen:
                break
        seen = len(lines)
        _, pid, fen, moves, rating = lines[-1].split("\t")
        line = moves.split()
        t.pump(0.8)
        if n < right:
            for i in range(1, len(line), 2):
                t.send(line[i]); t.pump(0.01); t.send("\r"); t.pump(0.25)
                if i + 1 < len(line):
                    t.pump(0.65)
        else:
            t.send("?"); t.pump(0.1); t.send("\r"); t.pump(0.1)
    t.pump(0.3)
prog = lambda: json.loads((st / "progress.json").read_text())
t = open_app(env)
start(t, 0.3)
a = t.find("to move")
play_exam(0)
fail = t.find("not this time") and not prog()["items"].get("28/exam4") and "exam4" in prog()["deferred"]["keys"]
t.pump(1.8)
t.send("\r"); t.pump(0.4)                        # (Start again: put off to another day, the report is no screen: the day is over)
over = t.find("today is done") and t.find("see you tomorrow")
t.close()
d = prog(); d["deferred"] = {}; (st / "progress.json").write_text(json.dumps(d))     # (another day)
t = open_app(env)
start(t, 0.3)
play_exam(20)
t.pump(1.0)
ok = bool(prog()["items"].get("28/exam4")) and t.find("passed")
t.close()
t = open_app(env)
start(t, 0.3)
done_week = t.find("today is done") and bool(prog()["items"].get("28/report4"))
t.close()
# a gate: king and queen in under twenty, game 43 is the first of week 4's: lost on time, it stays open and is given again
(st / "progress.json").write_text(json.dumps({"day": 22, "items": {"22/lesson-the-back-rank": "x"}}))
pr = __import__("progress").Progress(__import__("store").Store(str(root / "scratch")))
course = C.Course(L.Library(str(home / ".local/share/fedokawaii/chess/lessons.txt")))
spec = course.game_spec(43, pr)
spec["clock"] = [0, 0]
(st / "current.json").write_text(json.dumps({"spec": spec, "moves": [], "clock": [0.0, 0.0], "times": [], "hints_used": 0}))
t = open_app(env); start(t, 0.8)
p = prog()
gate_open = "22/game43" not in p["items"]
said = t.find("not yet") and t.find("same game")
t.pump(1.8)
start(t, 0.5)
again = (current(home) or {"spec": {}})["spec"].get("no") == 43
t.close()
print(a, fail, over, ok, done_week, gate_open, said, again, repr(crash_text(home)))
PY
)" "True True True True True True True True ''"

case_ "what breaks: a state file cut short, the game file garbage, puzzles and lessons damaged or gone, no Stockfish at all"
eq "$(py <<'PY'
import os, sys, json, pathlib, datetime
sys.path.insert(0, sys.argv[1])
from chess_lib import *
root = pathlib.Path(sys.argv[2]) / "f"
home, env = make_home(root)
st = state(home); st.mkdir(parents=True)
res = []
today = datetime.date.today().toordinal()
# a progress file cut short; a backup beside it: three days practised before today, so today is the fourth
(st / "progress.json.bak").write_text(json.dumps({"day": 9, "history": [[today - 9, 450, 650], [today - 5, 450, 650], [today - 2, 450, 650]]}))
(st / "progress.json").write_text('{"day": 12, "items"')
t = open_app(env); res.append(t.find("day 4 of 365")); t.close()
for f in st.glob("progress*"):
    f.unlink()
(st / "progress.json").write_bytes(b"\xff\xfe\x00garbage")
t = open_app(env); res.append(t.find("day 1 of 365")); t.close()
for bad in ('{"spec": {"fen": "not a fen", "colour": 0, "elo": 500}, "moves": []}', '{"spec": 7, "moves": 9}', '[1,2]', '{"spec": {"fen": "%s", "colour": 0, "elo": 500}, "moves": ["e2e5"]}' % B.START):
    (st / "current.json").write_text(bad)
    t = open_app(env); start(t, 0.5); res.append(t.alive()); t.close()
    res.append(not (st / "current.json").exists() or bad == '[1,2]')
    if (st / "current.json").exists():
        (st / "current.json").unlink()
data = home / ".local/share/fedokawaii/chess"
(data / "puzzles.tsv").write_text("# nothing\nbad line\nid\tnot a fen at all\tzz\t900\tfork\n")
plan_to(home, 9, "puzzles")
t = open_app(env); start(t, 0.8); res.append(t.alive()); t.close()
(data / "puzzles.tsv").unlink()
t = open_app(env); start(t, 0.5); res.append(t.alive()); t.close()
(data / "lessons.txt").write_text("=== the-board\ntitle: broken\n\n@fen zzz\n@try Zz9 | x\n@play Qq1\n---\n@unknown\n")
for f in st.glob("progress*"):
    f.unlink()
t = open_app(env); start(t, 0.4); t.send("\r"); t.pump(0.3); res.append(t.alive()); t.close()
(data / "lessons.txt").unlink()
t = open_app(env); res.append(t.find("day") and t.alive()); start(t, 0.3); res.append(t.alive()); t.close()
# no engine at all
(root / "bin/stockfish").unlink()
t = open_app(env); start_free_game(t); t.send("e4"); t.send("\r"); t.pump(2.2); res.append(t.alive()); t.close()
print(res, repr(crash_text(home)))
PY
)" "[True, True, True, True, True, True, True, True, True, True, True, True, True, True, True, True] ''"

case_ "the engine killed mid-think, or dumb for ever: the game goes on"
eq "$(py <<'PY'
import sys, pathlib
sys.path.insert(0, sys.argv[1])
from chess_lib import *
root = pathlib.Path(sys.argv[2]) / "g"
home, env = make_home(root, extra={"FAKE_SF_DIE": "1", "FAKE_SF_ONCE": str(root) + "-mark"})
t = open_app(env); start_free_game(t); t.send("e4"); t.send("\r"); t.pump(2.5)
a = len(current(home)["moves"])
t.close()
root = pathlib.Path(sys.argv[2]) / "h"
home, env = make_home(root, extra={"FAKE_SF_MUTE": "1", "FAKE_SF_ONCE": str(root) + "-mark"})
t = open_app(env); start_free_game(t); t.send("e4"); t.send("\r"); t.pump(11)
b = len(current(home)["moves"])
t.close()
print(a, b, repr(crash_text(home)))
PY
)" "2 2 ''"

case_ "still (S225.18): no slide, no sparks, no unrolling scroll, no toppling king, no turning hourglass; nothing is drawn on a timer while idle — the home screen writes nothing, a long think only the clock's row once a second, no picture"
CH=$REPO/configs/home/.local/lib/fedokawaii/kawa-chess
bad=$(grep -nE 'class (Slide|Burst|Unroll)|SLIDE_MS|ease_out|finish_anim|spark_at|self\.anim\b|_anim_frame|fall_at|HG_\{|now \* 6' "$CH"/*.py)
eq "$bad" "" "no animation left in the code"
eq "$(py <<'PY'
import sys, pathlib
sys.path.insert(0, sys.argv[1])
from chess_lib import *
root = pathlib.Path(sys.argv[2]) / "still"
home, env = make_home(root, extra={"FAKE_SF_MUTE": "1", "FAKE_SF_ONCE": str(root) + "-mark"})
t = open_app(env)
t.settle()
t.keep_log = True; t.log = b""; t.pump(1.5); idle = t.log
start_free_game(t)
t.send("e4"); t.pump(0.1); t.send("\r"); t.pump(0.5)
t.log = b""; t.pump(2.0); think = t.log
print(len(idle), think.count(b"\x1b[?2026h") <= 3, b"\x1bP" not in think, repr(crash_text(home)))
t.close()
PY
)" "0 True True ''"

case_ "sizes: 60 × 20 to full screen, and too small: the Start screen in the middle at every size, nothing cut, nothing past the edge; a resize mid-game"
eq "$(py <<'PY'
import sys, pathlib
sys.path.insert(0, sys.argv[1])
from chess_lib import *
root = pathlib.Path(sys.argv[2]) / "i"
home, env = make_home(root)
res = []
for cols, rows in ((60, 20), (64, 24), (86, 24), (100, 33), (126, 33), (60, 45), (118, 50), (236, 51), (300, 80), (40, 12), (20, 5)):
    t = open_app(env, cols, rows)
    lines = [(r, ln) for r, ln in enumerate(t.text()) if ln.strip()]
    ok = t.alive() and len(lines) == 2 and lines[0][0] == (rows - 3) // 2 and lines[1][0] == lines[0][0] + 2
    ok = ok and lines[0][1].index("day 1 of 365") == (cols - 15) // 2 + 2 and lines[1][1].index("enter") == (cols - 15) // 2 + 1
    res.append(ok)
    t.close()
t = open_app(env, 40, 12); start(t, 0.3); res.append(t.find("chess needs")); t.resize(126, 33); t.pump(0.4); res.append(t.find("the board"))
t.send("\x1b"); t.pump(0.1)
start_free_game(t)
t.send("e4"); t.pump(0.05)
for cols, rows in ((60, 20), (200, 50), (30, 10), (126, 33)):
    t.resize(cols, rows); t.pump(0.2)
t.pump(0.5)
res.append(t.alive())
t.close()
print(res, repr(crash_text(home)))
PY
)" "[True, True, True, True, True, True, True, True, True, True, True, True, True, True] ''"

case_ "both moods: a switch redraws the board in the new inks, at once, nothing else; a paste moves nothing; a click moves"
eq "$(py <<'PY'
import sys, pathlib
sys.path.insert(0, sys.argv[1])
from chess_lib import *
root = pathlib.Path(sys.argv[2]) / "j"
home, env = make_home(root, mood="light")
t = open_app(env, mood="light")
start_free_game(t)
n = t.sixels
t.send("\x1b[?997;1n"); t.pump(0.3)
one = t.sixels == n + 1
t.send("\x1b[?997;1n"); t.pump(0.2)
same = t.sixels == n + 1          # (told the same mood again: nothing)
t.send("\x1b[200~e4\r\x1b[201~"); t.pump(0.2)
pasted = not (current(home) or {"moves": []})["moves"]
# e2 then e4 by the mouse: 80 px squares, the picture at the first cell; a pixel inside each square
def click(sq):
    f, r = sq % 8, sq // 8
    x, y = 8 + f * 80 + 40 + 1, 8 + (7 - r) * 80 + 40 + 1
    t.send(f"\x1b[<0;{x};{y}M\x1b[<0;{x};{y}m"); t.pump(0.08)
click(B.sq_of("e2")); click(B.sq_of("e4")); t.pump(0.5)
moved = current(home)["moves"][:1] == ["e2e4"]
print(one, same, pasted, moved, repr(crash_text(home)))
t.close()
PY
)" "True True True True ''"

case_ "a click (§7): on the Start key's tile or its word starts; on the paper beside it, nothing; under the pointer the key is strong; on a key's tile in a game is that key"
eq "$(py <<'PY'
import json, sys, pathlib
sys.path.insert(0, sys.argv[1])
from chess_lib import *
root = pathlib.Path(sys.argv[2]) / "k"
home, env = make_home(root)
t = open_app(env)
def where(word):
    for r, row in enumerate(t.grid):
        s = "".join(row)
        if word in s:
            return r, s.index(word)
    return None
def click(r, c):
    x, y = c * t.cw + t.cw // 2 + 1, r * t.ch + t.ch // 2 + 1
    t.send(f"\x1b[<0;{x};{y}M\x1b[<0;{x};{y}m"); t.pump(0.3)
def move(r, c):
    x, y = c * t.cw + t.cw // 2 + 1, r * t.ch + t.ch // 2 + 1
    t.send(f"\x1b[<35;{x};{y}M"); t.pump(0.2)
ink = lambda r, c: (t.ink[r][c] or "").split(";")[-1].rstrip("m")
r, c = where("start")
click(r, c + 12)                         # (the paper beside the key)
click(r - 2, c)                          # (the day's line: nothing)
still = t.find("day 1 of 365")
before = ink(r, c)
move(r, c)
hot = (before, ink(r, c), ink(r, c - 10))
move(r - 3, c)
cool = ink(r, c) == before
click(r, c)                              # (the word)
lesson = t.find("the board") and not t.find("day 1 of 365")
t.send("\x1b"); t.pump(0.2)
r, c = where("start")
click(r, c - 9)                          # (the tile's first cell)
lesson2 = t.find("the board")
t.close()
st = state(home)
spec = dict(title="x", goal="", fen="r1bqkbnr/pppp1ppp/2n5/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R w KQkq - 2 3", line=[], colour=0, elo=500, clock=None, hints=3, threats=False, opponent="x", no=None)
(st / "current.json").write_text(json.dumps(dict(spec=spec, moves=[], clock=None, times=[], hints_used=0)))
t = open_app(env)
start(t, 0.4)
def key(k):
    return "".join(chr(0xff000 + ord(c)) for c in k)
r, c = where("hint")
click(r, c)
for _ in range(60):
    if (current(home) or {}).get("hints_used") == 1:
        break
    t.pump(0.1)
hint = (current(home) or {}).get("hints_used") == 1
print(still, hot, cool, lesson, lesson2, hint, repr(crash_text(home)))
t.close()
PY
)" "True ('21', '23', '23') True True True True ''"

case_ "the grammar: the cursor's row tinted, its name in the ink on it, a value its own; a key a tile, three columns between two; the footer on the last line, what does not fit left out; a heading its sign muted, its name strong, the beads (U+FF00E) to a column in from the last; no level (S234.4)"
eq "$(py <<'PY'
import sys
sys.path.insert(0, sys.argv[1])
from chess_lib import LIB
sys.path.insert(0, str(LIB))
import term as T
import ui as U
U.ICONS.update(BOOK="b")
row = U.Row("BOOK", "the rook", "5 min").spans(20, True)
tinted = all(s[2] == T.SELECT for s in row)
words = "".join(s[0] for s in row)
inks = {s[0].strip(): s[1] for s in row if s[0].strip()}
own = inks["5 min"] == T.MUTED and inks["the rook"] == T.ON_SELECT and inks["b"] == T.ON_SELECT
keys = U.keys_line(16, ("enter", "open"), ("tab", "next"))
tile = keys[0] == ("\U000ff001" + "".join(chr(0xff000 + ord(c)) for c in "enter") + "\U000ff002", T.MUTED) and U.span_len(keys) <= 16 and U.span_len(U.keys_line(40, ("enter", "open"), ("tab", "next"))) == 25
foot = U.footed(["a", "b", "c", "d", "e"], 5, keys)
last = foot[-1] is keys and foot[:3] == ["a", "b", "c"] and foot[3] == "" and len(foot) == 5
head = U.heading("BOOK", "the rook", 30, right="week 1")
stack = U.span_len(head) == 30 and head[-1] == " " and head[-2] == ("week 1", T.MUTED) and head[0] == ("b", T.MUTED) \
    and head[2] == ("the rook", T.STRONG) and head[4][1] == T.EDGE2 and set(head[4][0]) == {" ", "\U000ff00e"} and head[4][0][-1] == "\U000ff00e"
bare = U.heading("BOOK", "the rook", 30)
stack = stack and U.span_len(bare) == 30 and bare[-1] == " " and bare[-2][0][-1] == "\U000ff00e" and "\u2500" not in str(bare)
stack = stack and not hasattr(U, "meter")      # (S234.4: no level on any chess screen)
print(tinted, repr(words), own, tile, last, stack)
PY
)" "True ' b  the rook  5 min ' True True True True"

case_ "every man on every square, both moods, plain and last-move: his silhouette reads 3:1 on the square within one art pixel (S94: iron on urushi, and the bone queen's crown points, read 1.1:1)"
eq "$(py <<'PY'
import sys
sys.path.insert(0, sys.argv[1])
from chess_lib import LIB
from art import Art, BoardView, GRID
art = Art(LIB.parent.parent.parent / "share/fedokawaii/chess")
hexes = {}
for line in (LIB.parent.parent.parent / "share/fedokawaii/chess/inks.txt").read_text().splitlines():
    if line and not line.startswith("#"):
        n, d, l = line.split()
        hexes[art.index[n]] = {"dark": d, "light": l}
def lum(h):
    c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    c = [v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4 for v in c]
    return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]
def ratio(a, b):
    a, b = sorted((lum(a), lum(b)))
    return (b + 0.05) / (a + 0.05)
worst = {}
for mood in ("dark", "light"):
    for piece in [k | c for c in (0, 8) for k in range(1, 7)]:
        for last in (False, True):
            v = BoardView(art, 1, mood, 10, 20)
            v.coords = False
            v.set(board=[piece] * 64, marks={sq: {"last"} for sq in range(64)} if last else {})
            v.repaint()
            px, W = v.cv.px, v.cv.w
            for sq in range(64):
                x0, y0 = v.origin(sq)
                g = px[y0 * W + x0]
                gh = hexes[g][mood]
                low = 99.0
                for y in range(y0, y0 + GRID):
                    for x in range(x0, x0 + GRID):
                        i = px[y * W + x]
                        if i == g:
                            continue
                        nb = [(x + dx, y + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))]
                        if not any(px[yy * W + xx] == g for xx, yy in nb):
                            continue
                        # one art pixel in: the 40-grid doubles the 20 × 20 drawing, so two grid pixels each way
                        inner = [px[(y + dy * n) * W + x + dx * n] for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))
                                 for n in (1, 2, 3) if x0 <= x + dx * n < x0 + GRID and y0 <= y + dy * n < y0 + GRID
                                 and px[(y + dy * n) * W + x + dx * n] != g]
                        low = min(low, max([ratio(hexes[i][mood], gh)] + [ratio(hexes[j][mood], gh) for j in inner]))
                k = (mood, "b" if piece & 8 else "w")
                worst[k] = min(worst.get(k, 99.0), low)
print(*(f"{m}-{c}" for (m, c), r in sorted(worst.items()) if r >= 3.0), *(f"{m}-{c}:{r:.2f}" for (m, c), r in sorted(worst.items()) if r < 3.0))
PY
)" "dark-b dark-w light-b light-w"

case_ "no metric on any screen (S234.4): not a rating, a streak, a count of days or games, a percentage, a progress bar, a history, a results or a stats screen; the words that carried them are gone from the programs"
eq "$(py <<'PY'
import sys, re
sys.path.insert(0, sys.argv[1])
from chess_lib import LIB
import term
src = {f: (LIB / f).read_text() for f in ("home.py", "play.py", "lesson.py", "puzzles.py", "review.py")}
words = r"Row\(|\"your level\"|\"puzzle rating\"|\"days in a row\"|\"won, drawn, lost\"|\"your rating\"|of 730|\"blunders\"|\"mistakes\"|\"inaccuracies\"|moment \{|\{self\.at \+ 1\} of|to solve|class (Report|Replay|FreeSetup)|def year_picture|value_ink=|meter\("
hits = [f"{f}: {m}" for f, text in src.items() for m in re.findall(words, "\n".join(l for l in text.splitlines() if not l.lstrip().startswith(("#", '"""'))))]
print(sorted(n for n in ("RED", "GREEN", "YELLOW", "BLUE", "TEAL") if hasattr(term, n)), hits)
PY
)" "[] []"

case_ "the coordinates keep a pixel of air from every man (F18): boards of 80 and 120, both ways up, both moods"
eq "$(py <<'PY'
import sys
sys.path.insert(0, sys.argv[1])
from chess_lib import LIB
from art import Art, BoardView, GRID
art = Art(LIB.parent.parent.parent / "share/fedokawaii/chess")
bad = []
for s in (2, 3):
    for flipped in (False, True):
        for mood in ("dark", "light"):
            e = BoardView(art, s, mood, 10, 20, flipped)
            e.set(board=[0] * 64, marks={})
            e.repaint()
            W, S = e.cv.w, e.S
            coord = {}
            for sq in range(64):
                x0, y0 = e.origin(sq)
                g = e.cv.px[y0 * W + x0]
                pts = [(x, y) for y in range(y0, y0 + S) for x in range(x0, x0 + S) if e.cv.px[y * W + x] != g]
                if pts:
                    coord[sq] = pts
            edge_f, edge_r = (7 if flipped else 0), (7 if flipped else 0)
            want = {sq for sq in range(64) if sq % 8 == edge_f or sq // 8 == edge_r}
            if set(coord) != want:
                bad.append(f"s{s} {mood} flipped={flipped}: labels on {sorted(set(coord) ^ want)}")
            for piece in [k | c for c in (0, 8) for k in range(1, 7)]:
                v = BoardView(art, s, mood, 10, 20, flipped)
                v.coords = False
                v.set(board=[piece] * 64, marks={})
                v.repaint()
                for sq, pts in coord.items():
                    x0, y0 = v.origin(sq)
                    g = e.cv.px[y0 * W + x0]
                    man = {(x, y) for y in range(y0, y0 + S) for x in range(x0, x0 + S) if v.cv.px[y * W + x] != g}
                    near = [p for p in pts if any((p[0] + dx, p[1] + dy) in man for dx in (-1, 0, 1) for dy in (-1, 0, 1))]
                    if near:
                        bad.append(f"s{s} {mood} flipped={flipped} piece {piece} sq {sq}: {len(near)} px touch")
                        break
print(len(bad), *bad[:4])
PY
)" "0"

if [[ -n $REAL_SF ]]; then
  case_ "against the real Stockfish, levels from the first to the strong: legal games, PGNs Stockfish replays to the same position; one still going after 75 s kept with its moves"
  eq "$(python3 -I -B "$C/chess_games.py" "$CHESS_TMP/k" "$REAL_SF" 5 2>&1 | tail -1)" "games 5 replayed all crash ''"
else skip "no Stockfish here: only the stand-in was played"; fi
done_

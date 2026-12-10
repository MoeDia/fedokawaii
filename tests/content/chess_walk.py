#!/usr/bin/env python3
"""chess_walk.py DIR — every lesson of the year walked through the keyboard, as a learner would: each on its own day, begun by
the Start key; every square found, every move to find found (a wrong one first where there is one), every drill entered and
left; a lesson done is marked done and ends in its quiet line."""
import json
import pathlib
import sys
import time

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from chess_lib import B, LIB, crash_text, make_home, open_app, plan_to, start, state  # noqa: E402

sys.path.insert(0, str(LIB))


def main(argv):
    root = pathlib.Path(argv[1])
    home, env = make_home(root)
    import course as C
    import lesson as L
    lib = L.Library(str(home / ".local/share/fedokawaii/chess/lessons.txt"))
    course = C.Course(lib)
    day_of = {it.ref: d for d in range(1, 366) for it in course.items(d) if it.kind == "lesson"}
    bad = []
    t0 = time.time()
    for lid in lib.index:
        plan_to(home, day_of[lid], "lesson")
        t = open_app(env)
        start(t, 0.15)
        _, pages = lib.read(lid)
        pos = None
        for pn, pg in enumerate(pages):
            if pg.fen:
                pos = B.Position(pg.fen)
            if pg.plays:
                t.pump(0.05)
                t.send("\r")         # (they land at once)
                t.pump(0.05)
                for san in pg.plays:
                    m = pos.parse_san(san)
                    pos.push(m)
            if pg.find:
                for sq in pg.find:
                    t.send(sq)
                    t.pump(0.015)
            if pg.tries:
                good = pos.parse_san(pg.tries[0])
                wrong = next((m for m in pos.legal() if B.uci(m) not in [B.uci(pos.parse_san(s)) for s in pg.tries]), None)
                if wrong is not None and pn % 2 == 0:
                    t.send(B.uci(wrong))
                    t.pump(0.01)
                    t.send("\r")
                    t.pump(0.03)
                t.send(B.uci(good))
                t.pump(0.01)
                t.send("\r")
                t.pump(0.28)
                pos.push(good)
            if pg.drill:
                if not t.wait("to move", 15):      # (the bank read the first time: however long the machine takes)
                    bad.append(f"{lid} p{pn + 1}: no drill on the screen")
                t.send("\x1b")                     # (Esc leaves it: the lesson's page is back)
                t.pump(0.1)
            t.send("\r")
            t.pump(0.03)
        if not t.wait("today's lesson is done", 5):
            bad.append(f"{lid}: no quiet line at its end")
        if not t.alive():
            bad.append(f"{lid}: the program ended")
        t.close()
        p = json.loads((state(home) / "progress.json").read_text())
        if p["lessons"].get(lid) != "done" or not any(k.endswith("/lesson-" + lid) for k in p["items"]):
            bad.append(f"{lid}: not marked done")
        if len(bad) > 5:
            break
    print(f"{len(lib.index)} lessons in {time.time() - t0:.0f} s; {bad[:5]}; crash {crash_text(home)!r}")
    return 1 if bad or crash_text(home) else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))

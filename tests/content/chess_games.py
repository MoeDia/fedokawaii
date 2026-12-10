#!/usr/bin/env python3
"""chess_games.py DIR STOCKFISH N — N free games through the keyboard against the real Stockfish, from the lowest level
up: a move picked by rule for White or Black by turns; each PGN then replayed into Stockfish, which must arrive at the same
position (it stops silently at an illegal move). A game still going after its 75 s stays kept, as Esc keeps one (no
resign since S234.4): it counts when its record holds its moves. Prints: games N replayed all|M of P crash '…'."""
import pathlib
import subprocess
import sys
import time

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from chess_lib import B, crash_text, current, make_home, open_app, start_free_game, state  # noqa: E402


def main(argv):
    root, sf_path, n = pathlib.Path(argv[1]), argv[2], int(argv[3])
    home, env = make_home(root, real_engine=sf_path)
    played = kept = 0
    steps_list = [-2, 0, 2, 4, 6, 8, 10, 12, 14, 16, 1, 3, 5, 7, 9, 11, 13, 15, -1, 18]
    for i in range(n):
        t = open_app(env)
        start_free_game(t, colour=i % 2, level_steps=steps_list[i % len(steps_list)])
        end = time.time() + 75
        while time.time() < end and t.alive():
            saved = current(home)
            if saved is None:
                if t.find("well played"):     # (the game's one quiet line)
                    played += 1
                    t.pump(1.7)           # (then the Start screen)
                    t.send("\x1b")
                    t.pump(0.1)
                    break
                t.pump(0.05)
                continue
            pos = B.Position(saved["spec"]["fen"])
            for u in saved["moves"]:
                pos.push(B.from_uci(u))
            if pos.turn == saved["spec"]["colour"] and pos.has_legal():
                ms = pos.legal()
                # (a capture if there is one, else by turns through the list: games that end)
                caps = [m for m in ms if pos.is_capture(m)]
                m = caps[0] if caps else ms[len(saved["moves"]) * 7 % len(ms)]
                t.send(B.uci(m))
                t.pump(0.01)
                t.send("\r")
                t.pump(0.26)
            else:
                t.pump(0.06)
        else:
            # (out of time: Esc leaves it kept for the next Start, its moves in its record)
            t.send("\x1b")
            t.pump(0.3)
            saved = current(home)
            kept += 1 if saved and saved.get("moves") else 0
        t.close()
    sf = subprocess.Popen([sf_path], stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True, bufsize=1)
    good = 0
    pgns = list(state(home).glob("games/*.pgn"))
    for f in pgns:
        _, g = B.read_pgn(f.read_text())
        sf.stdin.write(f"position fen {g.start} moves {' '.join(B.uci(m) for m in g.moves)}\nd\n")
        sf.stdin.flush()
        while True:
            line = sf.stdout.readline()
            if line.startswith("Fen:"):
                good += line.split()[1:3] == g.pos.fen().split()[:2]
                break
    sf.kill()
    replayed = "all" if pgns and good == len(pgns) == played else f"{good} of {len(pgns)}"
    print(f"games {played + kept} replayed {replayed} crash {crash_text(home)!r}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))

"""The first screen, and the only one that asks nothing (S234.4): `day N of T` and the Start key. Start begins what the run
chooses from the hidden record (a game left open, else the next open item of the day's plan: its lesson, a game and its
colour and the opponent's strength, its review, the puzzles); when it ends, one quiet line, then this screen again."""
import os
import time

import board as B
from app import DATA, Screen
from course import Course
from lesson import Lesson, Library
from play import Game
from progress import Progress, today_ordinal
from puzzles import SESSION, Bank, Session, Vision
from review import Review, goal_met
from term import MUTED, STRONG
from ui import span_len, tile

DAYS = 365                  # the course: 365 days (course.py)
HOLD = 1.5                  # the quiet line stays this long, or until a key
TOMORROW = " — see you tomorrow"
KEY_GAP = 3                 # the key's cells and its word: three columns, as every key and its word


class Home(Screen):
    bare = True

    def __init__(self):
        self.ready = False
        self.hot = False               # (the pointer is on the Start key)

    # ── the first frame: everything read ──────────────────────────────────────────────────────
    def ensure(self):
        if self.ready:
            return
        app = self.app
        self.pr = app.progress = Progress(app.store)
        app.bank = Bank(os.path.join(DATA, "puzzles.tsv"))
        self.pr.bank_item = self._bank_item
        self.lib = app.library = Library(os.path.join(DATA, "lessons.txt"))
        self.course = app.course = Course(self.lib, app.bank)
        self.ready = True
        self._new_day()

    def _bank_item(self, pid):
        self.app.bank.load()
        return self.app.bank.by_id.get(pid)

    def _new_day(self):
        """A day finished, and a new date since: the next one is simply there."""
        pr = self.pr
        if not self._open_items() and pr.day < DAYS and pr.last_active != today_ordinal():
            pr.day += 1
            pr.save()

    def tick(self, now):
        if not self.ready:
            self.ensure()
            self.app.touch()
        return None

    # ── what the screen says ──────────────────────────────────────────────────────────────────
    def day_count(self):
        """N: the days he has practised this app, today counted (the first open is day 1)."""
        today = today_ordinal()
        past = {h[0] for h in self.pr.history if isinstance(h, list) and h and isinstance(h[0], int) and h[0] < today}
        return min(DAYS, len(past) + 1)

    def _geometry(self, cols, rows):
        """The block's top row and the key's left column: 3 rows in the middle of the window on the cell grid, the key
        centred (as typing's and the lessons' Start screens)."""
        return max(0, (rows - 3) // 2), max(0, (cols - self.WIDTH) // 2)

    WIDTH = 7 + KEY_GAP + 5      # the key's cells, its gap, "start"

    def _line(self):
        return [("day ", MUTED), (str(self.day_count()), STRONG), (" of ", MUTED), (str(DAYS), STRONG)]

    def _line_at(self, left):
        """`day N of T` on the key's axis: the key's ink stands a quarter cell right of its cells' middle (the tile's
        air), so the line takes the cell that brings its middle nearest, its cells a quarter cell from it at most."""
        return max(0, left + round((self.WIDTH + 0.5 - span_len(self._line())) / 2))

    def full(self, cols, rows):
        self.ensure()
        top, left = self._geometry(cols, rows)
        ink = STRONG if self.hot else MUTED
        key = [(tile("enter")[0], ink), " " * KEY_GAP, ("start", ink)]
        return [(top, self._line_at(left), self._line()), (top + 2, left, key)]

    def _on_key(self, row, col):
        top, left = self._geometry(self.app.term.cols, self.app.term.rows)
        return row == top + 2 and left <= col < left + self.WIDTH

    def click_cell(self, row, col):
        if self._on_key(row, col):
            self.start()

    def hover_cell(self, row, col):
        hot = self._on_key(row, col)
        changed = hot != self.hot
        self.hot = hot
        return changed

    def key(self, name):
        self.ensure()
        if name == "esc":
            self.app.pop()
        elif name == "enter":
            self.start()

    # ── the plan ──────────────────────────────────────────────────────────────────────────────
    def day_items(self):
        return self.course.items(self.pr.day)

    def _open_items(self):
        pr = self.pr
        return [it for it in self.day_items() if not pr.is_done(pr.day, it.key)]

    def _remaining(self):
        """What the run could still give today: open, and not put off to another day."""
        pr = self.pr
        return [it for it in self._open_items() if not pr.is_deferred(it.key) and it.kind != "report"]

    def _choose(self):
        """The next open item of the day, in the plan's order. The week's report is a page of numbers: done silently, once
        everything before it is."""
        pr = self.pr
        blocked = False
        for it in self.day_items():
            if pr.is_done(pr.day, it.key):
                continue
            if it.kind == "report":
                if blocked:
                    continue
                pr.mark_done(pr.day, it.key)
                continue
            if pr.is_deferred(it.key):
                blocked = True
                continue
            return it
        return None

    # ── Start ─────────────────────────────────────────────────────────────────────────────────
    def start(self):
        self.ensure()
        self._new_day()
        app = self.app
        saved = app.store.load("current.json", {})
        if saved.get("spec") and saved.get("moves") is not None:
            try:
                app.push(Game(_clean_spec(saved["spec"]), saved, self._game_over))
                return
            except (ValueError, KeyError, TypeError, IndexError):
                app.store.delete("current.json")    # (what is in it is no game: gone, not a crash)
        it = self._choose()
        if it is None:
            app.push(Quiet(self._over()))
            return
        self._item(it)

    def _over(self):
        pr = self.pr
        if pr.day >= DAYS and not self._open_items():
            return "the year is done — now play real people"
        return "today is done" + TOMORROW

    def _said(self, line):
        """The quiet line of a session's end; the day's last one adds that it is the last."""
        return line + (TOMORROW if not self._remaining() else "")

    def _ends(self, line):
        """The session on top is over: its line, then the Start screen."""
        self.app.replace(Quiet(self._said(line)))

    def _item(self, it):
        pr, day = self.pr, self.pr.day
        if it.kind == "lesson":
            def done():
                pr.mark_done(day, it.key)
                self._ends("today's lesson is done")
            self.app.push(Lesson(it.ref, self.lib, pr, done))
        elif it.kind == "game":
            spec = self.course.game_spec(it.ref, pr)
            self.app.push(Game(spec, None, self._game_over))
        elif it.kind == "review":
            self._review_game(str(it.ref), day, it.key)
        elif it.kind == "puzzles":
            left = pr.puzzle_left.get(str(day), SESSION)

            def finished(s):
                pr.puzzle_left[str(day)] = 0
                pr.mark_done(day, it.key)
                self._ends("good eye")

            ses = Session(it.label, it.ref, left=left, done=finished)
            ses.on_leave = lambda s=None: self._keep_left(day, ses)
            self.app.push(ses)
        elif it.kind == "vision":
            def seen(s):
                pr.mark_done(day, it.key)
                self._ends("good eye")
            self.app.push(Vision(seen))
        elif it.kind == "exam":
            self._exam(it)

    def _exam(self, it):
        pr, day = self.pr, self.pr.day
        ex = self.course.week(day).exam

        def finished(s):
            if s.solved >= 16:
                pr.mark_done(day, it.key)
                self._ends("the exam is passed")
            else:
                pr.defer(it.key)           # (it stays open: another day)
                self._ends("not this time — another day")

        ses = Session(it.label, None, left=1e9, done=finished, count_limit=20, themes=ex["themes"], fixed_rating=ex["rating"], no_due=True)
        self.app.push(ses)

    def _keep_left(self, day, ses):
        self.pr.puzzle_left[str(day)] = ses.left
        self.pr.save()

    def _game_over(self, game):
        """A game ended: its PGN and record kept, the level moved; the review comes next."""
        pr = self.pr
        spec = game.spec
        o = game.outcome
        no = spec.get("no")
        label = str(no) if no else f"free{pr.free_games + 1}"
        if not no:
            pr.free_games += 1
        date = time.strftime("%Y.%m.%d")
        me = "you"
        opp = f"{spec.get('opponent', 'Stockfish')} ({spec['elo']})"
        tags = {"Event": spec.get("title", "game"), "Date": date, "Round": no or "-",
                "White": me if game.me == B.WHITE else opp, "Black": opp if game.me == B.WHITE else me,
                "TimeControl": "-" if not spec.get("clock") else f"{spec['clock'][0] * 60}+{spec['clock'][1]}",
                "Termination": o["why"]}
        self.app.store.write_text(f"games/{label}.pgn", game.g.pgn(tags))
        score = "draw" if o["draw"] else "win" if o["won"] else "loss"
        counted = len(game.g.moves) >= 2
        if counted:
            pr.game_result(0.5 if o["draw"] else 1.0 if o["won"] else 0.0, spec["elo"])
        pr.played[label] = {"score": score, "elo": spec["elo"], "t": time.time(), "why": o["why"], "goal": spec.get("goal", ""),
                            "check": spec.get("check"), "me": game.me, "times": game.times, "hints": game.hints_used, "accuracy": None,
                            "skip": game.n_line}
        pr.active()
        line = "well played"
        if no:
            met = goal_met(spec.get("check"), game.g, game.me, [], game.times, score) if spec.get("gate") else True
            if met is False:
                pr.save()
                line = "not yet — the same game once more"     # (it stays open: the run gives it again)
            else:
                pr.mark_done(pr.day, f"game{no}")
        else:
            pr.save()
        self._ends(line)

    def _review_game(self, label, day=None, key=None):
        pr = self.pr
        rec = pr.played.get(label)
        text = self.app.store.read_text(f"games/{label}.pgn")
        try:
            if not rec or not text:
                raise ValueError("no game")
            tags, g = B.read_pgn(text)
        except ValueError:
            if key:
                pr.defer(key)           # (a game that cannot be read cannot be reviewed: not today)
                self.start()
            return

        def finished(summary):
            rec["accuracy"] = summary.get("accuracy")
            rec["classes"] = summary.get("classes")
            rec["takeaway"] = summary.get("takeaway", "")
            for i, m in enumerate(summary.get("moments", ())):
                if m.get("unique") and m.get("best"):
                    pr.own_puzzle(label, i, m["fen"], m["best"], int(pr.puzzle["r"]))
            if day is not None:
                pr.mark_done(day, key)
            else:
                pr.save()
            self._ends("game reviewed")

        self.app.push(Review(label, tags, g, rec.get("me", 0), "the review", spec=rec, done=finished, saved=None))


class Quiet(Screen):
    """One quiet line where the Start screen's first line stands, centred, held a moment or until a key; then the Start screen."""
    bare = True

    def __init__(self, line):
        self.line = line
        self.t0 = time.monotonic()

    def tick(self, now):
        if now - self.t0 >= HOLD:
            self.app.pop()
            return None
        return self.t0 + HOLD

    def full(self, cols, rows):
        return [(max(0, (rows - 3) // 2), max(0, (cols - len(self.line)) // 2), [(self.line, MUTED)])]     # (the Start line's place)

    def key(self, name):
        self.app.pop()

    def click_cell(self, row, col):
        self.app.pop()


def _clean_spec(spec):
    """A spec read back from a file: checked for what a Game needs."""
    if not isinstance(spec, dict) or not isinstance(spec.get("fen"), str) or spec.get("colour") not in (0, 1) or not isinstance(spec.get("elo"), int):
        raise ValueError("no game")
    clock = spec.get("clock")
    if clock is not None and not (isinstance(clock, (list, tuple)) and len(clock) == 2):
        spec["clock"] = None
    spec.setdefault("title", "a game")
    return spec

"""kawa-chess: the loop. One thread, nothing polled: keys, the engine's lines and timers wake it."""
import fcntl
import os
import re
import selectors
import signal
import sys
import time
import traceback

from art import Art, BoardView, MARGIN
from engine import Engine
from store import Store
from term import ACCENT, MUTED, ON_SELECT, SELECT, Term, Wakeups
from ui import POINTER, Hits, Layout, load_icons, span_len, wrap

HOME = os.path.expanduser("~")
DATA = os.path.join(os.environ.get("XDG_DATA_HOME") or os.path.join(HOME, ".local/share"), "fedokawaii/chess")
CONFIG = os.path.join(os.environ.get("XDG_CONFIG_HOME") or os.path.join(HOME, ".config"), "fedokawaii")
STATE = os.path.join(os.environ.get("XDG_STATE_HOME") or os.path.join(HOME, ".local/state"), "fedokawaii/chess")


def current_mood():
    """dark or light, as the desktop's theme says (colors.sh); foot's own report keeps it after that."""
    try:
        with open(os.path.join(CONFIG, "current/colors.sh"), encoding="utf-8") as f:
            m = re.search(r"^THEME=(\w+)", f.read(), re.M)
        return m[1] if m and m[1] in ("dark", "light") else "dark"
    except OSError:
        return "dark"


class Screen:
    """What fills the window: says what the board shows, what the panel says, what keys do."""
    app = None

    bare = False       # (True: the whole window is the screen's own, no board: full() draws it, click_cell() answers the mouse)

    def board(self):
        """(squares, marks, arrows, flipped) or None to leave the board as it stands."""
        return None

    def full(self, cols, rows):
        """A bare screen's lines: [(row, column, spans)] on the cell grid of the whole window."""
        return []

    def click_cell(self, row, col):
        pass

    def hover_cell(self, row, col):
        """True when the screen looks different with the pointer there."""
        return False

    def panel(self, w, h):
        """A list of lines of spans (or Rows), at most h long."""
        return []

    def key(self, name):
        pass

    def text(self, chars):
        pass

    def paste(self, text):
        pass

    def click(self, sq):
        pass

    def click_row(self, index):
        pass

    def tick(self, now):
        """Something timed; returns when it next wants waking (monotonic seconds), or None."""
        return None

    def focus(self, on):
        pass

    def leave(self):
        pass


class Drag:
    """A man held by the pointer: he leaves his square once it has moved, and is drawn under it on the board's own ground."""

    def __init__(self, sq, piece):
        self.sq = sq
        self.parts = [(piece, sq, sq)]
        self.started = False
        self.ground = None
        self.last = None             # (where the last frame drew him)
        self.at = None               # (where the pointer last was, in the picture's pixels)


class App:
    def __init__(self):
        self.term = Term()
        self.art = Art(DATA)
        self.store = Store(STATE)
        self.engine = Engine()
        self.mood = current_mood()
        self.layout = None
        self.view = None
        self.stack = []
        self.dirty = True
        self.fresh = True            # (the whole window to draw)
        self.quit = False
        self.focused = True
        self.rows_at = {}            # panel row on the screen → index in the screen's panel lines
        self.hits_at = {}            # panel row on the screen → what a click on its keys or tabs is (ui.Hits)
        self.tracing = bool(os.environ.get("KAWA_CHESS_TRACE"))
        self.pic_key = None          # the picture shown in the board's place, if any
        self.drag = None             # (a man held by the pointer)
        self.bare_of = None
        self.was_bare = False        # (the window was a bare screen's: the board is to be drawn again when it ends)

    # ── the screens ──────────────────────────────────────────────────────────────────────────
    @property
    def screen(self):
        return self.stack[-1] if self.stack else None

    def push(self, screen):
        screen.app = self
        self.stack.append(screen)
        self.touch()

    def pop(self):
        s = self.stack.pop()
        s.leave()
        if not self.stack:
            self.quit = True
        else:
            shown = getattr(self.stack[-1], "on_show", None)
            if shown:
                shown()
        self.touch()

    def replace(self, screen):
        s = self.stack.pop()
        s.leave()
        screen.app = self
        self.stack.append(screen)
        self.touch()

    def touch(self):
        self.dirty = True

    def trace(self, *words):
        """For the tests' scripted player: what is on the board, in words (KAWA_CHESS_TRACE=FILE)."""
        path = os.environ.get("KAWA_CHESS_TRACE")
        if path:
            with open(path, "a", encoding="utf-8") as f:
                f.write("\t".join(str(w) for w in words) + "\n")

    # ── drawing ──────────────────────────────────────────────────────────────────────────────
    def relayout(self):
        t = self.term
        self.layout = Layout(t.cols, t.rows, t.cw, t.ch)
        flipped = self.view.flipped if self.view else False
        self.pic_key = None
        self.drag = None
        if self.layout.small:
            self.view = None
        else:
            self.view = BoardView(self.art, self.layout.scale, self.mood, t.cw, t.ch, flipped)
        self.fresh = True
        self.touch()

    def palette(self):
        return self.art.pal[self.mood]

    def render(self):
        t = self.term
        self.dirty = False
        if self.fresh:
            t.clear()
            self.fresh = False
            if self.view:
                self.view.redraw_all()
        lay = self.layout
        s = self.screen
        if s is not None and s.bare:
            # (the whole window is the screen's own: no board, no panel; a sixel left under it goes with the clear)
            if not self.was_bare or s is not self.bare_of:      # (another bare screen: what the last one drew goes)
                self.was_bare = True
                self.bare_of = s
                t.clear()
            for row, col, spans in s.full(t.cols, t.rows):
                t.text(row, col, spans, max(0, t.cols - col))
            t.flush()
            return
        if self.was_bare:
            self.was_bare = False
            t.clear()
            self.pic_key = None
            if self.view:
                self.view.redraw_all()
        if lay.small:
            self._too_small()
            t.flush()
            return
        if s is None:
            return
        # (a picture in the board's place — the year's scroll — and the board again: each whole at once, S225.18)
        pic = s.picture(self.view) if hasattr(s, "picture") else None
        if pic is not None:
            key, canvas = pic
            if key != self.pic_key:
                self.pic_key = key
                t.picture(lay.row, lay.col, canvas.sixel(self.palette()))
        else:
            if self.pic_key is not None:
                self.pic_key = None
                self.view.redraw_all()
            b = s.board()
            if b is not None:
                squares, marks, arrows, flipped = b
                self.view.turn_over(flipped)
                self.view.coords = not getattr(s, "plain", False)
                self.view.set(squares, marks, arrows, hide={self.drag.sq} if self.drag and self.drag.started else None)
            self._send_board()
            self._drag_frame()
        self._draw_panel(s)
        t.flush()

    def _send_board(self):
        for x, y, six in self.view.pictures(self.palette()):
            self.term.picture(self.layout.row + y // self.term.ch, self.layout.col + x // self.term.cw, six)

    def _draw_panel(self, s):
        lay, t = self.layout, self.term
        lines = s.panel(lay.pw, lay.ph)
        self.rows_at = {}
        self.hits_at = {}
        cur = getattr(s, "cursor", None)
        for i in range(lay.ph):
            row = lay.pr + i
            if i < len(lines):
                ln = lines[i]
                if hasattr(ln, "spans"):
                    self.rows_at[row] = i
                    sel = cur == i
                    # (the cursor's column before the content, the pointer there, and one beyond it: §7)
                    spans = ln.spans(lay.pw, sel)
                    if sel:
                        spans = [(POINTER, ACCENT, SELECT), *spans, (" ", ON_SELECT, SELECT)]
                    else:
                        spans = [" ", *spans, " "]
                    t.text(row, lay.pc - 1, spans, lay.pw + 2)
                    continue
                if isinstance(ln, Hits):
                    self.hits_at[row] = ln.hits
                if self.tracing and span_len(ln) > lay.pw:
                    self.trace("cut", type(s).__name__, lay.pw, "".join(x if isinstance(x, str) else x[0] for x in ln))
                t.text(row, lay.pc - 1, [" ", *ln], lay.pw + 2)
            else:
                t.text(row, lay.pc - 1, [], lay.pw + 2)

    def _too_small(self):
        t = self.term
        msg = wrap(f"this window is {t.cols} by {t.rows}: chess needs {Layout.MIN_W} by {Layout.MIN_H}", max(1, t.cols - 2))
        for i, line in enumerate(msg[:t.rows]):
            t.text(i, 1, [(line, MUTED)])
        for i in range(len(msg), t.rows):
            t.text(i, 0, [])

    # ── a man held by the pointer ─────────────────────────────────────────────────────────────
    def _moving_frame(self, an, places):
        """One picture: the box round the man's old and new places."""
        v = self.view
        S = v.S
        xs = [p[0] for p in places] + [p[0] for p in an.last]
        ys = [p[1] for p in places] + [p[1] for p in an.last]
        x0, y0, x1, y1 = min(xs), min(ys), max(xs) + S, max(ys) + S
        cw, ch = v.cw, v.ch
        fx0, fy0 = x0 // cw * cw, y0 // ch * ch
        fx1, fy1 = min(v.size, -(-x1 // cw) * cw), min(v.size, -(-y1 // ch) * ch)
        part = an.ground.crop(fx0, fy0, fx1 - fx0, fy1 - fy0)
        for (piece, _a, _b), (x, y) in zip(an.parts, places, strict=True):
            v.art.put(part, piece, v.s, x - fx0, y - fy0)
        return [(fx0, fy0, part.sixel(self.palette()))]

    def _drag_frame(self):
        """The ground as it stands and the man on it, again: the board changed under him, or the pointer moved."""
        d = self.drag
        if d is None or not d.started or d.at is None or self.view is None:
            return
        v = self.view
        d.ground = v.under()
        x = min(max(0, d.at[0] - v.S // 2), v.size - v.S) // v.s * v.s
        y = min(max(0, d.at[1] - v.S // 2), v.size - v.S) // v.s * v.s
        if d.last is None:
            d.last = [(x, y)]
        for fx, fy, data in self._moving_frame(d, [(x, y)]):
            self.term.picture(self.layout.row + fy // self.term.ch, self.layout.col + fx // self.term.cw, data)
        d.last = [(x, y)]
        self.term.flush()

    def _drag_begin(self, s, sq):
        hand = getattr(s, "hand", None)
        self.drag = None
        if hand is not None and hand.pos is not None and hand.picked == sq:
            self.drag = Drag(sq, hand.pos.b[sq])

    def _drag_stop(self):
        """Let go of him where he is: his place comes back from the board at the next frame."""
        d, self.drag = self.drag, None
        if d is not None and d.started and d.last and self.view:
            self.view.hide = set()
            self.view.dirty += [(x, y, self.view.S, self.view.S) for x, y in d.last]
            self.touch()
        return d

    def _drag_to(self, cx, cy):
        d = self.drag
        d.at = (cx, cy)
        if not d.started:
            if self.view.at(cx, cy) == d.sq:
                return
            d.started = True           # (out of his square: from here on he is in the hand, and the board redraws without him)
            self.touch()
            return
        self._drag_frame()

    def _drag_end(self, s, cx, cy):
        d = self._drag_stop()
        if d is None or not d.started:
            return
        sq = self.view.at(cx, cy)
        if sq is not None and sq != d.sq:
            s.click(sq)
        self.touch()

    # ── events ───────────────────────────────────────────────────────────────────────────────
    def on_event(self, ev):
        s = self.screen
        kind = ev[0]
        if kind == "eof":
            self.quit = True
        elif kind == "mood":
            if ev[1] != self.mood:
                self.mood = ev[1]
                self.pic_key = None
                if self.view:
                    self.view.redraw_all()
                self.touch()
        elif kind == "focus":
            self.focused = ev[1]
            if s:
                s.focus(ev[1])
            self.touch()
        elif s is None or self.layout is None or (self.layout.small and not s.bare):
            if kind == "key" and ev[1] in ("esc", "ctrl-c", "ctrl-d"):
                self.quit = True
        elif kind == "key":
            self._drag_stop()
            if ev[1] == "ctrl-c":
                self.quit = True
                return
            s.key(ev[1])
            self.touch()
        elif kind == "text":
            self._drag_stop()
            s.text(ev[1])
            self.touch()
        elif kind == "paste":
            s.paste(ev[1])
            self.touch()
        elif kind == "tab" and hasattr(s, "go_tab"):     # (a click from a line just replaced: nothing)
            s.go_tab(ev[1])
            self.touch()
        elif kind == "mouse":
            self._mouse(s, ev)

    def _mouse(self, s, ev):
        _, what, btn, x, y = ev
        t, lay = self.term, self.layout
        # (foot's pixels count from the first cell's corner, from 1)
        px, py = max(0, x - 1), max(0, y - 1)
        if s.bare:
            row, col = py // t.ch, px // t.cw
            if what == "down" and btn == 0:
                s.click_cell(row, col)
                self.touch()
            elif what == "move" and s.hover_cell(row, col):
                self.touch()
            return
        if what == "wheel":
            if hasattr(s, "wheel"):
                s.wheel(-1 if btn == 0 else 1)
                self.touch()
            return
        cx, cy = px - lay.col * t.cw, py - lay.row * t.ch
        if what == "up":
            if self.drag is not None:
                self._drag_end(s, cx, cy)
            return
        if what == "move" and self.drag is not None:
            if btn == 0:
                self._drag_to(cx, cy)
                return
            self._drag_stop()          # (the button let go somewhere it could not be heard)
        if what == "down" and btn == 0:
            self._drag_stop()
            sq = self.view.at(cx, cy)
            if sq is not None:
                s.click(sq)
                self._drag_begin(s, sq)
                self.touch()
                return
            row, col = py // t.ch, px // t.cw
            i = self.rows_at.get(row)
            if i is not None and lay.pc - 1 <= col <= lay.pc + lay.pw:
                s.click_row(i)
                self.touch()
                return
            for first, end, event in self.hits_at.get(row, ()):
                if first <= col - lay.pc < end:
                    self.on_event(event)
                    return
        elif what == "move" and hasattr(s, "hover"):
            row, col = py // t.ch, px // t.cw
            i = self.rows_at.get(row)
            if i is not None and lay.pc - 1 <= col <= lay.pc + lay.pw:
                s.hover(i)
                self.touch()

    def run(self):
        term = self.term
        wake = Wakeups(term)
        sel = selectors.DefaultSelector()
        sel.register(term.fd_in, selectors.EVENT_READ, "term")
        sel.register(wake.r, selectors.EVENT_READ, "wake")
        engine_fd, engine_gen = None, 0
        term.enter()
        self.relayout()
        try:
            while not self.quit and self.stack and not term.gone:
                if (self.engine.fileno(), self.engine.generation) != (engine_fd, engine_gen):
                    if engine_fd is not None:
                        sel.unregister(engine_fd)
                    engine_fd, engine_gen = self.engine.fileno(), self.engine.generation
                    if engine_fd is not None:
                        sel.register(engine_fd, selectors.EVENT_READ, "engine")
                now = time.monotonic()
                wait = 5.0
                scr = self.screen
                due = scr.tick(now) if scr else None
                if self.screen is not scr:          # (the screen ended itself: the one that follows is woken at once, for its own timers)
                    due = now
                if self.dirty:
                    self.render()
                if due is not None:
                    wait = max(0.0, min(wait, due - now))
                if not self.engine.idle():
                    wait = min(wait, 1.0)
                if term.buf:
                    wait = min(wait, 0.3)
                for key, _ in sel.select(wait):
                    what = key.data
                    if what == "term":
                        for ev in term.read():
                            self.on_event(ev)
                    elif what == "wake":
                        for sig in wake.take():
                            if sig in (signal.SIGTERM, signal.SIGHUP):
                                self.quit = True
                            elif sig == signal.SIGWINCH or sig == signal.SIGCONT:
                                if term.measure() or sig == signal.SIGCONT:
                                    self.relayout()
                    elif what == "engine":
                        self.engine.on_input()
                now = time.monotonic()
                self.engine.tick(now)
                if term.buf:
                    for ev in term.stale():
                        self.on_event(ev)
        finally:
            for s in reversed(self.stack):
                try:
                    s.leave()
                except Exception:
                    self.store.note_crash(traceback.format_exc())
            self.stack.clear()
            self.engine.stop_process()
            term.leave()


def check():
    """--check: what kawa-chess needs, looked at: its files, Stockfish, a legal move from it."""
    bad = []
    for f in ("inks.txt", "pieces.txt"):
        if not os.path.isfile(os.path.join(DATA, f)):
            bad.append(f"no {f} in {DATA}")
    import shutil
    if not shutil.which("stockfish"):
        bad.append("no stockfish on PATH")
    for line in bad:
        print(f"kawa-chess: {line}", file=sys.stderr)
    return 1 if bad else 0


def main(argv):
    if "--check" in argv:
        return check()
    if "--window" in argv:
        return in_window(argv)
    if "-h" in argv or "--help" in argv:
        print(sys.modules["__main__"].__doc__)
        return 0
    if not (os.isatty(0) and os.isatty(1)):
        print("kawa-chess: run it in a terminal (or with --window)", file=sys.stderr)
        return 2
    os.makedirs(STATE, exist_ok=True)
    lock = os.open(os.path.join(STATE, "lock"), os.O_CREAT | os.O_RDWR, 0o600)
    try:
        fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except OSError:                  # (one sitting at a time: two would write over each other's progress)
        print("\n  chess is already open in another window")
        time.sleep(2)
        return 0
    load_icons(os.path.join(CONFIG, "icons.sh"))
    app = App()
    from home import Home
    app.push(Home())
    try:
        app.run()
    except Exception:
        app.store.note_crash(traceback.format_exc())
        raise
    return 0


def in_window(_argv):
    """A foot window of its own, its paper 20 at the sides as every text screen's (§7): on the whole screen its paper (1028 px high) leaves the board and its frame (962) 33
    above and below: 26 and the picture's own 7 over the frame, 49 rows of 20, 22 under them."""
    os.execvp("kawa-term", ["kawa-term", "--app", "kawa-chess", "chess", "--pad", "20x26x20x22", os.path.abspath(sys.argv[0])])


__all__ = ["App", "Screen", "MARGIN", "DATA"]

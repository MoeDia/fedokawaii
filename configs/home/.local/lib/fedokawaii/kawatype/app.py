"""app.py — kawa-typing's screens (S234.4): the Start screen (`day N of T` and one key), a lesson at its work, the one
quiet line at its end. The run chooses everything (plan(), Session): what to type, how long, when it ends; every
measure is kept in store.py and chooses the next, none is shown. Text is foot's own cells in the palette's numbers,
so it follows a theme switch by itself; the finger line is a picture (canvas.py) repainted as the theme changes.
docs/design-system.md §7 is the grammar of all of it.
"""
import json
import math
import os
import re
import signal
import sys
import time
import traceback

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))   # (the one tile writer, keytile.py, S246.2)
import keytile
from . import art, canvas, course, keys, metrics, store, term
from .term import Flags, Focus, Key, Mood, Mouse, Pasted, Resize

# the palette's numbers (screen.sh): foot holds them for both moods
ACCENT, ON_ACCENT, EDGE, EDGE2, ACCENT_TEXT, MUTED, FAINT, STRONG, SELECT, ON_SELECT = 16, 17, 18, 19, 20, 21, 22, 23, 24, 25
OFF = '\x1b[0m'
DAY_MINUTES = course.DAY_MINUTES
HESITATE = 0.9          # (no key for this long: the next key's cap shows over its finger, S91)
WIDEST = 60             # (the column's width where the keyboard does not set it)
TEXT_LINES = 5          # (the text in view at most: the line just typed, the one under way, three to come)
FEED_RATE, FEED_SECONDS = 42.0, 0.16   # (the paper feeding a line: a spring with no overshoot)
BEAD = '\U000FF00E'                         # a heading's rule (§7): a bead every other column, the last on the last
MILESTONES = (50, 75, 90, 100, 120)
MODIFIERS = ('lshift', 'rshift', 'lctrl', 'rctrl', 'lalt', 'ralt', 'lsuper', 'rsuper')
TRIES = 3               # (a lesson not passed this often in one session: the session ends, it waits for tomorrow)
QUIET_HOLD = 1.5        # (the end's line stays this long, or until a key)
QUIET_GUARD = 0.35      # (the fingers still going: a key this soon after the end asks for nothing)
WELL = 'well typed. see you tomorrow.'
ENOUGH = 'that is enough for today. it will be here tomorrow.'


def fg(n):
    return f'\x1b[38;5;{n}m'


def load_icons():
    path = os.path.join(os.environ.get('XDG_CONFIG_HOME') or os.path.expanduser('~/.config'), 'fedokawaii', 'icons.sh')
    out = {}
    try:
        with open(path, encoding='utf-8', errors='replace') as f:
            for m in re.finditer(r"^ICON_([A-Z_0-9]+)=\$'((?:\\x[0-9a-f]{2})+)'", f.read(), re.M):
                out[m[1]] = bytes.fromhex(m[2].replace('\\x', '')).decode()
    except OSError:
        pass
    return out


def seals_for(wpm, acc, low, goal):
    """the table of docs/learn/typing/curriculum.md: 0 not passed, 1–5, 6 the gold seal (kept, never shown: it opens the next)"""
    if acc < 97 or wpm < low:
        return 0
    if wpm >= goal * 1.5 and acc >= 100:
        return 6
    if wpm >= goal:
        return 5 if acc >= 99 else 4
    span = goal - low
    return 3 if wpm >= low + span * 2 / 3 else 2 if wpm >= low + span / 3 else 1


def plain(s):
    return re.sub(r'\x1b\[[0-9;:<=>?]*[A-Za-z]', '', s)


def width(s):
    """cells of a line (an icon is drawn across two, but takes one: it overflows into the space after it)"""
    return len(plain(s))


def beads(n):
    """a rule n columns long (§7, screen.sh screen_rule): a bead every other column, the last on its last column"""
    return ''.join(BEAD if (n - 1 - i) % 2 == 0 else ' ' for i in range(n))


def tile(key):
    """a key (§7 Keys, screen.sh screen_tile): whole cells of Sumi Icons Term, U+FF001, U+FF000 + each letter's ASCII
    code, U+FF002 — its frame, lip and letters one ink, muted, no fill"""
    return fg(MUTED) + keytile.tile([ord(c) for c in key]) + OFF


def plan(app):
    """what comes next: a run left under way; the first minute; the day's warm-up; a lesson; the day's test"""
    st = app.store
    d = st.load_resume()
    if d.get('run') and d['run'].get('pos') if isinstance(d.get('run'), dict) else False:
        return 'resume', str(d.get('title') or 'go on'), d
    if st.progress['baseline'] is None:
        return 'baseline', 'one minute, the way you type now', None
    day = st.day()
    if not day['warm'] and sum(v[0] for v in st.keys['keys'].values()) >= 300:
        return 'warmup', 'warm up, your weakest keys', None
    if st.minutes_today() >= DAY_MINUTES and not day['test']:
        return 'test', 'the day\'s test, one minute', None
    have = st.progress['lessons']
    for i, les in enumerate(course.LESSONS):
        got = have.get(les.id)
        if not got or (les.goal and got['seals'] < 1):
            return 'lesson', les.title, i
    return 'practice', 'your weakest keys', None


def start(app, what):
    """the screen plan() named: the lesson, at its work"""
    kind, _, arg = what
    if kind == 'resume':
        return resumed(app, arg) or start(app, plan(app))   # (what was kept is gone now: the plan goes on from there)
    if kind == 'lesson':
        return open_lesson(app, arg)
    if kind == 'baseline':
        return LessonScreen.free(app, 'baseline')
    if kind == 'warmup':
        return LessonScreen.free(app, 'warmup')
    if kind == 'test':
        return LessonScreen.free(app, 'test', 60, day_test=True)
    return LessonScreen.free(app, 'weak')


def resumed(app, d):
    """the lesson a kill, a reboot or Esc left; None if what was kept cannot be used. (Only a course's lesson is kept: a
    practice run or a test is a thing of the moment, and a kept one would be measured over a lie)"""
    try:
        run = metrics.Run.restored(d['run'])
        i = d['index']
        if type(i) is int and 0 <= i < len(course.LESSONS) and course.LESSONS[i].id == d.get('lesson'):
            return LessonScreen(app, i, resume=run)
    except (KeyError, TypeError, ValueError, AttributeError, IndexError, OverflowError):
        pass
    app.store.clear_resume()
    return None


def open_lesson(app, i):
    """a lesson: where it was left, if it was; else from its start"""
    d = app.store.load_resume()
    if d.get('index') == i and d.get('lesson') == course.LESSONS[i].id:
        screen = resumed(app, d)
        if screen:
            return screen
    return LessonScreen(app, i)


def at_word(s, w):
    """s in w cells: cut at a word, never an ellipsis (docs/design-system.md §2); a single word too long loses its end"""
    if len(s) <= w:
        return s
    return s[:w + 1].rsplit(' ', 1)[0][:w] if w > 0 else ''


def wrap(text, w):
    """the text's lines at w columns, at words: [(start, end)], '\\n' ending its line; a word too long is cut"""
    lines = []
    i, n = 0, len(text)
    w = max(w, 4)
    while i < n:
        end = min(i + w, n)
        nl = text.find('\n', i, end + 1)
        if nl >= 0:
            lines.append((i, nl + 1))
            i = nl + 1
            continue
        if end >= n:
            lines.append((i, n))
            break
        sp = text.rfind(' ', i, end + 1)
        if sp > i:
            lines.append((i, sp + 1))
            i = sp + 1
        else:
            lines.append((i, end))
            i = end
    return lines or [(0, 0)]


class App:
    def __init__(self, tty, args):
        self.t = tty
        self.args = args
        self.store = store.Store()
        self.icons = load_icons()
        self.dark = self._read_mood()
        self.releases = False            # (the terminal tells releases: rollover, anchors)
        self.focused = True
        self.screen = None
        self.size = (80, 24, 8, 20)
        self.seed = args.get('seed')
        self.attempt = 0
        self.alive = True
        self.session = Session(self, once=True)    # (the Start screen opens each one, a file or --lesson is the one step)

    def icon(self, name):
        return self.icons.get(name, '·')

    @staticmethod
    def _read_mood():
        path = os.path.join(os.environ.get('XDG_CONFIG_HOME') or os.path.expanduser('~/.config'), 'fedokawaii', 'current', 'colors.sh')
        try:
            with open(path) as f:
                return 'THEME=light' not in f.read(200)
        except OSError:
            return True

    def rng(self):
        self.attempt += 1
        return course.fresh(None if self.seed is None else self.seed + self.attempt)

    # ── the loop ─────────────────────────────────────────────────────────────
    def run(self, first):
        self.t.start()
        self.size = self.t.size()
        self.go(first)
        while self.alive:
            timeout = self.screen.wait()
            for ev in self.t.read(timeout):
                self.event(ev)
                if not self.alive:
                    break
            self.screen.tick(time.monotonic())
            self.t.flush()

    def go(self, screen):
        self.screen = screen
        self.t.write('\x1b[0m\x1b[2J')
        self.t.mouse_on(screen.wants_mouse)
        screen.layout()
        screen.draw()
        self.t.flush()

    def event(self, ev):
        if isinstance(ev, Resize):
            self.size = self.t.size()
            self.t.write('\x1b[0m\x1b[2J')
            self.screen.layout()
            self.screen.draw()
        elif isinstance(ev, Mood):
            if ev.dark != self.dark:
                self.dark = ev.dark
                self.screen.remood()
        elif isinstance(ev, Focus):
            self.focused = ev.on
            self.screen.focus(ev.on)
        elif isinstance(ev, Key):
            if ev.kind == 'release':
                self.releases = True
            self.screen.key(ev)
        elif isinstance(ev, Mouse):
            self.screen.mouse(ev)
        elif isinstance(ev, Pasted):
            self.screen.pasted()
        elif isinstance(ev, Flags):
            self.releases = bool(ev.value & 2)

    def quit(self):
        self.alive = False

    def after(self, lesson_screen, passed):
        """a step is done: the next one the plan names, or the one quiet line and the Start screen again"""
        words = self.session.over(lesson_screen, passed)
        self.go(Quiet(self, words) if words else start(self, plan(self)))


class Screen:
    wants_mouse = False

    def __init__(self, app):
        self.app = app
        self.t = app.t

    def wait(self):
        return None

    def tick(self, now):
        pass

    def layout(self):
        pass

    def draw(self):
        pass

    def remood(self):
        self.t.write('\x1b[2J')
        self.layout()
        self.draw()

    def focus(self, on):
        pass

    def key(self, ev):
        pass

    def mouse(self, ev):
        pass

    def pasted(self):
        pass

    # the grammar's parts ------------------------------------------------------
    def at(self, row, col, s=''):
        """row and col from 0; what lies past the window's edge is not written (a terminal would pile it up on its last row)"""
        cols, rows = self.app.size[:2]
        if 0 <= row < rows and 0 <= col < cols:
            self.t.write(f'\x1b[{row + 1};{col + 1}H{s}')

    def heading(self, row, icon, name, x0, w):
        """a heading (§7): the icon muted, two columns, the name strong, the beads in edge2 to the last column"""
        if len(name) > w - 4:        # (never an ellipsis: cut at a word, or the name's end goes)
            name = name[:max(w - 3, 0)].rsplit(' ', 1)[0][:max(w - 4, 0)]
        s = fg(MUTED) + icon + OFF + '  ' + fg(STRONG) + name + OFF + ' '
        self.at(row, x0, s + fg(EDGE2) + beads(max(w - width(s), 0)) + OFF)


def day_of(st):
    """N: the days this app was practised, today counted (the first open is day 1: today is the day he starts), never past T"""
    return min(len(st.days() | {st.today()}), course.PLANNED_DAYS)


class Session:
    """one Start, from its first step to its quiet line. The run decides every step (plan()) and when it is over: the
    day's twenty minutes and its test done; a lesson not passed three times; a file or a named lesson, its one step"""

    def __init__(self, app, once=False):
        self.app = app
        self.once = once
        self.base = app.store.day()['seconds']      # (what the day held before this one began)
        self.tries = {}

    def over(self, ls, passed):
        """the words that end the session after a step, or '' to go on"""
        les, st = ls.lesson, self.app.store
        if self.once:
            return WELL
        if not passed:
            n = self.tries[les.id] = self.tries.get(les.id, 0) + 1
            if n >= TRIES:
                return ENOUGH
        day = st.day()
        if ls.day_test or (day['seconds'] - self.base >= DAY_MINUTES * 60 and day['test']):
            return WELL
        return ''


class Start(Screen):
    """the whole window: `day N of T`, a blank line, the Start key; nothing else (S234.4). Enter, or a click on the key,
    begins the session the run chooses; Esc leaves the app"""
    wants_mouse = True

    def __init__(self, app):
        super().__init__(app)
        self.n, self.total = day_of(app.store), course.PLANNED_DAYS
        self.line = fg(MUTED) + 'day ' + fg(STRONG) + str(self.n) + fg(MUTED) + ' of ' + fg(STRONG) + str(self.total) + OFF
        self.key_line = tile('enter') + '   ' + fg(MUTED) + 'start' + OFF
        self.hot_line = tile('enter').replace(fg(MUTED), fg(STRONG), 1) + '   ' + fg(STRONG) + 'start' + OFF
        self.hot = False        # (the pointer on the key: it in strong, as every key a click works)
        self.x = self.x1 = self.y = 0
        self.w = width(self.key_line)

    def layout(self):
        """the block, three rows, in the middle of the cell grid, the key centred; the line on the key's axis: the key's
        ink stands a quarter cell right of its cells' middle (the tile's air), so the line takes the cell that brings its
        middle nearest, its cells a quarter cell from it at most (as chess's and the lessons' Start screens)"""
        cols, rows = self.app.size[:2]
        self.x, self.y = max((cols - self.w) // 2, 0), max((rows - 3) // 2, 0)
        self.x1 = max(self.x + round((self.w + 0.5 - width(self.line)) / 2), 0)

    def draw(self):
        self.t.write('\x1b[?25l')
        self.at(self.y, self.x1, self.line)
        self.at(self.y + 2, self.x, self.hot_line if self.hot else self.key_line)

    def begin(self):
        self.app.session = Session(self.app)
        self.app.go(start(self.app, plan(self.app)))

    def key(self, ev):
        if ev.kind != 'press':
            return
        if ev.mods & term.CTRL and ev.name == 'c':
            self.app.quit()
        elif ev.mods & (term.CTRL | term.ALT | term.SUPER):
            return
        elif ev.name == 'enter':
            self.begin()
        elif ev.name == 'escape':
            self.app.quit()

    def mouse(self, ev):
        on = ev.row - 1 == self.y + 2 and self.x <= ev.col - 1 < self.x + width(self.key_line)
        if ev.kind == 'press' and ev.button == 0 and on:
            self.begin()
        elif ev.kind == 'move' and on != self.hot:
            self.hot = on
            self.draw()


class Quiet(Screen):
    """a session's end: one line in muted, in the Start screen's place, held a moment or until a key; then the Start screen"""

    def __init__(self, app, words):
        super().__init__(app)
        self.words = words
        self.opened = time.monotonic()

    def layout(self):
        cols, rows = self.app.size[:2]
        self.x, self.y = max((cols - len(self.words)) // 2, 0), max((rows - 3) // 2, 0)

    def draw(self):
        self.t.write('\x1b[?25l')
        self.at(self.y, self.x, fg(MUTED) + at_word(self.words, self.app.size[0]) + OFF)

    def wait(self):
        return max(self.opened + QUIET_HOLD - time.monotonic(), 0.0)

    def tick(self, now):
        if now - self.opened >= QUIET_HOLD:
            self.app.go(Start(self.app))

    def key(self, ev):
        if ev.kind != 'press':
            return
        if ev.mods & term.CTRL and ev.name == 'c':
            self.app.quit()
        elif time.monotonic() - self.opened >= QUIET_GUARD:   # (the fingers still going: a key past the end asks for nothing)
            self.app.go(Start(self.app))


class LessonScreen(Screen):
    wants_mouse = False

    def __init__(self, app, index=None, *, lesson=None, text=None, resume=None, day_test=False):
        super().__init__(app)
        self.day_test = day_test
        self.index = index
        self.lesson = lesson if lesson is not None else course.LESSONS[index]
        les = self.lesson
        st = app.store
        if resume is not None:
            self.run = resume
        else:
            body = text if text is not None else course.text_for(les, app.rng(), st.keys)
            self.run = metrics.Run(body, les.flow, les.limit)
        self.held = {}             # keys down now → when
        self.prev_key = None
        self.notice = ''
        self.notice_until = 0.0
        self.wrong_until = 0.0
        self.thumb = 5             # (the space bar's, this time: the other hand's than the last letter)
        self.saved_at = 0.0
        self.finished = False
        self.pacer_cell = None
        self.caps = False          # (caps lock on: every key tells it)
        self.watched = self.lesson.kind in ('sentences', 'passage') and not self.lesson.limit
        self.eye_next = 0.0        # (when the eye opens next: at random, every 40–60 s of a text)
        self.eye_open = 0.0        # (when it opened; 0: it is shut)
        self.dimmed = False        # (it was not answered: the text waits)
        self.paused_shown = False  # (the clock stopped: the eye does not open on a typist at rest)
        self.drawn_line = -1
        self.feed = None
        self.spans = []
        self.fingers = self.pic = None
        self.last_key = 0.0
        self.stale = False         # (something changed since the last frame: tick draws it, once, however many keys came)
        self.touched = set()       # (the letters to paint again)
        self.want_save = False
        self.painted_wrong = set()
        self.clean = 0             # (keys since the last slip)
        self.save_resume()

    @classmethod
    def free(cls, app, what, arg=None, day_test=False, title=None):
        """from the practice tab, or a file: no lesson's seals, measured all the same"""
        rng = app.rng()
        st = app.store
        limit = None
        kind = what
        known = 'abcdefghijklmnopqrstuvwxyz'
        title = title or {'weak': 'your weakest keys', 'words': 'plain words', 'passage': 'a passage', 'warmup': 'warm up, your weakest keys'}.get(what, what)
        if what == 'weak':
            text = ' '.join(course.pick_words(known, rng, '', 60, course.weakness(st.keys)))
        elif what == 'warmup':
            done = [les for les in course.LESSONS if les.id in st.progress['lessons']]
            known = ''.join(c for c in (done[-1].known if done else known) if c.isalpha() and c.islower()) or known
            text = ' '.join(course.pick_words(known, rng, '', 45, course.weakness(st.keys)))
        elif what == 'words':
            top = course.words()[:200]
            text = course.fill(top, 300, rng)
        elif what == 'passage':
            text = course.passages()[rng.randrange(len(course.passages()))]
        elif what == 'code':
            blocks = course.code_blocks()[arg]
            start = rng.randrange(len(blocks))
            text = '\n'.join(blocks[(start + i) % len(blocks)] for i in range(3))
            title = arg
        elif what == 'test':
            limit = arg
            top = course.words()[:300]
            text = course.fill(top, arg * 30 + 100, rng)
            title = f'test, {arg} seconds'
        elif what == 'baseline':
            limit = 60
            top = course.words()[:200]
            text = course.fill(top, 1500, rng)
            title = 'one minute, the way you type now'
        else:          # a file of your own
            text = arg
        lesson = course.Lesson(f'free.{what}', 8, kind, title, '', '', 0, 0, True, len(text), limit, None)
        return cls(app, None, lesson=lesson, text=text, day_test=day_test)

    # ── its place on the screen ──────────────────────────────────────────────
    def layout(self):
        """S91: one calm block, centred: the text, the row of words, air, the finger line (art.Fingers). The board's
        width is the column (×2, or ×1 in a small window); the text's picture starts one cell left of it, so the
        caret, a thin line in the air before a letter, has room before a line's first letter too"""
        cols, rows, cw, ch = self.app.size
        self.rows_n = rows
        room = max(cols - 4, 1)
        k = next((k for k in (2, 1) if art.KEY_W * k <= room * cw), 0)
        self.scale = k
        self.letters = art.Letters(k or 1)
        lw, lh = self.letters.w, self.letters.h
        self.pic_w = math.ceil(art.KEY_W * k / cw)
        self.W = self.pic_w or min(room, WIDEST)
        self.x0 = (cols - self.W) // 2
        self.tw_px = art.KEY_W * k if k else min(self.W * cw, 76 * lw)
        self.chars = max(self.tw_px // lw, 1)
        self.fingers = art.Fingers(self.app.dark) if k else None
        strip = math.ceil(self.fingers.h * k / ch) if k else 0
        space = rows - 4                   # (rows 3 to the last but one: under the heading and its air, over the foot's air)

        def text_rows(n):
            return math.ceil(n * lh / ch)
        n = TEXT_LINES
        while n > 1 and text_rows(n) + 1 + (strip and strip + 1) > space:
            n -= 1
        if strip and text_rows(n) + 2 + strip > space:     # (no room for the line: the row of words names the finger)
            self.fingers, strip = None, 0
            n = TEXT_LINES
            while n > 1 and text_rows(n) + 1 > space:
                n -= 1
        self.lines_n = n
        self.back = 1 if n >= 3 else 0      # (the line just typed stays in view, above the one under way)
        block = text_rows(n) + 1 + (strip and strip + 1)
        self.text_y = 3 + max(space - block, 0) // 2
        self.notice_y = self.text_y + text_rows(n)
        self.strip_y = self.notice_y + 2
        self.text_x = self.x0
        self.lx = cw                        # (the letters' left edge on the text's picture: one cell in)
        self.tp_x = self.text_x - 1
        self.notice_w = self.W - 3
        self.tp = canvas.Picture(self.tw_px + self.lx, n * lh, (cw, ch))
        # (a window that cannot hold one letter shows none: a sixel past the last row would scroll the screen)
        self.text_fits = self.tp_x >= 0 and self.text_y + math.ceil(self.tp.h / ch) <= rows and self.tp_x + math.ceil(self.tp.w / cw) <= cols
        self.spans = wrap(self.run.text, max(self.chars - 1, 1))     # (its last space or Enter has a whole letter's room)
        self.drawn_line = -1
        self.feed = None
        self.caret_px = None
        self.pic = None
        self.strip_state = None
        if self.fingers:
            self.pic = canvas.Picture(art.KEY_W * k, self.fingers.h * k, (cw, ch))
            self.pic_x, self.pic_y = self.x0, self.strip_y
            self.apply_keys(send=False)

    def line_of(self, pos):
        lo, hi = 0, len(self.spans) - 1
        while lo < hi:
            mid = (lo + hi) // 2
            if pos >= self.spans[mid][1]:
                lo = mid + 1
            else:
                hi = mid
        return lo

    # ── the words ────────────────────────────────────────────────────────────
    def paint_letter(self, i, place=None):
        """the character at position i as it stands now (S91): typed in the text's ink, to come quiet; a wrong one keeps
        its letter over a thin accent line; the pacer's a quiet line. The caret is not the letter's: paint_caret"""
        place = place or self.place_of(i)
        if not place:
            return
        r = self.run
        c = r.text[i]
        shown = '↵' if c == '\n' else c
        ink = art.INK
        quiet = art.quiet_ink(self.app.dark)
        if self.dimmed:
            cell = self.letters.cell(shown, ink['edge2'])
        elif i < r.pos:
            got = r.got.get(i)
            if got is None or got == c:
                cell = self.letters.cell(shown, ink['text'] if c != '\n' else quiet)
            else:
                cell = self.letters.cell(shown, ink['text'], 0, ink['accent'])
        elif i == self.pacer_cell:
            cell = self.letters.cell(shown, quiet, 0, ink['edge2'])
        else:
            cell = self.letters.cell(shown, quiet)
        self.tp.spans(place[0], place[1], cell)

    def paint_caret(self):
        """a thin line in the accent, the letter's height, in the air just before the next letter; steady (S91: calm)"""
        r, k = self.run, self.letters.k
        old = self.caret_px
        at = None
        if not r.done and not self.dimmed and self.app.focused:
            p = self.place_of(r.pos)
            if p:
                at = (p[0] - k, p[1] + 3 * k)       # (the em's rows, 3 to 16: clear of the underline)
        if old and old != at:
            self.tp.fill(old[0], old[1], k, 14 * k, 0)
        if at:
            self.tp.fill(at[0], at[1], k, 14 * k, art.INK['accent'])
        self.caret_px = at

    def place_of(self, pos):
        """where position pos lies on the text's picture"""
        line = self.line_of(pos)
        k = line - self.drawn_line + self.back
        if not 0 <= k < self.lines_n:
            return None
        return self.lx + (pos - self.spans[line][0]) * self.letters.w, k * self.letters.h

    def draw_text(self, force=False):
        r = self.run
        line = self.line_of(min(r.pos, len(r.text) - 1))
        if line != self.drawn_line or force:
            if self.drawn_line >= 0 and line == self.drawn_line + 1 and self.lines_n > 1:
                self.feed = ([bytes(row) for row in self.tp.rows], time.monotonic())   # (the paper feeds: what it was, and since when)
            self.drawn_line = line
            self.tp.clear()
            for k in range(self.lines_n):
                n = line + k - self.back
                if 0 <= n < len(self.spans):
                    a, b = self.spans[n]
                    for i in range(a, b):
                        self.paint_letter(i, (self.lx + (i - a) * self.letters.w, k * self.letters.h))
            self.caret_px = None

    def send_text(self):
        """the text, or on its way up a line: a spring, no overshoot, whole pixels, the old page leaving over the top"""
        tp = self.tp
        pal = art.PALETTE[self.app.dark]
        final = None
        if self.feed:
            old, t0 = self.feed
            t = time.monotonic() - t0
            left = round(self.letters.h * (1 + FEED_RATE * t) * math.exp(-FEED_RATE * t))
            if left <= 0 or t >= FEED_SECONDS:
                self.feed = None
                tp.touch_tiles()
            else:
                final = tp.rows
                h = self.letters.h
                tp.rows = [old[y + h - left] if y < left else final[y - left] for y in range(len(final))]
                tp.touch_tiles()
        if self.text_fits:
            self.t.write(tp.send(self.tp_x + 1, self.text_y + 1, pal))
        if final is not None:
            tp.rows = final

    def render(self, now):
        """what the keys since the last frame changed, drawn once: a burst of keys is one frame, never a queue of them"""
        if not self.stale:
            return
        self.stale = False
        r = self.run
        self.draw_text()
        for i in self.touched:
            if i < len(r.text):
                self.paint_letter(i)
        self.touched.clear()
        if not r.done:
            self.paint_letter(r.pos)
        self.paint_caret()
        self.apply_keys()
        if not self.notice and (not self.fingers or r.correct + r.wrong <= 1):
            self.draw_notice()
        self.send_text()

    # ── the keyboard and the hands ───────────────────────────────────────────
    def wanted(self):
        """the keys the next character takes: [(key, finger)]"""
        r = self.run
        if r.done:
            return []
        if self.caps:
            return [('caps', 0)]
        if self.eye_open:
            return [('tab', 0)]
        anchor = self.anchor()
        if anchor and anchor not in self.held:
            return [(anchor, keys.PLACE[anchor][3])]
        return keys.needs(r.text[r.pos], self.thumb)

    def anchor(self):
        """the key this lesson has held down, once the terminal tells releases"""
        return self.lesson.extra if self.lesson.kind == 'anchor' and self.app.releases else None

    def apply_keys(self, send=True):
        """the finger line as the next key wants it: its fingers lit, and its key-cap while he hesitates (or the board)"""
        f = self.fingers
        if not f:
            return
        lit = dict(self.wanted())
        r = self.run
        cap = bool(lit) and (r.first is None or time.monotonic() - self.last_key > HESITATE)
        state = (tuple(sorted(lit.items())), cap)
        if state == self.strip_state:
            return
        self.strip_state = state
        f.lit, f.cap = lit, cap
        f.paint(self.pic, self.scale)
        if send:
            self.t.write(self.pic.send(self.pic_x + 1, self.pic_y + 1, art.PALETTE[self.app.dark]))

    # ── drawing ──────────────────────────────────────────────────────────────
    def draw_heading(self):
        self.heading(1, self.app.icon('KEYBOARD'), self.lesson.title, self.x0, self.W)

    def plain_words(self):
        """what the row under the text says when nothing is wrong: a meet names its fingers until the first key; a
        window too small for the keyboard always names the next finger"""
        r = self.run
        if self.lesson.kind == 'meet' and r.pos == 0 and r.correct + r.wrong == 0:
            named = [f'{c} {keys.NAMES[keys.needs(c)[0][1]]}' for c in self.lesson.keys if keys.needs(c)]
            home = 'feel the bumps on f and j.  ' if self.lesson.id == 'home.fj.meet' else ''
            return home + '   '.join(named)
        if not self.fingers and not r.done:
            need = keys.needs(r.text[r.pos], self.thumb)
            if need:
                return keys.NAMES[need[0][1]] + (' and ' + keys.NAMES[need[1][1]] if len(need) > 1 else '')
        return ''

    def draw_notice(self):
        if self.notice_y >= self.rows_n:
            return
        self.at(self.notice_y, self.x0, '\x1b[0m' + ' ' * self.W)
        if self.eye_open:             # (the eye before anything else that wants this row: it must be seen)
            self.draw_eye()
        elif self.notice:
            self.at(self.notice_y, self.text_x, fg(ACCENT_TEXT) + self.app.icon('CROSS') + OFF + '  ' + at_word(self.notice, max(self.notice_w, 0)))
        else:
            self.at(self.notice_y, self.text_x, fg(MUTED) + at_word(self.plain_words(), max(self.notice_w + 3, 0)) + OFF)

    def say(self, words, now, secs=2.0):
        if words != self.notice:
            self.notice = words
            self.draw_notice()
        self.notice_until = now + secs

    def draw(self):
        self.t.write('\x1b[?25l')
        self.draw_heading()
        self.draw_notice()
        if self.pic:
            self.strip_state = None
            self.apply_keys(send=False)
            self.pic.touch_all()
            self.t.write(self.pic.send(self.pic_x + 1, self.pic_y + 1, art.PALETTE[self.app.dark]))
        self.drawn_line = -1
        self.draw_text()
        self.paint_caret()
        self.tp.touch_all()
        self.send_text()

    # ── time ─────────────────────────────────────────────────────────────────
    def wait(self):
        if self.feed:
            return 0.012
        if self.notice or self.wrong_until or self.lesson.kind == 'pacer' and self.run.first is not None:
            return 0.08
        if self.run.limit and self.run.first is not None:
            return 0.25
        if self.fingers and self.fingers.lit and not self.fingers.cap and self.app.focused:
            return 0.1                                 # (the key-cap's moment: HESITATE after the last key)
        return 0.25 if self.app.focused else None     # (a pause seen, the key-cap's moment)

    def tick(self, now):
        if self.finished:
            return
        if self.notice and now >= self.notice_until:
            self.notice = ''
            self.draw_notice()
        if self.wrong_until and now >= self.wrong_until:
            self.wrong_until = 0.0
            if self.fingers and self.fingers.wrong:
                if not self.app.releases:      # (no release will ever come for it)
                    for name in self.fingers.wrong:
                        self.held.pop(name, None)
                self.fingers.wrong = set()
                self.stale = True
        r = self.run
        if r.limit and r.first is not None:
            if r.expired(now):
                self.finish(now)
                return
        if self.lesson.kind == 'pacer' and r.first is not None:
            self.draw_pacer(now)
        if r.first is not None and not r.done:
            self.paused_shown = r.hold or now - r.last > metrics.PAUSE     # (the eye waits for a typist at work)
        if self.watched:
            self.tick_eye(now)
        if self.feed:
            self.stale = True
        if self.fingers and self.fingers.lit and not self.fingers.cap and now - self.last_key > HESITATE:
            self.stale = True
        self.render(now)
        if self.want_save:
            self.want_save = False
            self.t.flush()           # (the key's frame first: the disk never holds it up)
            self.save_resume(now)

    def tick_eye(self, now):
        """Yechiam 2003's signal: open at random; answered by its key within 2 s, or the text waits, dimmed"""
        if not self.eye_next:
            if self.run.first is not None:
                self.eye_next = now + self.eye_gap()
            return
        if not self.eye_open and now >= self.eye_next and not self.paused_shown and self.notice_y < self.rows_n:
            self.eye_open = now
            self.draw_notice()
            self.stale = True
        elif self.eye_open and not self.dimmed and now - self.eye_open > 2:
            self.dimmed = True
            self.run.pause()
            self.redraw_text()

    def eye_gap(self):
        return self.app.args.get('eye') or self.app.rng().uniform(40, 60)

    def draw_eye(self):
        """on the row between the text and the keyboard, where looking down at the keys misses it"""
        cw, ch = self.app.size[2:]
        pic = canvas.Picture(40, ch, (cw, ch))
        art.paint_eye(pic, 0, max((ch - 18) // 2, 0), 2, self.app.dark)
        self.t.write(pic.send(self.text_x + 1, self.notice_y + 1, art.PALETTE[self.app.dark]))
        self.at(self.notice_y, self.text_x + math.ceil(40 / cw) + 1, fg(STRONG) + 'tab' + OFF)

    def redraw_text(self):
        self.drawn_line = -1
        self.stale = True

    def draw_pacer(self, now):
        goal = self.lesson.goal or 40
        at = min(int(goal * 5 / 60 * self.run.active(now)), len(self.run.text) - 1)
        if at == self.pacer_cell:
            return
        old, self.pacer_cell = self.pacer_cell, at
        if old is not None:
            self.touched.add(old)
        self.touched.add(at)
        self.stale = True

    def focus(self, on):
        if not on:
            self.run.pause()
            self.held.clear()
            if self.fingers:
                self.fingers.wrong = set()
            self.want_save = True
        self.stale = True

    # ── input ────────────────────────────────────────────────────────────────
    def key(self, ev):
        now = ev.t
        name = ev.name
        if name == 'caps':                 # (the key itself turns it, before its own report says so)
            if ev.kind == 'press':
                self.caps = not self.caps
                self.stale = True
        elif bool(ev.mods & term.CAPS) != self.caps:
            self.caps = bool(ev.mods & term.CAPS)
            self.stale = True
        if ev.kind == 'release':
            self.held.pop(name, None)
            self.app.releases = True
            self.run.releases = True
            if self.fingers:
                self.fingers.wrong.discard(name)
            self.stale = True
            return
        if ev.mods & (term.CTRL | term.ALT | term.SUPER) and name not in MODIFIERS:
            if ev.mods & term.CTRL and name == 'c':
                self.leave()
                self.app.quit()
            return
        if name == 'escape':
            self.leave()
            self.app.go(Start(self.app))
            return
        if ev.kind == 'repeat':
            if name == 'backspace':
                self.erase(now)
            return
        if name in MODIFIERS or name == 'caps':
            self.held[name] = now
            self.stale = True
            return
        if name in ('up', 'down', 'left', 'right', 'home', 'end', 'pageup', 'pagedown', 'insert', 'delete', 'other'):
            return
        if name == 'backspace':
            self.erase(now)
            return
        if name == 'tab':
            if self.eye_open:
                self.eye_open = 0.0
                self.eye_next = now + self.eye_gap()
                self.draw_notice()
                if self.dimmed:
                    self.dimmed = False
                    self.redraw_text()
                self.stale = True
            return
        if self.dimmed:
            return
        anchor = self.anchor()
        if anchor:
            if name == anchor:
                self.held[name] = now
                self.stale = True
                return
            if anchor not in self.held:
                self.say(f'hold {anchor} down with the other hand', now)
                return
        ch = '\n' if name == 'enter' else ev.text
        if not ch:
            return
        if ev.mods & term.CAPS:
            self.say('caps lock is on', now)
            return
        if not ch[0].isascii():
            self.say('the keyboard is not in english: alt + shift', now)
            return
        self.typed(ch[0], name, now)

    def typed(self, ch, name, now):
        r = self.run
        if r.expired(now):       # (past the clock: the test is over, this key is not part of it)
            self.finish(now)
            return
        self.touched.add(r.pos)
        rolled = bool(self.prev_key) and self.prev_key in self.held
        self.last_key = now
        ok = r.press(ch, now, rolled)
        self.app.store.mark_day()
        self.prev_key = name
        self.held[name] = now
        self.clean = self.clean + 1 if ok else 0
        want_shift = next((k for k, _ in keys.needs(ch) if k in ('lshift', 'rshift')), None)
        if ok and want_shift and want_shift not in self.held and any(s in self.held for s in ('lshift', 'rshift')):
            r.shift_slips += 1
            self.say(f'the {"right" if want_shift == "rshift" else "left"} shift for that one', now)
        if ok and name in keys.PLACE and keys.PLACE[name][3] != 5:
            self.thumb = 5 if keys.PLACE[name][3] < 5 else 4
        if not ok and self.fingers is not None and name in keys.PLACE:
            self.fingers.wrong.add(name)
            self.wrong_until = now + 0.18
        if not self.app.releases:
            self.held.pop(name, None)
        if r.flow and not r.done and r.text[r.pos - 1] == '\n':
            r.skip_indent()
        if r.done:
            self.finish(now)
            return
        self.stale = True
        if now - self.saved_at > 2.0 or r.text[r.pos - 1] == ' ':
            self.want_save = True

    def erase(self, now):
        r = self.run
        at = r.pos
        if r.backspace(now):
            self.touched.add(at)
            self.stale = True

    def pasted(self):
        self.say('pasted text is not typed', time.monotonic())

    # ── kept, finished, left ─────────────────────────────────────────────────
    def landmark(self, wpm, acc):
        """a test or a check that passed a mark for the first time: kept (the crossover: touch typing past his old way,
        Yechiam 2003), never said"""
        p = self.app.store.progress
        if self.lesson.kind not in ('test', 'check') or acc < 97:
            return
        if p['baseline'] and wpm > p['baseline']:
            p['crossed'] = True
        for m in MILESTONES:
            if wpm > m > p['mark']:
                p['mark'] = m

    def save_resume(self, now=None):
        """a course's lesson under way, kept (from its first key: opening another lesson takes nothing away). --trace, for
        its tests: any run, as it stands, in a file of theirs"""
        self.saved_at = now if now is not None else time.monotonic()
        snap = {'lesson': self.lesson.id, 'index': self.index, 'title': self.lesson.title, 'kind': self.lesson.kind, 'run': self.run.snapshot()}
        if self.index is not None and self.run.pos:
            self.app.store.save_resume(snap)
        trace = self.app.args.get('trace')
        if trace:
            with open(trace + '.tmp', 'w') as f:
                json.dump(snap, f)
            os.replace(trace + '.tmp', trace)

    def leave(self):
        """Esc: a lesson is kept, to go on from later; a practice run ends here (the day it was practised is kept too)"""
        self.save_resume()
        self.app.store.save()

    def finish(self, now):
        self.finished = True
        st = self.app.store
        r = self.run
        les = self.lesson
        wpm, raw, acc = r.net(now), r.raw(now), r.accuracy()
        secs = r.minutes(now) * 60
        st.learn(r.samples)
        st.add_time(secs)
        seals = seals_for(wpm, acc, les.low, les.goal) if les.goal else 0
        if self.index is not None:
            d = st.progress['lessons'].setdefault(les.id, {'seals': 0, 'best': 0.0, 'tries': 0})
            d['tries'] += 1
            d['seals'] = max(d['seals'], seals if les.goal else 0)
            d['best'] = max(d['best'], wpm)
        day = st.day()
        if les.kind == 'baseline':
            st.progress['baseline'] = round(wpm, 1)
        elif les.kind == 'warmup':
            day['warm'] = True
        elif self.day_test:
            day['test'] = True
        cons = r.consistency()
        roll = r.rollover()
        self.landmark(wpm, acc)
        rec = {'d': int(time.time()), 'l': les.id, 'k': les.kind, 'w': round(wpm, 2), 'r': round(raw, 2), 'a': round(acc, 2), 's': round(secs, 2)}
        if cons is not None:
            rec['c'] = round(cons, 1)
        if roll is not None:
            rec['o'] = round(roll, 1)
        st.append_history(rec)
        if self.index is not None:
            st.clear_resume()
        st.save()
        self.app.after(self, not les.goal or seals > 0)


HELP = """kawa-typing — touch typing, finger by finger, to 100 words a minute and past it: a terminal program, the next key's
finger lit on a line of ten dots under the text (Super+U → typing).

    kawa-typing            the Start screen: Enter begins today's practice, the run chooses all of it
    kawa-typing FILE       types a file of your own (code, notes, anything)
    kawa-typing --course   the lessons, as a table

In a lesson: Esc leaves it (it is kept, to go on from later), Backspace corrects (from the sentences on).
Everything it keeps: ~/.local/state/fedokawaii/typing. The method and its sources: docs/learn/typing/."""


def main(argv):
    args = {}
    path = None
    it = iter(argv)
    for a in it:
        if a in ('-h', '--help'):
            print(HELP)
            return 0
        if a == '--course':
            for i, les in enumerate(course.LESSONS):
                print(f'{i + 1:3}  {course.STAGE_NAMES[les.stage]:16} {les.kind:10} {les.low:3} {les.goal:3}  {les.title}')
            return 0
        if a == '--trace':                    # (for its tests: the run under way, kept in this file)
            args['trace'] = next(it, '')
        elif a == '--seed' or a == '--eye':   # (for its tests: the words drawn; the eye's opening, in seconds)
            try:
                args[a[2:]] = int(next(it))
            except (StopIteration, ValueError):
                print(f'kawa-typing: {a} N', file=sys.stderr)
                return 2
        elif a == '--lesson':
            try:
                args['lesson'] = course.BY_ID[next(it)]
            except (StopIteration, KeyError):
                print('kawa-typing: --lesson ID (kawa-typing --course lists them, ids in course.py)', file=sys.stderr)
                return 2
        elif a.startswith('-'):
            print(f'kawa-typing: no option {a}', file=sys.stderr)
            return 2
        else:
            path = a
    if not sys.stdin.isatty() or not sys.stdout.isatty():
        print('kawa-typing: a terminal app: run it in one', file=sys.stderr)
        return 1
    if not os.environ.get('TERM', '').startswith('foot'):
        print('kawa-typing: it draws in the desktop\'s terminal (foot): the keyboard and the words are pictures', file=sys.stderr)
        return 1
    tty = term.Term()
    app = App(tty, args)

    def leave(*_):     # (the window closed, or asked to end: what is kept is kept)
        app.alive = False
        tty.poke()
    signal.signal(signal.SIGTERM, leave)
    signal.signal(signal.SIGHUP, leave)
    for sig in (signal.SIGINT, signal.SIGQUIT, signal.SIGTSTP):   # (those keys are keys here, even as raw mode comes and goes)
        signal.signal(sig, signal.SIG_IGN)
    text = None
    if path:
        try:
            with open(path, encoding='utf-8', errors='replace') as f:
                text = f.read(20000)
        except OSError as e:
            print(f'kawa-typing: {path}: {e.strerror}', file=sys.stderr)
            return 1
        text = ''.join(c for c in text.replace('\r\n', '\n').replace('\t', '    ') if c == '\n' or (c.isascii() and c.isprintable())).strip()
        if not text:
            print(f'kawa-typing: {path}: nothing in it to type', file=sys.stderr)
            return 1
    if not app.store.first_only():
        print('kawa-typing: it is open in another window', file=sys.stderr)
        time.sleep(2)      # (long enough to be read, in a window of its own)
        return 1
    rc = 0
    try:
        if path:        # (the one step: its quiet line, then the Start screen)
            first = LessonScreen.free(app, 'file', text, title=os.path.basename(path))
        elif 'lesson' in args:
            first = open_lesson(app, args['lesson'])
        else:
            first = Start(app)
        app.run(first)
        app.store.save()
    except EOFError:
        app.store.save()
    except Exception:   # (the terminal goes back as it was, whatever happened; what happened goes to a file)
        tty.stop()
        try:
            with open(os.path.join(app.store.dir, 'crash.log'), 'a') as f:
                f.write(time.strftime('%F %T\n') + traceback.format_exc() + '\n')
        except OSError:
            pass
        print('kawa-typing: it broke: the details are in ' + os.path.join(app.store.dir, 'crash.log'), file=sys.stderr)
        rc = 1
    finally:
        tty.stop()
    return rc

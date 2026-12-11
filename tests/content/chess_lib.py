"""What the chess tests share: a throw-away home with the app's files, kawa-chess in a pty, a player that reads the
position from the app's own files and answers through the keyboard."""
import json
import pathlib
import shutil
import sys

HERE = pathlib.Path(__file__).resolve().parent
REPO = HERE.parent.parent
LIB = REPO / "configs/home/.local/lib/fedokawaii/kawa-chess"
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(LIB))
sys.dont_write_bytecode = True
import board as B  # noqa: E402
from chess_pty import Tty  # noqa: E402


def make_home(root, mood="dark", real_engine=None, fake=True, extra=None):
    """A home in root with what theme.sh would install, and `stockfish` on PATH: a real one, or the stand-in."""
    root = pathlib.Path(root)
    home = root / "home"
    (home / ".config/fedokawaii/themes").mkdir(parents=True, exist_ok=True)
    (home / ".local/lib/fedokawaii").mkdir(parents=True, exist_ok=True)
    (home / ".local/share/fedokawaii").mkdir(parents=True, exist_ok=True)
    shutil.copytree(LIB, home / ".local/lib/fedokawaii/kawa-chess", dirs_exist_ok=True, ignore=shutil.ignore_patterns("__pycache__"))
    shutil.copytree(REPO / "configs/home/.local/share/fedokawaii/chess", home / ".local/share/fedokawaii/chess", dirs_exist_ok=True)
    shutil.copy(REPO / "configs/home/.config/fedokawaii/icons.sh", home / ".config/fedokawaii/icons.sh")
    shutil.copy(REPO / "configs/home/.config/fedokawaii/keytile.tsv", home / ".config/fedokawaii/keytile.tsv")
    shutil.copy(REPO / "configs/home/.local/lib/fedokawaii/keytile.py", home / ".local/lib/fedokawaii/keytile.py")
    for m in ("dark", "light"):
        shutil.copytree(REPO / "configs/home/.config/fedokawaii/themes" / m, home / ".config/fedokawaii/themes" / m, dirs_exist_ok=True)
    cur = home / ".config/fedokawaii/current"
    if cur.is_symlink():
        cur.unlink()
    cur.symlink_to(f"themes/{mood}")
    bindir = root / "bin"
    bindir.mkdir(exist_ok=True)
    sf = bindir / "stockfish"
    if sf.exists() or sf.is_symlink():
        sf.unlink()
    if real_engine:
        sf.symlink_to(real_engine)
    elif fake:
        sf.write_text(f'#!/bin/sh\nexec python3 -I -B {HERE}/fake_stockfish.py "$@"\n')
        sf.chmod(0o755)
    env = {"HOME": str(home), "PATH": f"{bindir}:/usr/bin:/bin", "TERM": "foot", "LANG": "C.UTF-8",
           "XDG_RUNTIME_DIR": str(root), "DBUS_SESSION_BUS_ADDRESS": f"unix:path={root}/nobus",
           "KAWA_CHESS_LIB": str(LIB), "KAWA_CHESS_TRACE": str(root / "trace"), "PYTHONDONTWRITEBYTECODE": "1"}
    env.update(extra or {})
    return home, env


def open_app(env, cols=126, rows=33, mood="dark"):
    t = Tty(["python3", "-I", "-B", str(REPO / "bin/kawa-chess")], cols=cols, rows=rows, env=env, mood=mood)
    t.env = env
    t.settle()
    return t


def state(home):
    return pathlib.Path(home) / ".local/state/fedokawaii/chess"


def crash_text(home):
    p = state(home) / "crash.log"
    return p.read_text() if p.exists() else ""


def current(home):
    try:
        return json.loads((state(home) / "current.json").read_text())
    except (OSError, ValueError):
        return None


def position_of(saved):
    """The position of a saved game."""
    pos = B.Position(saved["spec"]["fen"])
    for u in saved["moves"]:
        pos.push(B.from_uci(u))
    return pos


LEVELS = (440, 500, 550, 650, 750, 850, 950, 1050, 1150, 1250, 1320, 1400, 1500, 1600, 1700, 1800, 1900, 2000, 2200, 2500, 2750)


def plan_to(home, day, kind, extra=None):
    """The progress of a day in which `kind` is the next open item of the plan: everything before it done (what the run
    gives at Start is then that item). Returns the item's key."""
    import course as C
    import lesson as L
    lib = L.Library(str(pathlib.Path(home) / ".local/share/fedokawaii/chess/lessons.txt"))
    course = C.Course(lib)
    done, key = {}, None
    for it in course.items(day):
        if it.kind == kind:
            key = it.key
            break
        done[f"{day}/{it.key}"] = "x"
    st = state(home)
    st.mkdir(parents=True, exist_ok=True)
    rec = {"day": day, "items": done}
    rec.update(extra or {})
    (st / "progress.json").write_text(json.dumps(rec))
    return key


def start(t, pump=0.5):
    """The Start key: what the run chooses begins (S234.4)."""
    t.send("\r")
    t.pump(pump)


def start_free_game(t, colour=0, level_steps=0):
    """A game of any strength and either colour, as the run would begin one: its record written where a game left open
    is kept (current.json), Start pressed. The level: the first of the ladder, moved by steps."""
    home = pathlib.Path(t.env["HOME"])
    level = LEVELS[max(0, min(len(LEVELS) - 1, level_steps))]
    spec = {"title": "a free game", "goal": "", "fen": B.START, "line": [], "colour": colour, "elo": level, "clock": [10, 0],
            "hints": 3, "threats": False, "opponent": "Stockfish", "no": None}
    st = state(home)
    st.mkdir(parents=True, exist_ok=True)
    (st / "current.json").write_text(json.dumps({"spec": spec, "moves": [], "clock": [600.0, 600.0], "times": [], "hints_used": 0}))
    start(t, 0.4)


# ── a whole game by the keyboard alone (S90.3): the player's mind, then its hands on the arrows ──────────────────
def _material(pos, side):
    return sum(B.VALUE[p & 7] for p in pos.b if p and p >> 3 & 1 == side and p & 7 != B.KING)


def _leaf(pos, me):
    """After their reply: material, and against a bare king the box the rook or queen leaves it, our king near."""
    v = 100 * (_material(pos, me) - _material(pos, 1 - me))
    if _material(pos, 1 - me) == 0:
        k, heavy = {}, []
        for q in range(64):
            p = pos.b[q]
            if p and p & 7 == B.KING:
                k[p >> 3 & 1] = q
            elif p and p >> 3 & 1 == me and p & 7 in (B.ROOK, B.QUEEN):
                heavy.append(q)
        kf, kr = k[1 - me] % 8, k[1 - me] // 8
        area = 64
        for q in heavy:
            f, r = q % 8, q // 8
            w = 8 if f == kf else (f if kf < f else 7 - f)
            h = 8 if r == kr else (r if kr < r else 7 - r)
            area = min(area, w * h)
        near = max(abs(kf - k[me] % 8), abs(kr - k[me] // 8))
        v -= 10 * area + 4 * near
    return v


def _search(pos, me, depth, a, b):
    """Negamax over the plies left: a mate is worth more the sooner it comes."""
    moves = pos.legal()
    side = 1 if pos.turn == me else -1
    if not moves:
        return -(10**6 + depth) if pos.in_check() else 0
    if depth == 0:
        return side * _leaf(pos, me)
    for m in moves:
        pos.push(m)
        v = -_search(pos, me, depth - 1, -b, -a)
        pos.pop()
        if v > a:
            a = v
            if a >= b:
                break
    return a


def mating_move(pos, seen, rng):
    """Mate when there is one; never a stalemate; the best of the worst reply, ties broken by chance."""
    me = pos.turn
    bare = _material(pos, 1 - me) == 0
    depth = 2 if bare else 1
    best, bs = None, None
    for m in pos.legal():
        pos.push(m)
        s = -_search(pos, me, depth, -10**7, 10**7) + (-40 if pos.fen().split()[0] in seen else 0) + rng.random()
        pos.pop()
        if bs is None or s > bs:
            best, bs = m, s
    return best


ARROW = {"up": "\x1b[A", "down": "\x1b[B", "right": "\x1b[C", "left": "\x1b[D"}


def walk(t, frm, to):
    """The board's cursor from one square to another, a key a square (White's view)."""
    df, dr = to % 8 - frm % 8, to // 8 - frm // 8
    for _ in range(abs(df)):
        t.send(ARROW["right" if df > 0 else "left"])
        t.pump(0.02)
    for _ in range(abs(dr)):
        t.send(ARROW["up" if dr > 0 else "down"])
        t.pump(0.02)


def play_by_arrows(t, home, rng, plies=400):
    """Plays White to the game's end with arrows and Enter only: the cursor wakes on the last move's square (e2 at
    first), walks to the man, Enter picks him up, walks to the square, Enter puts him down (a promotion: Enter again,
    the queen). Returns (moves played, moves the app did not take), or None if the game outlived `plies`."""
    seen, mine, lost = set(), 0, 0
    for _ in range(plies):
        saved = None
        for _ in range(100):                          # (its turn: the engine's answer, at most 10 s)
            saved = current(home)
            if saved is None or position_of(saved).turn == saved["spec"]["colour"]:
                break
            t.pump(0.1)
        if saved is None:
            return mine, lost
        pos = position_of(saved)
        if not pos.has_legal():
            return mine, lost
        seen.add(pos.fen().split()[0])
        m = mating_move(pos, seen, rng)
        home_sq = B.from_uci(saved["moves"][-1]) >> 6 & 63 if saved["moves"] else B.sq_of("e2")
        t.send(ARROW["left"])                         # (the first arrow only wakes the cursor where it rests)
        for frm, to in ((home_sq, m & 63), (m & 63, m >> 6 & 63)):
            walk(t, frm, to)
            t.send("\r")
            t.pump(0.03)
        if m >> 12:
            t.send("\r")
        for _ in range(30):                           # (kept once the move is played)
            t.pump(0.05)
            after = current(home)
            if after is None or len(after["moves"]) > len(saved["moves"]):
                mine += 1
                break
        else:
            lost += 1
            t.send("\x1b")
            t.pump(0.1)              # (Esc lets go of what is in hand)
    return None

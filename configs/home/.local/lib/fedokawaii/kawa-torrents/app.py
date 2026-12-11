"""The window: one screen (docs/design-system.md §7 Torrents) — the heading, the search line while finding, the list on a
pitch of two lines (a row and a line of air), the keys on the last line.

The list is the downloads, or a search's results until Esc. The window holds nothing of its own but a search's
results: closing it stops no download. The clipboard is read once, as the window opens (a magnet there is offered on
one line), and never again unless Ctrl+V asks. Column 0 of the screen is the cursor's, column 1 the content's first;
nothing is ever cut with "…", a name ends at a word.
"""
import fcntl
import json
import os
import re
import selectors
import signal
import socket
import subprocess
import sys
import threading
import time

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))   # (the one tile writer, keytile.py, S246.2)
import common
import keytile
from common import cells, cut, reading, size, speed
from term import ACCENT, EDGE2, FAINT, MUTED, ON_SELECT, SELECT, STRONG, Term

PITCH = 2                                          # a row and a line of air: the band covers the row's own line
NAME_AT, MIN_NAME = 4, 12                          # the names' column (the icons' at 1), and the least it keeps
GAP = 3                                            # the one gutter, between every two columns (S246.7)
PIPS_W = 10                                        # the pips, two a cell: ten cells, the same on every row
STATE_W = 18                                       # the state's one column, right-aligned: "could not reach it" is the longest
PCT_W = 4                                          # how far, right-aligned: "100%"
GROUPS = (("active", ("downloading", "finding", "asking", "checking", "moving", "failed")), ("waiting", ("queued", "paused")),
          ("done", ("done",)))                     # the downloads' groups, each under its label (S246.7)
INSET = 1                                          # the values end at most a column in from the content's last (§7 Row)
BEAD = "\U000ff00e"                                # a heading's rule (§7): a bead every other column
_ICON = re.compile(r"^ICON_([A-Z0-9_]+)=\$'((?:\\x[0-9a-f]{2})+)'", re.M)
STATE = {"done": "finished", "downloading": "finding"}   # the words a row's state is said in (else the engine's own)
POINTER, CARET = "\U000ff011", "\U000ff012"           # the one pointer and the one caret (§7), in the accent
# the box you type in (S246.6: the lock's, screen.sh screen_read; art/icons.txt U+FF082 on): the top's corner, stair, line,
# stair, corner; the bottom's the same; its two walls
FIELD_T = ("\U000ff082", "\U000ff084", "\U000ff083", "\U000ff085", "\U000ff086")
FIELD_B = ("\U000ff089", "\U000ff08b", "\U000ff08a", "\U000ff08c", "\U000ff08d")
FIELD_L, FIELD_R = "\U000ff087", "\U000ff088"
PIP_ON, PIP_OFF = "\U000ff00f", "\U000ff010"           # a level's pips (§4 Meter), two a cell


def field_rule(pieces, cols, ink):
    """The box's top or bottom row (S246.6), the window's width: its corners, the stair in the cells beside them, the line."""
    return [(pieces[0] + pieces[1] + pieces[2] * max(0, cols - 4) + pieces[3] + pieces[4], ink)]


def load_icons():
    path = os.path.join(common.HOME, ".config/fedokawaii/icons.sh")
    try:
        with open(path, encoding="utf-8") as f:
            text = f.read()
    except OSError:
        return {}
    return {n: bytes(int(h, 16) for h in e.split("\\x")[1:]).decode("utf-8") for n, e in _ICON.findall(text)}


class Line:
    """The search line: what is typed, and where."""

    def __init__(self):
        self.text, self.at = "", 0

    def key(self, name):
        t, a = self.text, self.at
        if name == "left":
            self.at = max(0, a - 1)
        elif name == "right":
            self.at = min(len(t), a + 1)
        elif name in ("home", "ctrl-a"):
            self.at = 0
        elif name in ("end", "ctrl-e"):
            self.at = len(t)
        elif name == "backspace" and a:
            self.text, self.at = t[:a - 1] + t[a:], a - 1
        elif name == "delete":
            self.text = t[:a] + t[a + 1:]
        elif name == "ctrl-u":
            self.text, self.at = t[a:], 0
        elif name == "ctrl-w":
            b = t[:a].rstrip()
            b = b[:b.rfind(" ") + 1]
            self.text, self.at = b + t[a:], len(b)
        elif name == "space":
            self.put(" ")

    def put(self, s):
        s = common.safe(s)
        self.text = self.text[:self.at] + s + self.text[self.at:]
        self.at += len(s)

    def view(self, w):
        """What fits in W columns around the cursor, and the cursor's column in it."""
        t, a = self.text, self.at
        if cells(t) < w:
            return t, cells(t[:a])
        start = 0
        while cells(t[start:a]) >= w:
            start += 1
        out, used = [], 0
        for c in t[start:]:
            if used + common.width_of(c) > w:
                break
            out.append(c)
            used += common.width_of(c)
        return "".join(out), cells(t[start:a])


class App:
    def __init__(self, first_links=()):
        self.t = Term()
        self.ic = load_icons()
        self.quit = False
        self.sock = None
        self.inbuf = b""
        self.n = 0
        self.waiting = {}                          # n → what to do with the answer
        self.rows = {}                             # what the engine says: id → its row
        self.synced = False
        self.connected = False
        self.tried = 0.0
        self.first_links = list(first_links)
        self.first_view = False
        self.view = "downloads"                    # or "results": a search's, until Esc
        self.on_line = False                       # the keyboard on the search line
        self.cursor = None                         # the id of the row the cursor is on
        self.coming = None                         # a row added a moment ago, still on its way
        self.at = 0                                # the cursor's place in the list (kept when its row goes)
        self.top = 0
        self.moved = False                         # the cursor moved by a key since the search began
        self.touched = False                       # a key has been pressed
        self.offer = None                          # the clipboard's magnet links, as the window opened
        self.confirm = None                        # the row asked about: "remove …? y n"
        self.saying = ""                           # a word said, until the next key
        self.query = Line()
        self.results = {}
        self.pending = 0                           # sites still to answer
        self.search_id = 0
        self.search_err = ""
        self.key = None
        self.prowlarr_woken = False
        self.prowlarr_down = False
        self.cache = {}                            # query → (when, results)
        self.queue, self.q_lock = [], threading.Lock()
        self.wake_r, self.wake_w = os.pipe2(os.O_NONBLOCK | os.O_CLOEXEC)
        self.sel = selectors.DefaultSelector()

    # ── the engine ──────────────────────────────────────────────────────────────────────────
    def connect(self):
        self.tried = time.monotonic()
        s = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM | socket.SOCK_CLOEXEC)
        try:
            s.connect(common.SOCK)
        except OSError:
            s.close()
            # (systemd's socket not up: the session before this program was installed)
            subprocess.run(["systemctl", "--user", "start", "--no-block", "kawa-torrents.socket"], stdin=subprocess.DEVNULL,
                           stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, check=False)
            return False
        s.setblocking(False)
        self.sock, self.inbuf, self.connected = s, b"", True
        self.sel.register(s, selectors.EVENT_READ, "engine")
        self.send({"op": "hello"})
        for link in self.first_links:
            self.add_link(link, loose=True)
        self.first_links = []
        return True

    def lost(self):
        if self.sock is not None:
            self.sel.unregister(self.sock)
            self.sock.close()
        self.sock, self.connected = None, False

    def send(self, q, then=None):
        if self.sock is None:
            return
        if then is not None:
            self.n += 1
            q = {**q, "n": self.n}
            self.waiting[self.n] = then
        try:
            self.sock.setblocking(True)
            self.sock.settimeout(2)
            self.sock.sendall((json.dumps(q) + "\n").encode())
            self.sock.setblocking(False)
        except OSError:
            self.lost()

    def on_engine(self):
        try:
            data = self.sock.recv(1 << 20)
        except BlockingIOError:
            return
        except OSError:
            data = b""
        if not data:
            self.lost()
            return
        self.inbuf += data
        *lines, self.inbuf = self.inbuf.split(b"\n")
        for line in lines:
            self.on_message(json.loads(line))

    def on_message(self, m):
        if "re" in m:
            then = self.waiting.pop(m["re"], None)
            if then:
                then(m)
            return
        ev = m.get("ev")
        if ev == "rows":
            if m.get("all"):
                self.rows, self.synced = {}, True
                if self.first_view and not m["rows"] and self.offer is None and not self.touched:
                    self.to_line()                 # (nothing here yet: what you came for is the search)
                self.first_view = False
            for r in m["rows"]:
                self.rows[r["id"]] = r
            for i in m["gone"]:
                self.rows.pop(i, None)
        elif ev == "attention":                    # (a bell: foot's urgent=yes, so the bar shows which workspace holds this window)
            self.t.raw(b"\a")
        elif ev == "moved":                        # (a link's row became its torrent)
            if self.cursor == m["from"]:
                self.cursor = m["to"]

    # ── adding ──────────────────────────────────────────────────────────────────────────────
    def add_link(self, text, loose=False):
        """Every link in TEXT added. LOOSE: a line meant as a link (the command's own), so a bare hash counts too."""
        found = common.links(text, loose)
        if not found:
            self.tell("not a magnet link, a .torrent file or a link to one")
            return
        for kind, value in found:
            name = common.link_name(kind, value)
            try:
                self.send({"op": "add", **common.asking(kind, value)}, lambda m, n=name: self.added(m, n))
            except OSError as e:
                self.tell(f"{os.path.basename(value)}: {e.strerror}")
        self.to_downloads()

    def added(self, m, name):
        if m.get("err"):
            self.tell(m["err"])
            return
        self.tell(("already here: " if m.get("known") else "added: ") + name)
        if self.view == "downloads" and m.get("id"):
            self.cursor = self.coming = m["id"]

    def tell(self, words):
        self.saying = words

    def read_clipboard(self):
        """Once, as the window opens (never on the drawing's thread: an owner that hangs cannot hold up the window)."""
        def run():
            self.post(("clipboard", clipboard()))
        threading.Thread(target=run, daemon=True).start()

    def on_clipboard(self, text):
        magnets = [v for k, v in common.links(text, loose=False) if k == "magnet"]
        if magnets:
            self.offer = magnets
            if not self.touched:
                self.cursor, self.on_line = "offer", False

    def offer_shown(self):
        return self.offer is not None and self.view == "downloads" and \
            not all(common.magnet_hash(v) in self.rows for v in self.offer)

    def offer_name(self):
        return reading(common.magnet_name(self.offer[0])) if len(self.offer) == 1 else f"{len(self.offer)} magnet links"

    def paste_key(self):
        """Ctrl+V: the clipboard's magnet link added (or its .torrent's link, or its path)."""
        text = clipboard()
        if common.links(text, loose=False):
            self.add_link(text)
        else:
            self.tell("no magnet link in the clipboard")

    def on_paste(self, text):
        if self.on_line and not common.links(text, loose=False):
            self.query.put(" ".join(text.split()))
        else:
            self.add_link(text)

    # ── the search ──────────────────────────────────────────────────────────────────────────
    def post(self, item):
        with self.q_lock:
            self.queue.append(item)
        self.wake()

    def wake_prowlarr(self):
        if not self.prowlarr_woken:
            self.prowlarr_woken = True
            threading.Thread(target=self.wake_thread, daemon=True).start()

    def wake_thread(self):
        try:
            r = subprocess.run(["kawa-prowlarr", "--busy"], stdin=subprocess.DEVNULL, capture_output=True, check=False)
            self.prowlarr_down = r.returncode != 0
        except OSError:
            self.prowlarr_down = True
        if self.prowlarr_down:
            self.prowlarr_woken = False            # (the next search asks again)

    def start_search(self):
        q = " ".join(self.query.text.split())
        if not q:
            return
        self.search_id += 1
        self.results, self.search_err = {}, ""
        self.view, self.on_line, self.cursor, self.top, self.at, self.moved = "results", False, None, 0, 0, False
        if q in self.cache and time.monotonic() - self.cache[q][0] < 300:
            self.results, self.pending = dict(self.cache[q][1]), 0
            return
        self.pending = 1                           # (until the sites are known)
        self.prowlarr_down = False
        self.wake_prowlarr()
        threading.Thread(target=self.search_thread, args=(self.search_id, q), daemon=True).start()

    def search_thread(self, sid, q):
        """Prowlarr woken first if asleep (a few seconds), then each site asked on its own thread."""
        import prowlarr                            # (only now: urllib and all it brings, half the window's memory)
        if not self.key:
            self.key = prowlarr.secret()
        if not self.key:
            self.post(("search-failed", sid, "no Prowlarr key in secrets.sh: fedokawaii repair makes one"))
            return
        sites, err, end = None, "", time.monotonic() + 90
        while time.monotonic() < end:
            if self.prowlarr_down:                 # (no need to wait for what said it will not come)
                err = "Prowlarr did not start: journalctl --user -u prowlarr -e says why"
                break
            try:
                sites = prowlarr.sites(self.key)
                break
            except prowlarr.urllib.error.HTTPError as e:
                err = "Prowlarr refused the key in secrets.sh: fedokawaii repair hands it over again" if e.code == 401 else f"Prowlarr answered HTTP {e.code}"
                break
            except OSError:
                err = "Prowlarr did not start: journalctl --user -u prowlarr -e says why"
                time.sleep(0.5)
            except Exception:                      # (a JSON of another shape, an answer cut short)
                err = "Prowlarr's answer could not be read"
                break
        if sites is None:
            self.post(("search-failed", sid, err))
            return
        if not sites:
            self.post(("search-failed", sid, "Prowlarr has no sites switched on: fedokawaii repair adds the usual ones"))
            return
        self.post(("search-sites", sid, len(sites)))
        for site, _ in sites:
            threading.Thread(target=self.site_thread, args=(sid, q, site), daemon=True).start()

    def site_thread(self, sid, q, site):
        import prowlarr
        rows = []
        try:
            rows = prowlarr.search(self.key, site, q)
        except Exception:                          # (one site's trouble, whatever it is: the others' results stand,
            pass                                   # and the search still counts this site as answered)
        finally:
            self.post(("search-site", sid, q, rows))

    def on_queue(self):
        try:
            os.read(self.wake_r, 4096)
        except BlockingIOError:
            pass
        with self.q_lock:
            items, self.queue = self.queue, []
        for it in items:
            kind = it[0]
            if kind == "clipboard":
                self.on_clipboard(it[1])
            elif kind == "search-failed" and it[1] == self.search_id:
                self.search_err, self.pending = it[2], 0
            elif kind == "search-sites" and it[1] == self.search_id:
                self.pending = it[2]
            elif kind == "search-site" and it[1] == self.search_id:
                self.pending -= 1
                self.merge(it[3])
                if self.pending == 0:
                    self.cache[it[2]] = (time.monotonic(), dict(self.results))

    def merge(self, found):
        """One torrent on three sites is one row: its best-seeded telling."""
        for r in found:
            h = (r.get("infoHash") or "").lower()
            k = h or r.get("guid") or r.get("title")
            if not k:
                continue
            seeds = r.get("seeders") or 0
            if k not in self.results or seeds > self.results[k]["seeds"]:
                self.results[k] = {"id": "r:" + k, "name": reading(r.get("title") or "?"), "size": r.get("size") or 0, "seeds": seeds,
                                   "site": common.safe(r.get("indexer") or ""), "hash": h, "guid": r.get("guid") or "",
                                   "magnet": r.get("magnetUrl") or "", "download": r.get("downloadUrl") or ""}

    def add_result(self, r):
        """From the hash when there is one: no site, no Prowlarr, no waiting; else the site's link."""
        link = r["guid"] if r["guid"].lower().startswith("magnet:") else common.make_magnet(r["hash"], r["name"]) if r["hash"] else ""
        then = lambda m, n=r["name"]: self.added(m, n)   # noqa: E731
        if link:
            also = r["magnet"] if r["magnet"].lower().startswith("http") else ""
            self.send({"op": "add", "kind": "magnet", "value": link, "name": r["name"], "source": r["site"], "also": also}, then)
        else:
            self.send({"op": "add", "kind": "url", "value": r["magnet"] or r["download"], "name": r["name"], "source": r["site"]}, then)

    # ── the list ────────────────────────────────────────────────────────────────────────────
    def items(self):
        if self.view == "results":
            found = sorted(self.results.values(), key=lambda r: (-r["seeds"], r["name"]))
            if found:
                return [{"kind": "result", "id": r["id"], "row": r} for r in found]
            if self.search_err:
                return [{"kind": "failure", "word": self.search_err}]
            return [] if self.pending else [{"kind": "note", "word": "nothing found"}]
        out = [{"kind": "offer", "id": "offer"}] if self.offer_shown() else []
        for label, words in GROUPS:
            rows = [r for r in self.rows.values() if r["word"] in words or (label == "active" and not any(
                r["word"] in ws for _, ws in GROUPS))]
            rows.sort(key=(lambda r: (-r["at"], -r["added"], r["id"])) if label == "done" else (lambda r: (-r["added"], r["id"])))
            if rows:
                out += [{"kind": "label", "word": label}] + [{"kind": "row", "id": r["id"], "row": r} for r in rows]
        if self.synced and not out:
            out.append({"kind": "note", "word": "nothing yet"})
        return out

    def place(self, items, h):
        """The cursor on a row that is there (or on its way); the view where it can be seen (H items; a row first in its
        group brings its label)."""
        ids = [k for k, it in enumerate(items) if "id" in it]
        if self.view == "results" and not self.moved and ids:
            self.cursor = items[ids[0]]["id"]     # (the best seeded, while the sites still answer)
        at = next((k for k in ids if items[k]["id"] == self.cursor), None)
        if at is None and self.cursor is not None and self.cursor == self.coming and self.view == "downloads":
            return                                 # (added a moment ago: its row is on its way)
        if at is None:
            if not ids:
                self.cursor, self.top = None, 0
                return
            at = min(ids, key=lambda k: abs(k - self.at))
            self.cursor = items[at]["id"]
        self.at = at
        if self.cursor == self.coming:
            self.coming = None                     # (it came: from now on it is a row like the others)
        if h > 0:
            self.top = min(self.top, at - 1 if at and items[at - 1]["kind"] == "label" else at)
            self.top = max(self.top, at - h + 1)
        self.top = max(0, min(self.top, max(0, len(items) - max(1, h))))

    def selected(self):
        return self.rows.get(self.cursor) if self.view == "downloads" and not self.on_line else None

    # ── drawing ─────────────────────────────────────────────────────────────────────────────
    def icon(self, name):
        return self.ic.get(name, " ")

    def finding(self):
        """The search line is on the screen only while you find: the keyboard on it, or a search's results."""
        return self.on_line or self.view == "results"

    def geometry(self):
        """The list's first line, and how many items of it the window holds (a row, a group's label, each with a line of
        air; the last needs none; a blank line above the keys)."""
        top = 4 if self.finding() else 2
        h = self.t.rows - 2 - top
        return top, ((h + 1) // PITCH if h > 0 else 0)

    def draw(self):
        t = self.t
        cols, rows = t.cols, t.rows
        t.cursor = None
        if cols < 8 or rows < 2:
            t.draw([])
            return
        w = cols - 2                               # the content, from screen column 1 (the cursor's fill is 0 … cols-1)
        frame = [[] for _ in range(rows)]
        frame[0] = self.heading(w)
        top, n = self.geometry()
        items = self.items()
        if self.finding() and rows > 3:
            ink = ACCENT if self.on_line else EDGE2      # (the accent while it holds the keys, as a window's hairline)
            frame[1], frame[3] = (field_rule(p, cols, ink) for p in (FIELD_T, FIELD_B))
            frame[2] = self.search_line(w, ink)
        self.place(items, n)
        for k, it in enumerate(items[self.top:self.top + n]):
            frame[top + PITCH * k] = self.item_line(it, w)
        frame[rows - 1] = self.last_line(w)
        t.draw(frame)

    def heading(self, w):
        """The one heading (§7): the torrents' sign (the magnet) at the content's column 0 in muted, the name from column
        3 in strong, a space, then the beads in edge2 to the content's last column."""
        name = cut("torrents", max(0, w - 3))
        spans = [" ", (self.icon("MAGNET"), MUTED), "  ", (name, STRONG)]
        room = w - 3 - cells(name)
        if room >= 3:
            spans += [" ", (beads(room - 1), EDGE2)]
        return spans

    def grid(self, w):
        """The columns of every row, one set for the whole list (S246.7): from the right, a column in from the content's
        last (§7 Row), how far (PCT_W, right-aligned), the state (STATE_W, right-aligned), the pips (PIPS_W), each GAP from
        the next; the name from NAME_AT has the rest of the width, cut at a word. Narrower, the percent goes first, then
        the pips, then the state shrinks (a word that does not fit says "failed"); at last the name has the whole row; the
        name keeps MIN_NAME. Returns (name_w, pips_x, state_x, state_w, pct_x); pips_x or pct_x None: not shown; state_w 0:
        no state."""
        end = w - INSET
        if end >= NAME_AT + MIN_NAME + GAP + PIPS_W + GAP + STATE_W + GAP + PCT_W:
            pct_x = end - PCT_W
            state_x = pct_x - GAP - STATE_W
            pips_x = state_x - GAP - PIPS_W
            return pips_x - GAP - NAME_AT, pips_x, state_x, STATE_W, pct_x
        if end >= NAME_AT + MIN_NAME + GAP + PIPS_W + GAP + STATE_W:
            state_x = end - STATE_W
            pips_x = state_x - GAP - PIPS_W
            return pips_x - GAP - NAME_AT, pips_x, state_x, STATE_W, None
        sw = min(STATE_W, end - NAME_AT - MIN_NAME - GAP)
        if sw >= 10:
            return end - sw - GAP - NAME_AT, None, end - sw, sw, None
        return max(0, end - NAME_AT), None, end, 0, None

    def search_line(self, w, ink):
        """The row typed on, in its box (S246.6: the lock's — the top line on the row above, the bottom on the row under,
        drawn by draw()): its walls at the window's first and last columns in INK, the words from the third (12 px in) and
        the one caret after them (§7: U+FF012 in the accent, still; foot's own cursor hidden; no ghost words, no chevron),
        how many were found at the state's column. While the sites are asked, the hourglass stands there (nothing moves:
        S225.18)."""
        _, _, state_x, state_w, _ = self.grid(w)
        count = f"{len(self.results)} found" if self.view == "results" and self.results and not self.pending else ""
        if self.pending:
            count = self.icon("HOURGLASS")
        count_x = state_x + state_w - cells(count) if state_w >= cells(count) else w - INSET - cells(count)
        if count_x - GAP - 1 < 8:
            count = ""
        room = (count_x - GAP if count else w - INSET) - 1     # (the words from screen column 2: content column 1)
        spans, text = [(FIELD_L, ink), " "], ""
        if self.query.text and room > 1:
            text, at = self.query.view(room - 1)
            if self.on_line:          # (the caret where the next letter goes: between two letters when you walk back)
                head, used = "", 0
                for c in text:
                    if used >= at:
                        break
                    head, used = head + c, used + common.width_of(c)
                spans += [head, (CARET, ACCENT), text[len(head):]]
                text += " "
            else:
                spans.append(text)
        elif self.on_line and room > 0:
            spans.append((CARET, ACCENT))
            text = " "
        used = 2 + cells(text)
        if count:
            spans += [" " * max(0, count_x + 1 - used), (count, MUTED)]
            used = max(used, count_x + 1) + cells(count)
        return spans + [" " * max(0, w + 1 - used), (FIELD_R, ink)]

    def laid(self, spans, selected):
        """A row laid on the window, from the cursor's column to the one beyond the content. Under the cursor (§4, §7) that
        column holds the one pointer (U+FF011 in the accent), every cell the band, words with no ink of their own
        text_on_select, every other ink its own."""
        if selected:
            return [(POINTER, ACCENT, SELECT), *map(on_tint, spans), (" ", ON_SELECT, SELECT)]
        return [" ", *spans]

    def item_line(self, it, w):
        kind = it["kind"]
        if kind == "note":
            return ["     ", (cut(it["word"], w - 4), FAINT)]
        if kind == "label":                        # (§4 Section label: the word muted at the content's first column, the rule)
            word = cut(it["word"], max(0, w - 1))
            room = w - cells(word)
            return [" ", (word, MUTED)] + ([" ", (beads(room - 1), EDGE2)] if room >= 3 else [])
        if kind == "failure":
            return ["  ", (self.icon("CROSS"), STRONG), "  ", cut(it["word"], w - 4)]
        here = it["id"] == self.cursor and not self.on_line
        if kind == "offer":
            return self.laid(self.offer_spans(w, here), here)
        if kind == "result":
            return self.laid(self.result_spans(it["row"], w, here), here)
        if self.confirm == it["id"]:
            return self.laid(self.confirm_spans(it["row"], w), True)
        return self.laid(self.row_spans(it["row"], w, here), here)

    def state_icon(self, r):
        """A row's picture says its state, still (S225.18: nothing on the screen moves; it changes when the state does): in
        muted, a failure in strong. The accent is the cursor's alone."""
        w = r["word"]
        if w == "downloading":
            return "DOWNLOAD", MUTED
        if w in ("finding", "asking", "checking", "moving", "queued"):
            return "HOURGLASS", FAINT if w == "queued" else MUTED
        if w == "failed":
            return "CROSS", STRONG
        if w == "paused":
            return "PAUSE", MUTED
        return "CHECK", MUTED

    @staticmethod
    def meter(fraction, ink):
        """A level (§4 Meter): ten cells of pips, two a cell, those done lit in INK, the rest faint."""
        done = int(max(0.0, min(1.0, fraction)) * PIPS_W)
        return [(PIP_ON * done, ink), (PIP_OFF * (PIPS_W - done), FAINT)]

    def pips(self, r):
        """A row's pips: its progress, lit in the words' ink (muted while paused or stopped); none, the place left empty,
        while nothing is known (a link asked of its site, a magnet still looked for)."""
        if r["total"] and r["word"] not in ("finding", "asking"):
            return self.meter(r["done"] / r["total"], MUTED if r["word"] in ("paused", "failed") else None)
        return [" " * PIPS_W]

    @staticmethod
    def how_far(r):
        """How far, in whole per cent, never 100 before it is done; nothing while nothing is known."""
        if r["word"] == "done":
            return "100%"
        if r["total"] and r["word"] not in ("finding", "asking"):
            return f"{min(99, int(100 * r['done'] / r['total']))}%"
        return ""

    def said(self, r, room):
        """The one word a row's state column holds: the speed while bytes come (the pips and the percent show how far), else
        the state in a word ("stalled": a download with no bytes coming); a failure says what stopped it, whole when it
        fits, else "failed"."""
        word = r["word"]
        if word == "failed":
            why = (r["err"] or "failed").partition(":")[0]
            return why if cells(why) <= room else "failed"
        if word == "downloading":
            return speed(r["down"]) or ("stalled" if r["total"] else "finding")
        return STATE.get(word, word)

    def row_spans(self, r, w, here):
        """A download: its icon at column 1, its name from column 4, then the pips, the state and how far, each in one
        column down the whole list (grid), the last two right-aligned."""
        icon, ink = self.state_icon(r)
        name_w, pips_x, state_x, state_w, pct_x = self.grid(w)
        name = cut(reading(r["name"]), name_w)
        out = [" ", (self.icon(icon), None if here else ink), "  ", (name, FAINT if r["word"] == "queued" and not here else None),
               " " * (name_w - cells(name))]
        at = NAME_AT + name_w
        if pips_x is not None:
            out += [" " * (pips_x - at), *self.pips(r)]
            at = pips_x + PIPS_W
        if state_w:
            word = self.said(r, state_w)
            out += [" " * (state_x - at), (" " * (state_w - cells(word)) + word, MUTED)]
            at = state_x + state_w
        if pct_x is not None:
            out += [" " * (pct_x - at), (f"{self.how_far(r):>{PCT_W}}", MUTED)]
            at = pct_x + PCT_W
        return out + [" " * (w - at)]

    def result_spans(self, r, w, here):
        """A result: its name, its size in the pips' column where there is one (right-aligned), the seedling and how many
        share it at the state's right end (the sprout first, the number right-aligned after it); none: faint. Once added, the icon
        column shows how its download goes."""
        mine = self.rows.get(r["hash"]) if r["hash"] else None
        icon, ink = self.state_icon(mine) if mine else (None, None)
        dead = not r["seeds"] and not here
        name_w, pips_x, state_x, state_w, _ = self.grid(w)
        name = cut(r["name"], name_w)
        out = [" ", (self.icon(icon) if icon else " ", None if here else ink), "  ", (name, FAINT if dead else None),
               " " * (name_w - cells(name))]
        if pips_x is not None:
            out += [" " * (pips_x - NAME_AT - name_w), (f"{size(r['size']):>{PIPS_W}}", MUTED)]
        if state_w:
            seeds = f"{r['seeds']:>5}"
            out += [" " * (state_x - (pips_x + PIPS_W if pips_x is not None else NAME_AT + name_w) + state_w - 8),
                    (self.icon("SPROUT"), FAINT if dead else MUTED), "  ", (seeds, FAINT if dead else None)]
        return out + [" " * (w - state_x - state_w)]

    def offer_spans(self, w, here):
        """The clipboard's magnet, as the window opened: its name, and Enter's tile in the state's column."""
        _, _, state_x, state_w, _ = self.grid(w)
        name_w = state_x - GAP - NAME_AT
        tail = [tile("enter"), " ", ("add", MUTED)]
        tw = sum(cells(s[0]) if isinstance(s, tuple) else cells(s) for s in tail)
        if state_w < tw:
            tail, tw = [], 0
            name_w, state_w = max(0, w - INSET - NAME_AT), 0
        out = [" ", (self.icon("MAGNET"), MUTED), "  "]
        name = cut(self.offer_name(), name_w)
        out += [(name, None if here else STRONG), " " * (name_w - cells(name))]
        if tail:
            out += [" " * GAP, *tail, " " * (state_w - tw)]
        return out + [" " * (w - state_x - state_w if tail else INSET)]

    def confirm_spans(self, r, w):
        """d asks once, on the row itself: y removes it (its files stay), any other key keeps it."""
        v = w - INSET
        tail = [tile("y"), " ", ("remove", MUTED), "   ", tile("n"), " ", ("keep", MUTED)]
        tw = sum(cells(s if isinstance(s, str) else s[0]) for s in tail) + 2
        if v - 4 - tw < 16:
            tail, tw = [tile("y"), " ", tile("n")], 2 + 3 + 1 + 3
        name = cut(reading(r["name"]), max(0, v - 4 - tw - cells("remove ?")))
        words = f"remove {name}?"
        return [" ", (self.icon(self.state_icon(r)[0]), None), "  ", words, " " * max(0, v - 4 - cells(words) - tw), "  ", *tail,
                " " * INSET]

    def last_line(self, w):
        """The screen's own keys (§7 Footer): what the selected download takes first, then the screen's. A word said a
        said stands there instead, until the next key."""
        if self.saying:
            return [" ", (cut(self.saying, w - 1), STRONG)]
        if self.confirm is not None:               # (its two keys stand on its row)
            return []
        if not self.connected:
            return [" ", (self.icon("CROSS"), STRONG), "  ", cut("the engine does not answer: trying again (systemctl --user status kawa-torrents)", w - 3)]
        keys = []
        r = self.selected()
        if r and self.confirm is None:
            p = {"paused": "resume", "failed": "try again"}.get(r["word"], "pause")
            if not r["id"].startswith("url-") or r["word"] == "failed":
                keys.append(("p", p))
            keys.append(("d", "remove"))
        if not self.on_line:
            keys.append(("/", "find"))
        keys.append(("ctrl+v", "paste"))
        return ["  "] + keys_spans(keys, w - 1)      # (the first key on the rows' sign column: the list's left edge)

    # ── keys ────────────────────────────────────────────────────────────────────────────────
    def on_tty(self):
        events = self.t.read()
        if events is None:
            self.quit = True
            return
        for e in events:
            if e[0] == "key":
                self.on_key(e[1])
            elif e[0] == "text":
                for c in e[1]:
                    self.on_key(c)
            elif e[0] == "paste":
                self.touched = True
                self.on_paste(e[1])

    def on_key(self, k):
        self.touched = True
        self.saying = ""
        if self.confirm is not None:               # (asked once: y removes it, any other key keeps it)
            i, self.confirm = self.confirm, None
            if k == "y":
                self.send({"op": "remove", "id": i})
            return
        if k in ("ctrl-q", "ctrl-c"):
            self.quit = True
        elif k == "ctrl-v":
            self.paste_key()
        elif self.on_line:
            self.key_line(k)
        elif self.cursor == "offer" and self.offer_shown():
            self.key_offer(k)
        elif not self.key_move(k):
            self.key_list(k)

    def key_line(self, k):
        if k == "enter":
            self.start_search()
        elif k == "esc":
            self.to_downloads()
        elif k == "down":
            self.on_line = False
        elif len(k) == 1:
            self.query.put(k)
        else:
            self.query.key(k)

    def key_offer(self, k):
        """S206.2: Enter adds it; any other key leaves it, and does its own work (a move only leaves it)."""
        if k == "enter":
            self.add_link("\n".join(self.offer))
        self.offer = None
        ids = [it["id"] for it in self.items() if "id" in it]
        self.cursor = ids[0] if ids else None      # (what stood under it takes its place)
        if k not in ("enter", "esc", "j", "k", "up", "down") and not self.key_move(k):
            self.key_list(k)

    def key_move(self, k):
        items = [it for it in self.items() if "id" in it]
        if not items:
            return k in ("j", "k", "down", "up")
        at = next((n for n, it in enumerate(items) if it["id"] == self.cursor), 0)
        page = max(1, self.geometry()[1] - 1)
        step = {"j": 1, "down": 1, "k": -1, "up": -1, "pagedown": page, "pageup": -page, "g": -len(items), "home": -len(items),
                "G": len(items), "end": len(items)}.get(k)
        if step is None:
            return False
        if k == "up" and at == 0:
            self.to_line()
            return True
        self.moved = True
        self.cursor = items[max(0, min(len(items) - 1, at + step))]["id"]
        return True

    def key_list(self, k):
        if k == "q":
            self.quit = True
        elif k == "/":
            self.to_line()
        elif self.view == "results":
            r = self.results.get(self.cursor[2:]) if self.cursor else None
            if k == "esc":
                self.to_downloads()
            elif k == "enter" and r:
                self.add_result(r)
            return
        r = self.selected()
        if r is None:
            return
        if k == "p":
            if r["word"] == "failed" and r["id"].startswith("url-"):
                self.send({"op": "retry", "id": r["id"]})
            elif not r["id"].startswith("url-"):
                self.send({"op": "resume" if r["word"] in ("paused", "failed") else "pause", "id": r["id"]})
        elif k in ("d", "delete"):
            self.confirm = r["id"]

    def to_line(self):
        self.on_line = True
        self.query.at = len(self.query.text)
        self.wake_prowlarr()                       # (a few seconds before its first answer: begun while you type)

    def to_downloads(self):
        if self.view != "downloads":
            self.cursor, self.top, self.at = None, 0, 0
        self.view, self.on_line, self.query = "downloads", False, Line()

    # ── the loop ────────────────────────────────────────────────────────────────────────────
    def run(self):
        signal.signal(signal.SIGWINCH, lambda *_: self.wake())
        signal.signal(signal.SIGTERM, self.on_signal)
        signal.signal(signal.SIGHUP, self.on_signal)
        self.t.enter()
        self.sel.register(self.t.fd_in, selectors.EVENT_READ, "tty")
        self.sel.register(self.wake_r, selectors.EVENT_READ, "queue")
        self.first_view = not self.first_links
        self.connect()
        self.read_clipboard()
        while not self.quit:
            self.t.measure()
            if not self.connected and time.monotonic() - self.tried >= 1:
                self.connect()
            self.draw()
            for key, _ in self.sel.select(self.next_wait()):
                if key.data == "tty":
                    self.on_tty()
                elif key.data == "queue":
                    self.on_queue()
                elif key.data == "engine" and self.sock is not None:
                    self.on_engine()

    def wake(self):
        try:
            os.write(self.wake_w, b".")
        except OSError:
            pass

    def on_signal(self, *_):
        self.quit = True
        self.wake()

    def next_wait(self):
        """No timer of its own: the screen is drawn again for a key, the engine's word or a window's new size. Only while
        the engine is away is it asked for again, once a second."""
        return None if self.connected else max(0.0, self.tried + 1 - time.monotonic())


def beads(n):
    """A rule N columns long (§7, screen.sh screen_rule): a bead every other column, the last on its last column."""
    return "".join(BEAD if (n - 1 - i) % 2 == 0 else " " for i in range(n))


def clipboard():
    """The clipboard's words; nothing if it holds none, or its owner does not answer in 2 s."""
    try:
        r = subprocess.run(["wl-paste", "--no-newline", "--type", "text"], capture_output=True, timeout=2, check=False)
    except (OSError, subprocess.TimeoutExpired):
        return ""
    return r.stdout[:1 << 20].decode("utf-8", "replace") if r.returncode == 0 else ""


def tile(key):
    """A key on a text screen (§7 Keys): whole cells of Sumi Icons Term, U+FF001, then U+FF000 + each letter's ASCII
    code, then U+FF002."""
    return (keytile.tile([ord(c) for c in key]), MUTED)


def keys_spans(keys, w):
    """As many of KEYS as fit in W, whole (§7 Footer): the key a tile, what it does muted; three columns between two."""
    out, used = [], 0
    for key, what in keys:
        n = cells(key) + 2 + 1 + cells(what)
        if used + (3 if used else 0) + n > w:
            break
        if used:
            out.append("   ")
            used += 3
        out += [tile(key), " ", (what, MUTED)]
        used += n
    return out


def on_tint(s):
    """A span on the band (§7 Cursor): words with no ink of their own text_on_select, every other ink its own."""
    if isinstance(s, str):
        return (s, ON_SELECT, SELECT)
    return (s[0], s[1] or ON_SELECT, SELECT)


def hold_window():
    """The lock that says a window is open (kawa-downloads' menu, a link opened elsewhere): gone with this process."""
    f = open(common.WINDOW, "a")
    try:
        fcntl.flock(f, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except BlockingIOError:
        f.close()
        return None
    return f


def run_window(first_links=()):
    lock = hold_window()
    if lock is None:
        return None
    app = App(first_links)
    try:
        app.run()
    finally:
        app.t.leave()
    if app.prowlarr_woken:
        subprocess.Popen(["kawa-prowlarr", "--idle"], stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
    return 0

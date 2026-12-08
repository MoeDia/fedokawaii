"""The engine: libtorrent's session, kept apart from the window so a download goes on when the window
closes, and a window, a magnet link or the bar can all talk to the one session.

systemd starts it on the first connection to its socket (kawa-torrents.socket; autostart.sh too, at
login, while downloads are unfinished) and it ends by itself, its state saved, 30 s after there is no
window and nothing left to download: nothing runs and no memory is held while nothing is wanted.

It speaks JSON lines on the socket. A client sends {"op": …, "n": 1, …} and gets {"re": 1, "ok": true, …}
back; it is told {"ev": "rows", "rows": […], "gone": […]} with what changed, once a second. Every torrent is in STATE as ID.resume, libtorrent's own
resume data (the .torrent inside once known): nothing is fetched or hashed again at a start, and the
other small things in state.json. A link of Prowlarr's holds its API key: kept in memory only, never
written. Each finished torrent says so once (kawa-downloads notice), remembered in state.json: never
again at a start, and never for bytes that were already on the disk.
"""
import base64
import fcntl
import json
import os
import secrets
import selectors
import signal
import socket
import sys
import threading
import time

import libtorrent as lt

import common
from common import STATE, SOCK, RUN, DOWNLOADS

LOCAL = os.environ.get("KAWA_TORRENTS_NET") == "local"     # (the tests' swarm: this computer alone)
IDLE = float(os.environ.get("KAWA_TORRENTS_IDLE", 30))     # seconds with nothing to do before it ends
TICK = 1.0                                                 # seconds between looks at the torrents
PORT = 6881                                                # the firewall's (setup.sh open_ports)
STATUS_EVERY = 2.0                                         # the bar's list ($RUN/kawa-downloads/torrent.PID)
SAVE_EVERY = 300                                           # a power cut costs at most this much hashing
FETCH_TRIES = 3                                            # a link of Prowlarr's: its site may be slow
FETCH_WAIT = 60

# answering from here on 4 Nov 2026 (a BEP 15 connect to each of 30 public trackers; the list torrra
# added to every link had half of it dead). A magnet with no trackers of its own still has the DHT
TRACKERS = ["udp://open.stealth.si:80/announce", "udp://tracker.torrent.eu.org:451/announce",
            "udp://exodus.desync.com:6969/announce", "udp://open.demonii.com:1337/announce",
            "udp://tracker.dler.org:6969/announce", "udp://tracker-udp.gbitt.info:80/announce",
            "udp://tracker.peerfect.org:6969/announce", "udp://ipv4announce.sktorrent.eu:6969/announce",
            "udp://tracker.opentrackr.org:1337/announce"]
ROUTERS = "dht.libtorrent.org:25401,router.bittorrent.com:6881,router.utorrent.com:6881,dht.transmissionbt.com:6881"
PAUSED, AUTO = lt.torrent_flags.paused, lt.torrent_flags.auto_managed
UPLOAD_ONLY = lt.torrent_flags.upload_mode        # (where libtorrent puts a torrent that met a full disk: no error on it, 20 minutes)
ST = lt.torrent_status
SAVE_FLAGS = lt.torrent_handle.save_info_dict | lt.torrent_handle.flush_disk_cache
# (status_flags_t's query_name and query_save_path: bits 6 and 7 of torrent_handle.hpp, not named by the binding)
QUERY_NAME, QUERY_FOLDER = 1 << 6, 1 << 7
QUERY = QUERY_NAME | QUERY_FOLDER


def say(*words):
    print("kawa-torrents:", *words, file=sys.stderr, flush=True)


def write_file(path, data):
    """Whole or not at all: a power cut leaves the old file or the new one."""
    new = f"{path}.new"
    with open(new, "wb") as f:
        f.write(data)
        f.flush()
        os.fsync(f.fileno())
    os.replace(new, path)


def tid(h_or_status):
    """A torrent's id: its info hash in hex (the v1 one if it has one: as a magnet link names it)."""
    hashes = h_or_status.info_hashes
    hashes = hashes() if callable(hashes) else hashes
    return str(hashes.v1 if hashes.has_v1() else hashes.v2)


class Pending:
    """A torrent known only by a link still to be asked (Prowlarr's, a site's .torrent): a row until
    the answer comes. Memory only: the link holds the key."""
    __slots__ = ("id", "url", "name", "source", "err", "added", "tries")

    def __init__(self, url, name, source):
        self.id = "url-" + secrets.token_hex(6)
        self.url, self.name, self.source = url, name, source
        self.err, self.added, self.tries = "", int(time.time()), 0


class Client:
    __slots__ = ("sock", "buf", "out")

    def __init__(self, sock):
        self.sock, self.buf, self.out = sock, b"", bytearray()


class Engine:
    def __init__(self, listener):
        os.makedirs(STATE, mode=0o700, exist_ok=True)
        self.lock = open(os.path.join(STATE, "lock"), "w")
        try:
            fcntl.flock(self.lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError:
            say("another engine has these torrents")
            sys.exit(0)
        self.listener = listener
        self.sel = selectors.DefaultSelector()
        self.clients = []
        self.handles = {}                          # id → torrent_handle
        self.rows = {}                             # id → what clients were last told
        self.pend = {}                             # id → Pending
        self.saving = 0
        self.said = 0
        self.dirty = False
        self.stopping = False
        self.last_status = self.last_save = self.last_update = 0.0
        self.idle_since = time.monotonic()
        self.wanting_mark = None
        self.results = []                          # what the fetching threads have found
        self.results_lock = threading.Lock()
        self.meta = self.read_state()
        self.ses = self.make_session()
        self.wake_r, self.wake_w = os.pipe2(os.O_NONBLOCK | os.O_CLOEXEC)
        self.alert_r, self.alert_w = os.pipe2(os.O_NONBLOCK | os.O_CLOEXEC)
        self.ses.set_alert_fd(self.alert_w)
        self.status_path = os.path.join(RUN, "kawa-downloads", f"torrent.{os.getpid()}")
        self.load_torrents()

    # ── what is kept ────────────────────────────────────────────────────────────────────────
    def read_state(self):
        try:
            with open(os.path.join(STATE, "state.json"), encoding="utf-8") as f:
                meta = json.load(f)
        except FileNotFoundError:
            meta = {}
        except (OSError, ValueError) as e:
            say(f"state.json could not be read ({e}): starting from its defaults")
            meta = {}
        meta.setdefault("told", {})
        meta.setdefault("got", {})                 # id → all it had downloaded when last told
        meta.setdefault("source", {})
        return meta

    def save_state(self):
        if self.dirty:
            self.dirty = False
            try:
                write_file(os.path.join(STATE, "state.json"), json.dumps(self.meta).encode())
            except OSError as e:
                say(f"state.json could not be saved: {e}")

    def make_session(self):
        settings = {
            "alert_mask": lt.alert_category.status | lt.alert_category.storage | lt.alert_category.error,
            "alert_queue_size": 4000,
            "listen_interfaces": "127.0.0.1:0" if LOCAL else f"0.0.0.0:{PORT},[::]:{PORT}",
            "enable_dht": not LOCAL, "dht_bootstrap_nodes": ROUTERS,
            # nothing announced on the LAN, no port opened on the router behind your back
            "enable_lsd": False, "enable_upnp": False, "enable_natpmp": False,
            "announce_to_all_trackers": True, "announce_to_all_tiers": True,
            # many at once, a slow one never holding up the rest
            "active_downloads": 8, "active_seeds": 16, "active_limit": 200, "active_checking": 2,
            "dont_count_slow_torrents": True,
            "allow_multiple_connections_per_ip": LOCAL,
            "aio_threads": 4, "hashing_threads": 2,
        }
        ses = lt.session(settings)
        if not LOCAL:
            try:                                   # the DHT's nodes of last time: first peers in seconds, not a minute
                with open(os.path.join(STATE, "dht"), "rb") as f:
                    ses.load_state(lt.bdecode(f.read()))
            except FileNotFoundError:
                pass
            except (OSError, RuntimeError, ValueError, TypeError, AttributeError) as e:
                say(f"the DHT's nodes of last time could not be read: {e}")
        return ses

    def load_torrents(self):
        for name in sorted(os.listdir(STATE)):
            if not name.endswith(".resume"):
                continue
            path = os.path.join(STATE, name)
            try:
                with open(path, "rb") as f:
                    atp = lt.read_resume_data(f.read())
                self.remember(self.ses.add_torrent(atp))
            except (OSError, RuntimeError, ValueError) as e:
                say(f"{name} could not be read ({e}): set aside as {name}.bad")
                self.try_rename(path, path + ".bad")
        self.load_inherited()

    def try_rename(self, a, b):
        try:
            os.replace(a, b)
        except OSError as e:
            say(f"could not rename {a}: {e}")

    def load_inherited(self):
        """inherited.json — what `kawa-torrents inherit` read from an older program's list."""
        path = os.path.join(STATE, "inherited.json")
        try:
            with open(path, encoding="utf-8") as f:
                items = json.load(f)
        except FileNotFoundError:
            return
        except (OSError, ValueError) as e:
            say(f"inherited.json could not be read: {e}")
            return
        failed = False
        for it in items:
            try:
                atp = lt.parse_magnet_uri(it["magnet"])
                atp.save_path = it.get("folder") or DOWNLOADS
                atp.flags = (atp.flags & ~lt.torrent_flags.duplicate_is_error) | AUTO
                if it.get("paused"):
                    atp.flags = (atp.flags | PAUSED) & ~AUTO
                if it.get("priorities"):
                    atp.file_priorities = [int(p) for p in it["priorities"]]
                if it.get("name"):
                    atp.name = it["name"]
                self.give_trackers(atp)
                resume = lt.write_resume_data_buf(atp)
                h = self.ses.add_torrent(atp)
                i = self.remember(h)
                # (on disk before inherited.json goes: the alert's own copy may never come, and torrra's list is gone)
                write_file(os.path.join(STATE, i + ".resume"), resume)
                if it.get("told"):
                    self.meta["told"][i] = 1
                if it.get("source"):
                    self.meta["source"][i] = it["source"]
                self.dirty = True
                h.save_resume_data(SAVE_FLAGS)
                self.saving += 1
            except (OSError, RuntimeError, ValueError, KeyError, TypeError) as e:
                say(f"an inherited torrent could not be added: {e}")
                failed = True
        self.save_state()
        # (one not safely on disk: the whole list again at the next start, those already in are the same torrents)
        if not failed:
            try:
                os.remove(path)
            except OSError as e:
                say(f"inherited.json could not be removed: {e}")

    def remember(self, h):
        i = tid(h)
        self.handles[i] = h
        return i

    def give_trackers(self, atp):
        if not LOCAL:
            have = set(atp.trackers)
            atp.trackers = list(atp.trackers) + [t for t in TRACKERS if t not in have]

    # ── adding ──────────────────────────────────────────────────────────────────────────────
    def add(self, kind, value, name="", source="", also="", paused=False):
        """A magnet, a .torrent's contents or a link → (id, already there?, what went wrong). ALSO: a link that
        may know the torrent's own trackers (Prowlarr's), asked in the background."""
        try:
            if kind == "url":
                return self.add_url(value, name, source)
            atp = lt.parse_magnet_uri(value) if kind == "magnet" else lt.add_torrent_params()
            if kind == "bytes":
                atp.ti = lt.torrent_info(lt.bdecode(value))
            return self.add_params(atp, name, source, also, paused)
        except (RuntimeError, ValueError, OSError) as e:
            what = "not a torrent" if kind == "bytes" else "not a link that can be read"
            return None, False, f"{what} ({e})"

    def add_params(self, atp, name="", source="", also="", paused=False):
        hashes = atp.ti.info_hashes() if atp.ti else atp.info_hashes
        i = str(hashes.v1 if hashes.has_v1() else hashes.v2)
        if i in self.handles and self.handles[i].is_valid():
            h = self.handles[i]
            if atp.ti is not None and not h.status(0).has_metadata:
                h.set_metadata(atp.ti.info_section())
            for t in atp.trackers:
                h.add_tracker({"url": t})
            if also:
                self.fetch_for_trackers(also, i)
            return i, True, ""
        atp.save_path = DOWNLOADS
        os.makedirs(DOWNLOADS, exist_ok=True)
        atp.flags = (atp.flags & ~lt.torrent_flags.duplicate_is_error) | AUTO
        if paused:
            atp.flags = (atp.flags | PAUSED) & ~AUTO
        if name and not atp.name:
            atp.name = name
        private = atp.ti is not None and atp.ti.priv()
        if not private:
            self.give_trackers(atp)
        h = self.ses.add_torrent(atp)
        i = self.remember(h)
        if source:
            self.meta["source"][i] = source
            self.dirty = True
        self.save_resume(h)
        if also:
            self.fetch_for_trackers(also, i)
        self.idle_since = time.monotonic()
        self.update_now()
        return i, False, ""

    def add_url(self, url, name, source):
        for p in self.pend.values():
            if p.url == url:
                return p.id, True, ""
        p = Pending(url, name or common.without_key(url).rpartition("/")[2] or "a link", source)
        self.pend[p.id] = p
        self.fetch(p)
        self.push_rows()
        return p.id, False, ""

    def fetch(self, p):
        p.err, p.tries = "", p.tries + 1
        threading.Thread(target=self.fetch_thread, args=(p,), daemon=True).start()

    def fetch_for_trackers(self, url, i):
        threading.Thread(target=self.fetch_trackers_thread, args=(url, i), daemon=True).start()

    def fetch_trackers_thread(self, url, i):
        try:
            kind, value = common.fetch_link(url, 15)
        except common.FetchFailed:
            return                                 # (the hash was enough to start: only a few more sources lost)
        self.post(("trackers", i, common.magnet_trackers(value) if kind == "magnet" else []))

    def fetch_thread(self, p):
        """Prowlarr asks the site for it: seconds as a rule, up to a minute for a slow one. Asked again
        twice when the site is the trouble; what it says at last stands on the row, in words."""
        err = ""
        for attempt in range(FETCH_TRIES):
            try:
                kind, value = common.fetch_link(p.url, FETCH_WAIT)
                self.post(("fetched", p.id, kind, value))
                return
            except common.FetchFailed as e:
                err = str(e)
                if e.final:
                    break
                time.sleep(1.5 * (attempt + 1))
        self.post(("failed", p.id, err))

    def post(self, item):
        with self.results_lock:
            self.results.append(item)
        try:
            os.write(self.wake_w, b".")
        except BlockingIOError:
            pass

    def take_results(self):
        with self.results_lock:
            items, self.results = self.results, []
        for it in items:
            if it[0] == "trackers":
                h = self.handles.get(it[1])
                if h is not None and h.is_valid():
                    for t in it[2]:
                        h.add_tracker({"url": t})
            elif it[0] == "fetched":
                p = self.pend.pop(it[1], None)
                if p is None:
                    continue
                i, _, err = self.add(it[2], it[3], p.name, p.source)
                if err:
                    p.err = err
                    self.pend[p.id] = p
                else:
                    self.moved(p.id, i)
                self.push_rows()
            elif it[0] == "failed":
                p = self.pend.get(it[1])
                if p is not None:
                    p.err = it[2]
                    self.push_rows()

    def moved(self, old, new):
        """A link's row became a torrent: a window with its cursor there follows."""
        self.tell({"ev": "moved", "from": old, "to": new})

    def remove(self, i):
        if i in self.pend:
            del self.pend[i]
            self.push_rows()
            return
        h = self.handles.pop(i, None)
        if h is None:
            return
        if h.is_valid():                           # (its files stay: only libtorrent's .parts file goes)
            self.ses.remove_torrent(h, lt.session.delete_partfile)
        for tail in (".resume", ".resume.new"):
            try:
                os.remove(os.path.join(STATE, i + tail))
            except FileNotFoundError:
                pass
            except OSError as e:
                say(f"could not remove {i}{tail}: {e}")
        for kept in ("told", "got", "source", "errors", "gone"):
            self.meta.get(kept, {}).pop(i, None)
        self.dirty = True
        self.save_state()
        self.push_rows()

    def save_resume(self, h):
        if h.is_valid():
            try:
                h.save_resume_data(SAVE_FLAGS)
                self.saving += 1
            except RuntimeError as e:
                say(f"resume data not asked: {e}")

    # ── what libtorrent says ────────────────────────────────────────────────────────────────
    def on_alerts(self):
        try:
            os.read(self.alert_r, 65536)
        except BlockingIOError:
            pass
        self.drain()

    def drain(self):
        for a in self.ses.pop_alerts():
            if isinstance(a, lt.state_update_alert):
                self.on_status(a.status)
            elif isinstance(a, lt.save_resume_data_alert):
                self.saving -= 1
                self.on_resume(a)
            elif isinstance(a, lt.save_resume_data_failed_alert):
                self.saving -= 1
            elif isinstance(a, lt.torrent_finished_alert):
                self.on_finished(a.handle)
            elif isinstance(a, lt.metadata_received_alert):
                self.save_resume(a.handle)
            elif isinstance(a, lt.fastresume_rejected_alert):
                self.on_files_gone(a)
            elif isinstance(a, lt.file_error_alert):
                self.on_file_error(a)
            elif isinstance(a, lt.torrent_error_alert):
                say(f"torrent error: {a.message()}")
            elif isinstance(a, lt.listen_failed_alert):
                self.on_listen_failed(a)

    def on_listen_failed(self, a):
        # (another program on the port. No socket at all would mean no DHT and no uTP: any port then)
        say(f"port not free: {a.message()}")
        if not LOCAL and self.ses.listen_port() == 0:
            self.ses.apply_settings({"listen_interfaces": "0.0.0.0:0,[::]:0"})

    def on_files_gone(self, a):
        """Its files moved or deleted since (yazi, by hand): libtorrent would quietly start over, tens of gigabytes
        unasked. It stops; the row says so, and p fetches them again, or d takes it off the list."""
        i = tid(a.handle)
        say(f"{i}: resume data rejected: {a.message()}")
        if self.meta["told"].get(i) or a.handle.status(0).total_wanted_done:
            a.handle.unset_flags(AUTO)
            a.handle.pause()
            self.meta.setdefault("gone", {})[i] = 1
            self.dirty = True

    def on_resume(self, a):
        try:
            i = tid(a.handle)
            if i in self.handles:
                write_file(os.path.join(STATE, i + ".resume"), lt.write_resume_data_buf(a.params))
        except (OSError, RuntimeError) as e:
            say(f"resume data could not be written: {e}")

    def on_file_error(self, a):
        i, what = tid(a.handle), common.plain(a.error.message())
        told = self.meta.setdefault("errors", {})
        if told.get(i) != what:                    # (once for each thing that went wrong)
            say(f"{i}: {what}")
            told[i] = what
            self.dirty = True
            self.say_to_desktop("failed", common.reading(a.handle.status(QUERY_NAME).name), what)

    def on_finished(self, h):
        """Once for each torrent, and only for bytes that came over the network: never for a check that
        found everything already there, as at every start of the program before this one."""
        s = h.status(QUERY)
        i = tid(h)
        self.save_resume(h)
        if self.meta["told"].get(i):
            return
        # this start's count, or the count kept over its starts (which lags a second behind)
        came = s.total_payload_download > 0 or s.all_time_download > self.meta["got"].get(i, 0)
        self.meta["told"][i], self.meta["got"][i] = 1, s.all_time_download
        self.dirty = True
        self.save_state()
        if came and s.total_wanted > 0:
            where = os.path.join(s.save_path, s.name) if s.name else s.save_path
            self.say_to_desktop("finished", common.reading(s.name) or "a torrent", str(s.total_wanted), where)

    def say_to_desktop(self, *fields):
        """A word for the session's watcher (kawa-downloads watch), a file of tab-separated fields it reads and takes away: the
        engine, walled in, starts no program and has no way to the screen. A session not there yet: it waits for it."""
        self.said += 1
        path = os.path.join(RUN, "kawa-downloads", f"said.{os.getpid()}.{self.said}")
        try:
            os.makedirs(os.path.dirname(path), mode=0o700, exist_ok=True)
            with open(path + ".new", "w", encoding="utf-8") as f:
                f.write("\t".join(x.replace("\t", " ").replace("\n", " ") for x in fields) + "\n")
            os.replace(path + ".new", path)
        except OSError as e:
            say(f"a word for the desktop could not be written: {e}")

    # ── rows ────────────────────────────────────────────────────────────────────────────────
    def trouble(self, s, i):
        """What stopped it, in words: libtorrent's own error; a full disk (it only stops writing); its files gone."""
        if s.errc.value():
            return common.plain(s.errc.message())
        if s.flags & UPLOAD_ONLY and i in self.meta.get("errors", ()):
            return common.plain(self.meta["errors"][i])
        if i in self.meta.get("gone", ()):
            return "its files are gone"
        return ""

    def word(self, s, i):
        if self.trouble(s, i):
            return "failed"
        st = s.state
        if st == ST.checking_files:
            return "checking"
        if s.moving_storage:
            return "moving"
        if s.flags & PAUSED and not s.flags & AUTO:
            return "paused"
        if st == ST.downloading_metadata:
            return "finding"
        # (checking_resume_data, a moment at each start, says nothing: a finished one is finished all through it)
        if st in (ST.finished, ST.seeding) or (st == ST.checking_resume_data and s.total_wanted and s.total_wanted_done == s.total_wanted):
            return "done"
        if s.flags & PAUSED:
            return "queued"
        return "downloading"

    def row(self, s):
        i = tid(s)
        return {"id": i, "name": common.safe(s.name) or i[:16], "word": self.word(s, i),
               "done": s.total_wanted_done, "total": s.total_wanted,
               "down": s.download_payload_rate, "up": s.upload_payload_rate,
               "peers": s.num_peers, "seeds": s.num_seeds, "known": max(s.list_peers, s.num_incomplete + s.num_complete, 0),
               "added": s.added_time, "at": s.completed_time, "progress": s.progress_ppm,
               "folder": s.save_path, "source": self.meta["source"].get(i, ""),
               "err": self.trouble(s, i), "meta": s.has_metadata,
               "ratio": round(s.all_time_upload / s.all_time_download, 2) if s.all_time_download else 0}

    def pending_row(self, p):
        return {"id": p.id, "name": p.name, "word": "failed" if p.err else "asking", "done": 0, "total": 0,
                "down": 0, "up": 0, "peers": 0, "seeds": 0, "known": 0, "added": p.added, "at": 0, "progress": 0,
                "folder": DOWNLOADS, "source": p.source, "err": p.err, "meta": False, "ratio": 0}

    def on_status(self, statuses):
        changed = []
        for s in statuses:
            r = self.row(s)
            if self.rows.get(r["id"]) != r:
                self.rows[r["id"]] = r
                changed.append(r)
        self.push_changes(changed)

    def push_rows(self):
        """Everything that is not libtorrent's (a link's row, a torrent gone): told at once."""
        changed = []
        for p in self.pend.values():
            r = self.pending_row(p)
            if self.rows.get(p.id) != r:
                self.rows[p.id] = r
                changed.append(r)
        self.push_changes(changed)

    def push_changes(self, changed):
        gone = [i for i in self.rows if i not in self.handles and i not in self.pend]
        for i in gone:
            del self.rows[i]
        if changed or gone:
            self.tell({"ev": "rows", "rows": changed, "gone": gone})

    def update_now(self):
        self.ses.post_torrent_updates(QUERY)
        self.last_update = time.monotonic()

    def tell(self, msg):
        data = (json.dumps(msg, ensure_ascii=False, separators=(",", ":")) + "\n").encode()
        for c in list(self.clients):
            self.send(c, data)

    def send(self, c, data):
        c.out += data
        if len(c.out) > 16 << 20:                  # (a window that stopped reading: it can come back)
            self.drop(c)
            return
        self.flush(c)

    def flush(self, c):
        try:
            n = c.sock.send(c.out)
            del c.out[:n]
        except BlockingIOError:
            pass
        except OSError:
            self.drop(c)
            return
        self.sel.modify(c.sock, selectors.EVENT_READ | (selectors.EVENT_WRITE if c.out else 0), c)

    def drop(self, c):
        if c in self.clients:
            self.clients.remove(c)
            self.sel.unregister(c.sock)
            c.sock.close()
            self.idle_since = time.monotonic()

    # ── what a client asks ──────────────────────────────────────────────────────────────────
    def on_client(self, c, mask):
        if mask & selectors.EVENT_WRITE:
            self.flush(c)
            if c not in self.clients:
                return
        if not mask & selectors.EVENT_READ:
            return
        try:
            data = c.sock.recv(1 << 20)
        except BlockingIOError:
            return
        except OSError:
            self.drop(c)
            return
        if not data:
            self.drop(c)
            return
        c.buf += data
        *lines, c.buf = c.buf.split(b"\n")
        for line in lines:
            if c not in self.clients:
                return
            self.on_line(c, line)

    def on_line(self, c, line):
        n = None
        try:
            q = json.loads(line)
            n = q.get("n")
            answer = getattr(self, "op_" + q["op"])(c, q) or {}
        except (ValueError, KeyError, AttributeError, TypeError) as e:
            say(f"a request that made no sense: {e!r}")
            answer = {"err": "not understood"}
        except RuntimeError as e:                  # (libtorrent: a torrent removed under the request)
            answer = {"err": str(e)}
        if n is not None:
            self.send(c, (json.dumps({"re": n, **answer}, ensure_ascii=False, separators=(",", ":")) + "\n").encode())

    def handle(self, q):
        h = self.handles.get(q["id"])
        if h is None or not h.is_valid():
            raise RuntimeError("no such torrent")
        return h

    def op_hello(self, c, q):
        self.update_now()
        self.send(c, (json.dumps({"ev": "rows", "all": True, "rows": list(self.rows.values()), "gone": []},
                                 ensure_ascii=False, separators=(",", ":")) + "\n").encode())

    def op_add(self, c, q):
        kind, value = q["kind"], q["value"]
        if kind == "torrent":
            kind, value = "bytes", base64.b64decode(value)
        i, known, err = self.add(kind, value, q.get("name", ""), q.get("source", ""), q.get("also", ""))
        return {"id": i, "known": known, "err": err}

    def clear_trouble(self, h, i):
        if h.status(0).errc.value():
            h.clear_error()
        h.unset_flags(UPLOAD_ONLY)
        if self.meta.get("errors", {}).pop(i, None):
            self.dirty = True

    def op_pause(self, c, q):
        h = self.handle(q)
        h.unset_flags(AUTO)
        h.pause()
        self.save_resume(h)
        self.update_now()

    def op_resume(self, c, q):
        h = self.handle(q)
        self.clear_trouble(h, q["id"])
        if self.meta.get("gone", {}).pop(q["id"], None):
            self.meta["told"].pop(q["id"], None)
            self.dirty = True
        h.set_flags(AUTO)
        h.resume()
        self.idle_since = time.monotonic()
        self.update_now()

    def op_retry(self, c, q):
        p = self.pend.get(q["id"])
        if p is not None:
            self.fetch(p)
            self.push_rows()
            return None
        h = self.handle(q)
        self.clear_trouble(h, q["id"])
        h.force_reannounce()
        h.force_dht_announce()
        self.update_now()
        return None

    def op_remove(self, c, q):
        self.remove(q["id"])

    def op_attention(self, c, q):
        """Someone opened Torrents, or a link, with its window elsewhere: the window is told to ask for you."""
        self.tell({"ev": "attention"})

    # ── the loop ────────────────────────────────────────────────────────────────────────────
    def coming(self, r):
        """Is this row something still to download? Not one told of already: a finished torrent taken over from torrra,
        looking for its files' list in a swarm that may be long dead, holds neither the bar nor this process."""
        return r["word"] in ("downloading", "finding", "checking", "queued", "moving") and not self.meta["told"].get(r["id"])

    def wanting(self):
        """Anything that needs this process alive: something to download, a link being asked."""
        return bool(self.pend) or any(self.coming(r) for r in self.rows.values())

    def mark_unfinished(self):
        """A file that says downloads are unfinished: the next login's autostart looks at it."""
        now = any(self.coming(r) for r in self.rows.values())
        if now != self.wanting_mark:
            self.wanting_mark = now
            path = os.path.join(STATE, "unfinished")
            try:
                if now:
                    open(path, "w").close()
                elif os.path.exists(path):
                    os.remove(path)
            except OSError as e:
                say(f"could not mark what is unfinished: {e}")

    def write_status(self):
        """What the bar shows (kawa-downloads' torrent.PID): the name, bytes done, bytes wanted, where."""
        lines = []
        for r in self.rows.values():
            if r["word"] == "asking" or (self.coming(r) and r["word"] != "queued"):
                where = os.path.join(r["folder"], r["name"]) if r["meta"] else r["folder"]
                lines.append("\t".join((r["name"].replace("\t", " "), str(r["done"]), str(r["total"]), where.replace("\t", " "))) + "\n")
        try:
            if lines:
                os.makedirs(os.path.dirname(self.status_path), mode=0o700, exist_ok=True)
                with open(self.status_path + ".new", "w", encoding="utf-8") as f:
                    f.writelines(lines)
                os.replace(self.status_path + ".new", self.status_path)
            elif os.path.exists(self.status_path):
                os.remove(self.status_path)
        except OSError as e:
            say(f"the bar's list could not be written: {e}")

    def tick(self):
        now = time.monotonic()
        self.drain()                               # (the alert pipe's word can be missed by a hair: never left for long)
        if now - self.last_update >= TICK:
            self.update_now()
        self.mark_unfinished()
        if now - self.last_status >= STATUS_EVERY:
            self.last_status = now
            self.write_status()
        if now - self.last_save >= SAVE_EVERY:
            self.last_save = now
            for h in self.handles.values():
                if h.is_valid() and h.need_save_resume_data():
                    self.save_resume(h)
        self.save_state()

    def on_wake(self):
        try:
            os.read(self.wake_r, 4096)
        except BlockingIOError:
            pass
        self.take_results()

    def on_accept(self):
        try:
            sock, _ = self.listener.accept()
        except OSError:
            return
        sock.setblocking(False)
        c = Client(sock)
        self.clients.append(c)
        self.sel.register(sock, selectors.EVENT_READ, c)
        self.idle_since = time.monotonic()

    def stop(self, *_):
        self.stopping = True
        try:
            os.write(self.wake_w, b".")
        except OSError:
            pass

    def run(self):
        signal.signal(signal.SIGTERM, self.stop)
        signal.signal(signal.SIGINT, self.stop)
        signal.signal(signal.SIGHUP, signal.SIG_IGN)
        self.listener.setblocking(False)
        self.sel.register(self.listener, selectors.EVENT_READ, "accept")
        self.sel.register(self.alert_r, selectors.EVENT_READ, "alerts")
        self.sel.register(self.wake_r, selectors.EVENT_READ, "wake")
        self.update_now()
        last = time.monotonic()
        self.last_save = last
        while not self.stopping:
            for key, mask in self.sel.select(max(0.0, TICK - (time.monotonic() - last))):
                if key.data == "accept":
                    self.on_accept()
                elif key.data == "alerts":
                    self.on_alerts()
                elif key.data == "wake":
                    self.on_wake()
                else:
                    self.on_client(key.data, mask)
            now = time.monotonic()
            if now - last >= TICK:
                last = now
                self.tick()
                if not self.clients and not self.wanting() and now - self.idle_since >= IDLE:
                    break
                if self.clients or self.wanting():
                    self.idle_since = now
        self.close()

    def close(self):
        """Everything saved: resume data for what changed, the DHT's nodes, the state. systemd gives 10 s."""
        for c in list(self.clients):
            self.drop(c)
        self.ses.pause()
        for h in self.handles.values():
            if h.is_valid() and h.need_save_resume_data():
                self.save_resume(h)
        limit = time.monotonic() + 8
        while self.saving > 0 and time.monotonic() < limit:
            self.ses.wait_for_alert(200)
            self.drain()
        if not LOCAL:
            try:
                write_file(os.path.join(STATE, "dht"), lt.bencode(self.ses.save_state(lt.save_state_flags_t.save_dht_state)))
            except (OSError, RuntimeError, AttributeError) as e:
                say(f"the DHT's nodes could not be saved: {e}")
        self.save_state()
        self.mark_unfinished()
        try:
            os.remove(self.status_path)
        except OSError:
            pass


def main():
    fds = int(os.environ.get("LISTEN_FDS", "0"))
    if fds >= 1 and int(os.environ.get("LISTEN_PID", "0")) == os.getpid():
        listener = socket.socket(fileno=3)
    else:                                          # (no systemd in front of it: the tests)
        listener = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
        try:
            os.unlink(SOCK)
        except FileNotFoundError:
            pass
        listener.bind(SOCK)
        listener.listen(16)
    os.set_inheritable(listener.fileno(), False)
    Engine(listener).run()
    return 0

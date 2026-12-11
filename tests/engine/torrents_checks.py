"""tests/engine/torrents_checks.py SCENARIO — kawa-torrents' engine on a real swarm (torrents_swarm.py) and its window on a
pseudo-terminal (torrents_screen.py) with the mock engine: run by test_torrents.sh, one scenario a process, each in the
throw-away home the harness made. Exit 0: it held. Anything else: the assertion that did not, on stderr."""
import atexit
import json
import os
import shutil
import signal
import socket
import sqlite3
import subprocess
import sys
import threading
import time
import urllib.parse
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
REPO = os.environ["REPO"]
LIB = os.path.join(REPO, "configs/home/.local/lib/fedokawaii/kawa-torrents")
sys.path.insert(0, LIB)
sys.pycache_prefix = os.path.join(os.environ["HOME"], ".cache/pyc")
import common as common_  # noqa: E402

TMP = os.environ["TMP"]
HOME = os.environ["HOME"]
STATE = os.path.join(HOME, ".local/state/fedokawaii/torrents")
LOG = os.environ["CALLS"]
os.environ["KAWA_TORRENTS_LIB"] = LIB


def eq(got, want, what=""):
    assert got == want, f"{what}: got {got!r}, want {want!r}"


def calls(name):
    """What the stand-ins heard: lines of the harness's log for program NAME."""
    try:
        with open(LOG, encoding="utf-8") as f:
            return [line.rstrip("\n") for line in f if line.startswith(name + " ")]
    except FileNotFoundError:
        return []


def said(kind):
    """What the engine has left for the desktop: (the session's watcher would take these away: there is none here)."""
    d = os.path.join(os.environ["XDG_RUNTIME_DIR"], "kawa-downloads")
    out = []
    try:
        names = sorted(os.listdir(d))
    except FileNotFoundError:
        return out
    for n in names:
        if n.startswith("said.") and not n.endswith(".new"):
            with open(os.path.join(d, n), encoding="utf-8") as f:
                t = f.read().rstrip("\n").split("\t")
            if t[0] == kind:
                out.append(t)
    return out


def notices():
    return said("finished")


def spawn_engine(idle=600):
    from torrents_swarm import Engine
    e = Engine().start(idle=idle)
    atexit.register(lambda: e.proc.poll() is None and e.proc.kill())
    return e


def swarm_():
    from torrents_swarm import Swarm
    return Swarm(os.path.join(TMP, "swarm"))


def downloaded(name):
    return os.path.join(HOME, "downloads", name)


def same_tree(a, b):
    r = subprocess.run(["diff", "-r", a, b], capture_output=True, text=True, check=False)
    assert r.returncode == 0, f"{a} and {b} differ: {r.stdout[:300]}"


# ── the engine ──────────────────────────────────────────────────────────────────────────────
def magnet_to_done():
    """A bare magnet: its files come, identical; one notice; five reopens with the seeder gone: nothing fetched, no notice."""
    s = swarm_()
    t = s.torrent("Big.Buck.Bunny", {"bunny.mkv": 3 << 20, "extras/poster.jpg": 40000})
    e = spawn_engine()
    c = e.client()
    a = c.ask({"op": "add", "kind": "magnet", "value": t.magnet})
    eq(a["id"], t.hash, "its id is its hash")
    eq(a["known"], False, "new")
    r = c.wait(lambda: c.rows.get(t.hash, {}).get("word") == "done" and c.rows[t.hash], 40, "done")
    eq(r["done"], t.total, "every byte")
    same_tree(os.path.join(t.where, t.name), downloaded(t.name))
    time.sleep(0.3)
    eq(len(notices()), 1, "one notice")
    eq(notices()[0][:3], ["finished", "Big Buck Bunny", str(t.total)], "its words")
    c.close()
    eq(e.stop(), 0, "the engine ends clean")
    s.close()
    for k in range(5):
        t0 = time.monotonic()
        e = spawn_engine()
        c = e.client()
        r = c.wait(lambda cl=c: cl.rows.get(t.hash, {}).get("word") == "done" and cl.rows[t.hash], 15, f"done at reopen {k}")
        took = time.monotonic() - t0
        assert took < 3, f"reopen {k} took {took:.2f} s: something was hashed or fetched again"
        eq(r["done"], t.total, "its bytes")
        time.sleep(1.2)
        c.pump()
        eq(len(notices()), 1, f"still one notice after reopen {k}")
        c.close()
        eq(e.stop(), 0, "the engine ends clean")


def file_and_links():
    """A .torrent's path, a duplicate, what is no torrent: each answered in words, the engine going on."""
    s = swarm_()
    t = s.torrent("from.a.file", {"a.bin": 1 << 20})
    e = spawn_engine()
    c = e.client()
    a = c.ask({"op": "add", **common_.asking("file", t.path)})
    eq((a["id"], a["known"], a["err"]), (t.hash, False, ""), "a .torrent")
    c.wait(lambda: c.rows.get(t.hash, {}).get("word") == "done", 40, "done")
    eq(c.ask({"op": "add", **common_.asking("file", t.path)})["known"], True, "the same file again")
    eq(c.ask({"op": "add", "kind": "magnet", "value": t.magnet})["known"], True, "its magnet")
    a = c.ask({"op": "add", **common_.asking("file", __file__)})
    assert a["err"].startswith("not a torrent"), a
    a = c.ask({"op": "add", "kind": "magnet", "value": "magnet:?xt=urn:btih:zz"})
    assert a["err"].startswith("not a link"), a
    a = c.ask({"op": "add", "kind": "torrent", "value": "bm90IGJlbmNvZGU="})
    assert a["err"], a
    eq(len(c.rows), 1, "nothing added for them")
    # nonsense on the socket: answered or ignored, never the end of it
    for junk in (b"not json\n", b'{"op":"nope","n":77}\n', b'{"no":"op"}\n', b'{"op":"pause","n":78,"id":"ffff"}\n', b'[1,2]\n', b"\xff\xfe\n"):
        c.s.sendall(junk)
    c.wait(lambda: 78 in c.answers, 5, "an answer after the nonsense")
    assert c.answers[78].get("err"), "no such torrent is said"
    eq(c.ask({"op": "attention"}).get("err"), None, "still answering")
    c.close()
    eq(e.stop(), 0, "ended clean")
    s.close()


def files_gone():
    """A finished torrent whose files were moved: not fetched anew unasked; p fetches them; d takes it off."""
    s = swarm_()
    t = s.torrent("moved.away", {"a.mkv": 2 << 20})
    e = spawn_engine()
    c = e.client()
    c.ask({"op": "add", "kind": "magnet", "value": t.magnet})
    c.wait(lambda: c.rows.get(t.hash, {}).get("word") == "done", 40, "done")
    c.close()
    e.stop()
    shutil.rmtree(downloaded(t.name))
    n = len(notices())
    e = spawn_engine()
    c = e.client()
    c.wait(lambda: c.rows.get(t.hash, {}).get("err") == "its files are gone", 10, "said gone")
    time.sleep(2)
    c.pump()
    eq(c.rows[t.hash]["word"], "failed", "it waits")
    assert not os.path.exists(downloaded(t.name)), "fetched again unasked"
    c.ask({"op": "resume", "id": t.hash})
    c.wait(lambda: c.rows[t.hash]["word"] == "done", 40, "fetched when asked")
    same_tree(os.path.join(t.where, t.name), downloaded(t.name))
    time.sleep(0.3)
    eq(len(notices()), n + 1, "asked for again: a notice again")
    c.close()
    e.stop()
    s.close()


def keep_and_remove():
    """Pause holds across a restart, resume goes on; a removal leaves its files and no file of ours; a .parts file never stays."""
    s = swarm_()
    t1 = s.torrent("to.keep", {"a.bin": 1 << 20})
    t2 = s.torrent("to.keep.too", {"b.bin": 1 << 20})
    t3 = s.torrent("to.pause", {"c.bin": 1 << 20})
    e = spawn_engine()
    c = e.client()
    for t in (t1, t2):
        c.ask({"op": "add", "kind": "magnet", "value": t.magnet})
    c.wait(lambda: c.rows.get(t1.hash, {}).get("word") == "done" and c.rows.get(t2.hash, {}).get("word") == "done", 40, "both done")
    s.ses.pause()                                  # (the third: nobody sending)
    c.ask({"op": "add", "kind": "magnet", "value": t3.magnet})
    c.ask({"op": "pause", "id": t3.hash})
    c.wait(lambda: c.rows.get(t3.hash, {}).get("word") == "paused", 5, "paused")
    c.close()
    e.stop()
    e = spawn_engine()
    c = e.client()
    c.wait(lambda: c.rows.get(t3.hash, {}).get("word") == "paused", 10, "still paused after a restart")
    c.ask({"op": "remove", "id": t1.hash})
    c.wait(lambda: t1.hash not in c.rows, 5, "off the list")
    assert os.path.isfile(downloaded("to.keep/a.bin")), "its files stay"
    assert not os.path.exists(os.path.join(STATE, t1.hash + ".resume")), "its resume data goes"
    c.ask({"op": "remove", "id": t2.hash, "files": True})     # (an old window's word: the files stay all the same)
    c.wait(lambda: t2.hash not in c.rows, 5, "off the list")
    time.sleep(0.3)
    assert os.path.isfile(downloaded("to.keep.too/b.bin")), "its files stay"
    c.ask({"op": "resume", "id": t3.hash})
    c.wait(lambda: c.rows.get(t3.hash, {}).get("word") not in (None, "paused"), 5, "resumed")
    c.ask({"op": "remove", "id": t3.hash})
    c.wait(lambda: t3.hash not in c.rows, 5, "off the list")
    time.sleep(0.3)
    strays = [n for n in os.listdir(os.path.join(HOME, "downloads")) if n not in ("to.keep", "to.keep.too")]
    eq(strays, [], "nothing else left in ~/downloads")
    meta = json.load(open(os.path.join(STATE, "state.json")))
    eq(meta["told"].get(t2.hash), None, "nothing kept of it")
    c.close()
    e.stop()
    s.close()


class Links(BaseHTTPRequestHandler):
    """A little Prowlarr's download link: a redirect to a magnet, a .torrent's bytes, or the trouble a site gives."""
    def log_message(self, *a):
        pass

    def send_it(self, code, body=b"", **head):
        self.send_response(code)
        for k, v in head.items():
            self.send_header(k, v)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if "magnet" in self.path:
            self.send_it(301, Location=self.server.t1.magnet)
        elif "torrent" in self.path:
            self.send_it(200, self.server.t2.bytes)
        elif "junk" in self.path:
            self.send_it(200, b"<html>a page, no torrent</html>")
        elif "slow" in self.path:
            self.server.slow += 1
            if self.server.slow < 2:
                self.send_it(503)
            else:
                self.send_it(200, self.server.t3.bytes)
        else:
            self.send_it(404)


def url_links():
    """A link of Prowlarr's: a row at once, its site asked behind it, the row becoming the torrent; what fails said in words, no key on disk."""
    s = swarm_()
    srv = ThreadingHTTPServer(("127.0.0.1", 0), Links)
    srv.daemon_threads = True
    srv.slow = 0
    srv.t1, srv.t2, srv.t3 = s.torrent("by.redirect", {"a": 1 << 16}), s.torrent("by.file", {"b": 1 << 16}), s.torrent("after.trouble", {"c": 1 << 16})
    threading.Thread(target=srv.serve_forever, daemon=True).start()
    base = f"http://127.0.0.1:{srv.server_address[1]}"
    e = spawn_engine()
    c = e.client()
    a = c.ask({"op": "add", "kind": "url", "value": base + "/magnet?apikey=SECRETKEY", "name": "shown at once", "source": "Knaben"})
    assert a["id"].startswith("url-"), a
    c.wait(lambda: srv.t1.hash in c.rows, 15, "the torrent it led to")
    eq(c.event("moved", 5)["to"], srv.t1.hash, "a window on its row follows")
    eq(c.rows[srv.t1.hash]["source"], "Knaben", "where it was found")
    c.wait(lambda: a["id"] not in c.rows, 5, "the link's row gone")
    b = c.ask({"op": "add", "kind": "url", "value": base + "/a.torrent", "name": "a file"})
    c.wait(lambda: srv.t2.hash in c.rows, 15, "the torrent in the file")
    eq(b["err"], "", "no trouble")
    c.ask({"op": "add", "kind": "url", "value": base + "/slow", "name": "a site in trouble once"})
    c.wait(lambda: srv.t3.hash in c.rows, 20, "asked again by itself")
    for path, word in (("/gone", "refused"), ("/junk", "something else")):
        x = c.ask({"op": "add", "kind": "url", "value": base + path, "name": path})
        err = c.wait(lambda i=x["id"]: c.rows.get(i, {}).get("err"), 15, f"{path} said")
        assert word in err, err
        eq(c.rows[x["id"]]["word"], "failed", "its row")
        assert "SECRETKEY" not in err, err
    x = c.ask({"op": "add", "kind": "url", "value": "http://127.0.0.1:1/x?apikey=SECRETKEY", "name": "dead"})
    err = c.wait(lambda: c.rows.get(x["id"], {}).get("err"), 20, "a dead port said")
    assert "could not reach" in err and "SECRETKEY" not in err, err
    c.ask({"op": "retry", "id": x["id"]})
    c.ask({"op": "remove", "id": x["id"]})
    c.wait(lambda: x["id"] not in c.rows, 5, "off the list")
    c.close()
    e.stop()
    s.close()
    for dp, _, names in os.walk(HOME):
        for n in names:
            p = os.path.join(dp, n)
            if os.path.getsize(p) < 1 << 22:
                with open(p, "rb") as f:
                    assert b"SECRETKEY" not in f.read(), f"the key reached {p}"


def idle_and_marks():
    """It ends by itself once nothing is wanted, everything saved; never while something downloads; the mark says what is unfinished."""
    s = swarm_()
    s.ses.set_local_upload_rate_limit(600 << 10)
    t = s.torrent("slowly", {"a.bin": 2 << 20})
    mark = os.path.join(STATE, "unfinished")
    e = spawn_engine(idle=1)
    c = e.client()
    c.ask({"op": "add", "kind": "magnet", "value": t.magnet})
    c.wait(lambda: os.path.exists(mark), 5, "the mark while it downloads")
    bar = os.path.join(os.environ["XDG_RUNTIME_DIR"], "kawa-downloads", f"torrent.{e.proc.pid}")
    end = time.monotonic() + 6
    while not os.path.exists(bar) and time.monotonic() < end:
        c.pump(0.1)
    assert os.path.exists(bar), "the bar's list while it downloads"
    line = open(bar, encoding="utf-8").readline().rstrip("\n").split("\t")
    eq(len(line), 4, "NAME DONE TOTAL WHERE")
    c.close()                                      # (the window closes: the download goes on)
    time.sleep(1.5)
    assert e.proc.poll() is None, "it ended with a download running"
    rc = e.proc.wait(40)                           # (and ends by itself when that is done)
    eq(rc, 0, "ended clean")
    assert not os.path.exists(mark), "nothing unfinished any more"
    assert not os.path.exists(bar), "the bar's list goes with it"
    assert os.path.isfile(os.path.join(STATE, t.hash + ".resume")), "saved"
    same_tree(os.path.join(t.where, t.name), downloaded(t.name))
    eq(len(notices()), 1, "told, with no window")
    s.close()


def crash_midway():
    """Killed outright halfway (a power cut's cousin): the next start goes on, the file right, no notice lost or doubled."""
    s = swarm_()
    s.ses.set_local_upload_rate_limit(2 << 20)
    t = s.torrent("crash.me", {"a.bin": 12 << 20})
    e = spawn_engine()
    c = e.client()
    c.ask({"op": "add", "kind": "magnet", "value": t.magnet})
    c.wait(lambda: c.rows.get(t.hash, {}).get("done", 0) > 2 << 20, 30, "some of it")
    e.proc.send_signal(signal.SIGKILL)
    e.proc.wait(5)
    assert os.path.isfile(os.path.join(STATE, t.hash + ".resume")), "its resume data was on the disk from the moment it was added"
    e = spawn_engine()
    c = e.client()
    c.wait(lambda: c.rows.get(t.hash, {}).get("word") == "done", 60, "done after the crash")
    same_tree(os.path.join(t.where, t.name), downloaded(t.name))
    time.sleep(0.3)
    eq(len(notices()), 1, "one notice")
    c.close()
    e.stop()
    s.close()


def many():
    """Two hundred torrents: added quickly, listed whole, a restart quick."""
    s = swarm_()
    ts = [s.torrent(f"many.{k:03d}", {"f": 2000}, piece=1 << 14) for k in range(200)]
    e = spawn_engine()
    c = e.client()
    t0 = time.monotonic()
    for t in ts:
        c.ask({"op": "add", "kind": "magnet", "value": t.magnet})
    took = time.monotonic() - t0
    assert took < 6, f"200 adds took {took:.1f} s"
    c.wait(lambda: len(c.rows) == 200, 10, "200 rows")
    c.wait(lambda: sum(r["word"] == "done" for r in c.rows.values()) >= 150, 90, "most of them done")
    c.close()
    e.stop()
    t0 = time.monotonic()
    e = spawn_engine()
    c = e.client()
    c.wait(lambda: len(c.rows) == 200, 10, "200 rows after a restart")
    took = time.monotonic() - t0
    assert took < 3, f"a restart with 200 took {took:.1f} s"
    c.close()
    e.stop()
    s.close()


def disk_full():
    """A real full disk (a small tmpfs in a namespace of this process's own): the row says so, one critical notice, p goes on once there is room."""
    r = subprocess.run(["unshare", "-Urm", "true"], capture_output=True, check=False)
    assert r.returncode == 0, f"needs unprivileged namespaces: {r.stderr[:100]}"
    if os.environ.get("KT_INSIDE") != "1":
        env = dict(os.environ, KT_INSIDE="1")
        r = subprocess.run(["unshare", "-Urm", sys.executable, __file__, "disk_full"], env=env, check=False)
        sys.exit(r.returncode)
    d = downloaded("")
    os.makedirs(d, exist_ok=True)
    subprocess.run(["mount", "-t", "tmpfs", "-o", "size=40m", "tmpfs", d], check=True)
    filler = os.path.join(d, "the disk full of something else")
    with open(filler, "wb") as f:
        f.write(b"\0" * (34 << 20))
    s = swarm_()
    t = s.torrent("too.big", {"a.bin": 12 << 20}, piece=1 << 18)
    e = spawn_engine()
    c = e.client()
    c.ask({"op": "add", "kind": "magnet", "value": t.magnet})
    err = c.wait(lambda: c.rows.get(t.hash, {}).get("word") == "failed" and c.rows[t.hash]["err"], 60, "the disk's full said")
    eq(err, "the disk is full: free some room, then try again", "in the desktop's words (B4 G2-21)")
    time.sleep(1.5)
    eq(len(said("failed")), 1, "one critical notice")
    assert e.proc.poll() is None, "the engine goes on"
    os.remove(filler)
    c.ask({"op": "resume", "id": t.hash})
    c.wait(lambda: c.rows[t.hash]["word"] == "done", 60, "done once there is room")
    same_tree(os.path.join(t.where, t.name), downloaded(t.name))
    c.close()
    e.stop()
    s.close()


def inherit():
    """torrra's list: each torrent taken over with its chosen files; those told stay told; a removed list leaves nothing."""
    db = os.path.join(TMP, "torrra.db")
    con = sqlite3.connect(db)
    con.execute("""CREATE TABLE torrents (magnet_uri TEXT PRIMARY KEY, title TEXT, size REAL, source TEXT, is_paused BOOLEAN DEFAULT 0,
                   is_notified BOOLEAN DEFAULT 0, file_priorities TEXT, upload_limit INTEGER, download_limit INTEGER, save_path TEXT,
                   max_ratio REAL, max_seeding_time INTEGER, sequential_download BOOLEAN DEFAULT 0)""")
    s = swarm_()
    t1 = s.torrent("was.finished", {"a": 1 << 16, "b": 1 << 16}, piece=1 << 14)
    t2 = s.torrent("was.paused", {"c": 1 << 16})
    con.execute("INSERT INTO torrents (magnet_uri, title, source, is_notified, file_priorities) VALUES (?,?,?,1,?)", (t1.magnet, "was.finished", "Knaben", "[4, 0]"))
    con.execute("INSERT INTO torrents (magnet_uri, title, is_paused) VALUES (?,?,1)", (t2.magnet, "was.paused"))
    con.execute("INSERT INTO torrents (magnet_uri, title) VALUES ('http://not.a.magnet/x','skipped')")
    con.commit()
    con.close()
    r = subprocess.run([sys.executable, os.path.join(REPO, "bin/kawa-torrents"), "inherit", db], capture_output=True, text=True, check=False)
    eq(r.returncode, 0, r.stderr)
    assert "2 taken over" in r.stdout, r.stdout
    e = spawn_engine()
    c = e.client()
    c.wait(lambda: t1.hash in c.rows and t2.hash in c.rows, 10, "both in the list")
    eq(c.wait(lambda: c.rows[t2.hash]["word"] == "paused" and "paused", 10), "paused", "its pause")
    eq(c.rows[t1.hash]["source"], "Knaben", "where it was found")
    r = c.wait(lambda: c.rows[t1.hash]["word"] == "done" and c.rows[t1.hash], 30, "done")
    eq(r["total"], 1 << 16, "its chosen files: one of two")
    got = sorted((os.path.relpath(os.path.join(d, n), downloaded("")), os.path.getsize(os.path.join(d, n))) for d, _, ns in os.walk(downloaded("")) for n in ns)
    eq(len([n for n, size in got if n.startswith("was.finished/") and size]), 1, f"the one kept has its bytes, the one skipped none: {got}")
    time.sleep(0.3)
    eq(notices(), [], "told once by torrra: never again")
    assert not os.path.exists(os.path.join(STATE, "inherited.json")), "consumed"
    c.close()
    e.stop()
    s.close()
    r = subprocess.run([sys.executable, os.path.join(REPO, "bin/kawa-torrents"), "inherit", os.path.join(TMP, "none.db")], capture_output=True, text=True, check=False)
    eq((r.returncode, r.stdout), (0, ""), "nothing to take over: nothing said")
    # one torrra had finished, its swarm long dead: it looks, but holds neither the bar nor the engine
    with open(os.path.join(STATE, "inherited.json"), "w", encoding="utf-8") as f:
        json.dump([{"magnet": "magnet:?xt=urn:btih:" + "cd" * 20, "name": "long dead", "told": True}], f)
    e = spawn_engine(idle=1)
    eq(e.proc.wait(15), 0, "the engine ends by itself")
    assert not os.path.exists(os.path.join(STATE, "unfinished")), "nothing unfinished for the next login"
    # killed the moment the list is consumed: each torrent on disk by then (torrra's own list is gone for good; lane-torrents' master, 4 Nov)
    dead = "ef" * 20
    with open(os.path.join(STATE, "inherited.json"), "w", encoding="utf-8") as f:
        json.dump([{"magnet": "magnet:?xt=urn:btih:" + dead, "name": "killed at once", "told": True}], f)
    e = spawn_engine()
    for _ in range(500):
        if not os.path.exists(os.path.join(STATE, "inherited.json")):
            break
        time.sleep(0.01)
    e.proc.kill()
    e.proc.wait(5)
    assert not os.path.exists(os.path.join(STATE, "inherited.json")), "consumed"
    assert os.path.exists(os.path.join(STATE, dead + ".resume")), "on disk before the list went"
    e = spawn_engine(idle=1)
    eq(e.proc.wait(15), 0, "back at the next start, and it ends by itself")
    assert os.path.exists(os.path.join(STATE, dead + ".resume")), "still there"


def socket_started():
    """As systemd starts it (its own socket-activate: LISTEN_FDS): nothing runs until something connects; it ends by itself when
    nothing is wanted, the socket stays; the next connection starts it again, its torrents back."""
    s = swarm_()
    t = s.torrent("by.socket", {"a": 1 << 16})
    sock = os.path.join(os.environ["XDG_RUNTIME_DIR"], "kawa-torrents.sock")
    env = dict(os.environ, KAWA_TORRENTS_NET="local", KAWA_TORRENTS_IDLE="1")
    # (--inetd off, one accept loop of the engine's own; -E hands it the environment)
    p = subprocess.Popen(["systemd-socket-activate", "-l", sock, *[f"-E{k}={env[k]}" for k in ("KAWA_TORRENTS_NET", "KAWA_TORRENTS_IDLE", "KAWA_TORRENTS_LIB", "HOME", "XDG_RUNTIME_DIR", "XDG_STATE_HOME", "XDG_CACHE_HOME", "PATH", "CALLS", *[n for n in ("PYTHONPATH", "LD_LIBRARY_PATH") if n in env])],
                          sys.executable, os.path.join(REPO, "bin/kawa-torrents"), "engine"], env=env, stderr=subprocess.DEVNULL)
    atexit.register(p.kill)
    end = time.monotonic() + 8
    while not os.path.exists(sock):
        assert time.monotonic() < end, "no socket"
        time.sleep(0.02)
    from torrents_swarm import Client
    c = Client(sock)
    c.ask({"op": "add", "kind": "magnet", "value": t.magnet})
    c.wait(lambda: c.rows.get(t.hash, {}).get("word") == "done", 40, "done")
    c.close()
    time.sleep(3)                                  # (the idle second, then saved and gone)
    assert os.path.isfile(os.path.join(STATE, t.hash + ".resume")), "saved"
    p.kill()
    p.wait(5)
    s.close()


# ── links, names, numbers ───────────────────────────────────────────────────────────────────
def words():
    import common as cm
    H = "0123456789abcdef0123456789abcdef01234567"
    B32 = "AERUKZ4JVPG66AJDT5LFAERUKZ4JVPG6"
    m = f"magnet:?xt=urn:btih:{H}&dn=A+Name&tr=udp%3A%2F%2Ft%3A1"
    eq(cm.links(m), [("magnet", m)], "a magnet alone")
    eq(cm.links(f"see <a href=\"{m.replace('&', '&amp;')}\">here</a>, or there"), [("magnet", m)], "a page's source")
    eq(cm.links(f"{m}\n{m}\n"), [("magnet", m)], "the same twice is once")
    upper = f"magnet:?xt=urn:btih:{H.upper()}"
    eq(len(cm.links(f"{m} {upper}")), 1, "two spellings of one hash")
    eq(cm.magnet_hash(f"magnet:?xt=urn:btih:{B32}"), cm.magnet_hash(f"magnet:?xt=urn:btih:{B32.lower()}"), "base32, any case")
    assert len(cm.magnet_hash(f"magnet:?xt=urn:btih:{B32}")) == 40, "base32 to hex"
    eq(cm.magnet_name(m), "A Name", "its name")
    eq(cm.magnet_name(f"magnet:?xt=urn:btih:{H}"), H[:16], "no name: its hash")
    eq(cm.magnet_name("magnet:?xt=urn:btih:" + H + "&dn=a%1b%5B31mb"), "a[31mb", "an escape in a name goes")
    eq(cm.links(H), [("magnet", "magnet:?xt=urn:btih:" + H)], "a bare hash typed for the purpose")
    eq(cm.links(H, loose=False), [], "from the clipboard a git commit is no torrent")
    eq(cm.links("https://x.org/a.torrent?k=1 and text"), [("url", "https://x.org/a.torrent?k=1")], "a .torrent's link")
    eq(cm.links("https://x.org/page", loose=False), [], "any link is no offer")
    eq(cm.links("https://x.org/dl/123"), [("url", "https://x.org/dl/123")], "but pasted for the purpose")
    f = os.path.join(TMP, "my file.torrent")
    open(f, "w").close()
    eq(cm.links(f), [("file", f)], "a path with a space")
    os.chdir(TMP)
    eq(cm.links("my file.torrent"), [("file", f)], "named from where you stand")
    eq(cm.links("file://" + f.replace(" ", "%20")), [("file", f)], "a file:// URI")
    eq(cm.links("/no/such/file.torrent"), [], "a path that is not there")
    eq(cm.links("nothing here"), [], "nothing")
    eq(cm.links(""), [], "empty")
    eq(cm.without_key("http://h:1/1/download?apikey=abc&link=x"), "http://h:1/1/download?link=x", "the key out")
    eq(cm.without_key("http://h:1/1/download?link=x&apikey=abc"), "http://h:1/1/download?link=x", "at the end too")
    eq(cm.safe("a\x1b[2Jb\x07c‮d\td"), "a[2Jbcd d", "control letters and overrides")
    eq(cm.reading("Night.of.the.Living.Dead.1968.1080p.x264"), "Night of the Living Dead 1968 1080p x264", "words")
    eq(cm.reading("Album.Name.5.1.Remaster"), "Album Name 5.1 Remaster", "a version's dot")
    eq(cm.reading("Album.Name.5.1.FLAC"), "Album Name 5.1.FLAC", "a file's type at the end")
    eq(cm.reading("fedora-45-x86_64-netinst.iso"), "fedora-45-x86_64-netinst.iso", "a disc's name is a file's")
    eq(cm.reading("Already spaced.name"), "Already spaced.name", "already words")
    eq(cm.reading("Fedora-Server-dvd-x86_64-45"), "Fedora-Server-dvd-x86_64-45", "x86_64 one word (Fedora's own dn)")
    eq(cm.reading("Some_Show_x86_64_build"), "Some Show x86_64 build", "underscores else spaces")
    eq(cm.cells("北斎 ab"), 7, "a kanji two")
    eq(cm.cut("北斎漫画全十五編", 5), "北斎", "a kanji is never cut in half")
    eq(cm.cut("one two three four", 9), "one two", "at a word")
    eq(cm.cut("onetwothree", 5), "onetw", "no word in reach: at the column")
    assert "…" not in cm.cut("a" * 100, 10), "never an ellipsis"
    eq(cm.size(0), "0 B", "bytes")
    eq(cm.size(1500), "2 kB", "kB (§16: the SI's lower-case k)")
    eq(cm.size(23_600_000_000), "23.6 GB", "GB")
    eq(cm.size(4_400_000_000_000), "4.4 TB", "TB")
    eq(cm.speed(0), "", "no speed: nothing")
    eq(cm.speed(1_200_000), "1.2 MB/s", "a speed")
    eq(cm.link_name("magnet", m), "A Name", "a link's name in a notice: a magnet's dn")
    eq(cm.link_name("url", "http://h/x/Big.Buck.Bunny.torrent?apikey=k"), "Big Buck Bunny", "a link's file")
    eq(cm.link_name("file", "/tmp/Sintel.2010.torrent"), "Sintel 2010", "a .torrent's path")


# ── the window ──────────────────────────────────────────────────────────────────────────────
def mock(args=(), slow=0.5):
    """The mock engine and Prowlarr up (torrents_mock.py); the stand-ins' log is CALLS."""
    with socket.socket() as probe:
        probe.bind(("127.0.0.1", 0))
        port = probe.getsockname()[1]
    os.environ["KAWA_PROWLARR_URL"] = f"http://127.0.0.1:{port}"
    env = dict(os.environ, MOCK_LOG=os.path.join(TMP, "mock.log"), MOCK_SLOW=str(slow))
    p = subprocess.Popen([sys.executable, "-I", os.path.join(HERE, "torrents_mock.py"), *args], env=env)
    atexit.register(p.kill)
    sock = os.path.join(os.environ["XDG_RUNTIME_DIR"], "kawa-torrents.sock")
    end = time.monotonic() + 8
    while not os.path.exists(sock):
        assert time.monotonic() < end, "the mock engine did not start"
        time.sleep(0.02)
    return p


def asked(op=None):
    try:
        with open(os.path.join(TMP, "mock.log"), encoding="utf-8") as f:
            got = [json.loads(line) for line in f]
    except FileNotFoundError:
        return []
    return [q for q in got if op is None or q["op"] == op]


def window(rows=34, cols=100, args=()):
    from torrents_screen import Window
    w = Window([sys.executable, os.path.join(REPO, "bin/kawa-torrents"), *args], rows=rows, cols=cols)
    atexit.register(lambda: w.dead or _kill(w.pid))
    return w


def _kill(pid):
    try:
        os.kill(pid, signal.SIGKILL)
    except ProcessLookupError:
        pass


def secret():
    d = os.path.join(HOME, ".config/fedokawaii")
    with open(os.path.join(d, "secrets.sh"), "w") as f:
        f.write("PROWLARR_API_KEY=" + "0" * 32 + "\n")
    os.chmod(os.path.join(d, "secrets.sh"), 0o600)


def clip(text):
    with open(os.path.join(TMP, "clip"), "w", encoding="utf-8") as f:
        f.write(text)


def icons_():
    import app
    return app.load_icons()


def w_icon(name):
    return icons_()[name]


PIP_ON, PIP_OFF, POINTER, CARET = "\U000ff00f", "\U000ff010", "\U000ff011", "\U000ff012"
FIELD = {chr(c) for c in range(0xFF082, 0xFF08E)}   # the box you type in (S246.6, the lock's: art/icons.txt U+FF082 on)
FIELD_L, FIELD_R = "\U000ff087", "\U000ff088"


def meter_letters():
    """A level's pips (§4 Meter, two a cell) and the old segments, so a segment left anywhere is counted too."""
    ic = icons_()
    return {PIP_ON, PIP_OFF} | {ic[k] for k in ic if k == "READ" or k == "READ_OFF" or (k.startswith("READ_") and k[5:].isdigit())}


def cellstr(s, y):
    """Row Y as one letter a column (a wide letter's second cell a NUL), so an index is a column."""
    return "".join(c[0] or "\0" for c in s.cells[y])


def row_of(w, word):
    at = w.screen.find(word)
    assert at, f"no {word!r} on the screen:\n{w.screen.dump()}"
    return at[0]


def end_of(s, y, word):
    """The column after WORD's last letter on row Y."""
    t = cellstr(s, y)
    assert word in t, f"{word!r} not on row {y}: {t!r}"
    return t.index(word) + len(word)


def on(w, word):
    y = row_of(w, word)
    assert w.screen.cells[y][0][2] == 24, f"the cursor is not on {word}:\n{w.screen.dump()}"


def last(w):
    return w.screen.line(w.screen.rows - 1)


def check_screen(s, cols):
    """What holds on every screen, at every size: nothing past the edge, nothing cut with an ellipsis, a cursor's fill whole."""
    assert not getattr(s, "overflow", False), f"a row ran past the edge at {cols} columns:\n{s.dump()}"
    for y in range(s.rows):
        assert "…" not in s.line(y), f"an ellipsis on row {y}:\n{s.dump()}"
        fill = [x for x in range(s.cols) if s.cells[y][x][2] == 24]
        if fill and cols >= 12:
            assert fill == list(range(0, s.cols)), f"row {y}: its fill not the whole row\n{s.dump()}"


def one_accent(s, where):
    """The accent only on focus and selection: the cursor's pointer on its band, or the box you type in (its hairline,
    S246.6) and its caret while you type there; never both; the brass of a meter (34, 35) nowhere."""
    loud = sorted((y, x) for y in range(s.rows) for x in range(s.cols)
                  if s.cells[y][x][1] in (16, 20, 34, 35) and (s.cells[y][x][0] or " ") != " ")
    edge = [(y, x) for y, x in loud if s.cells[y][x][1] == 16 and s.cells[y][x][2] == 24 and x == 0]
    box = [(y, x) for y, x in loud if y in (1, 2, 3) and s.cells[y][x][0] in FIELD and s.cells[y][x][1] == 16]
    caret = [(y, x) for y, x in loud if y == 2 and s.cells[y][x][0] == CARET and s.cells[y][x][1] == 16 and box]
    eq(loud, sorted(edge + box + caret), f"{where}: the accent only on the cursor's pointer or the focused box and its caret")
    assert not (edge and box), f"{where}: two accents at once: {loud}"


def layout():
    """To the column, at 100 × 40 (S246.7): the heading (the sign at the content's column 0, the name at 3, the beads to
    the last content column), a blank line, the list on a pitch of two lines (a row, a line of air), in groups (active,
    waiting, done), each under its label (the word muted at the content's column 0, the beads to the last column, a line
    of air under it); a row's icon at 2, its name at 5, then from the right, the same on every row: how far right-aligned
    ending a column in from the content's last (on column 97), the state right-aligned ending three columns before it
    (on 90), the pips three columns before that (60-69); the name has the rest, cut at a word; the keys' line from the icons' column;
    no search line while not finding; one accent."""
    mock()
    w = window(40, 100)
    w.has("finished")
    w.settle(0.3)
    s = w.screen
    P0, S1, C1 = 60, 91, 98                        # the pips' first column; the columns after the state's and the percent's last
    eq((s.line(0)[1], s.cells[0][1][1]), (w_icon("MAGNET"), 21), "the sign at the content's column 0, muted")
    eq((cellstr(s, 0)[4:12], s.cells[0][4][1]), ("torrents", 23), "the name from column 3 of the content, strong")
    beads = [x for x in range(s.cols) if cellstr(s, 0)[x] == "\U000ff00e"]
    eq((beads[0] % 2, beads[-1], {b2 - b1 for b1, b2 in zip(beads, beads[1:], strict=False)}), (0, 98, {2}), "the beads every other column to the last content column")
    eq({s.cells[0][x][1] for x in beads}, {19}, "in edge2")
    eq(s.line(1).strip(), "", "a blank line under the heading")
    assert not s.find(FIELD_L), "no search box while the list has the keyboard and nothing is searched\n" + s.dump()
    # the groups, each under its label: the word muted at column 1, the beads on the heading's columns, edge2; air under it
    groups = {"active": ["Tears of Steel", "Sintel", "Night of the Living", "debian-13.1.0", "[SubsPlease]", "全十五編", "ubuntu-26.04",
                         "The General", "Metropolis"],
              "waiting": ["archlinux", "Nosferatu"],
              "done": ["Big Buck Bunny", "Sita Sings", "Internet Archive", "fedora-45"]}
    y = 2
    for label, names in groups.items():
        eq((cellstr(s, y)[1:1 + len(label)], s.cells[y][1][1]), (label, 21), f"the {label!r} label at the content's column 0, muted")
        lb = [x for x in range(s.cols) if cellstr(s, y)[x] == "\U000ff00e"]
        eq((lb[-1], {x % 2 for x in lb}, {b2 - b1 for b1, b2 in zip(lb, lb[1:], strict=False)}, {s.cells[y][x][1] for x in lb}), (98, {0}, {2}, {19}),
           f"{label}: its beads on the heading's columns (every other one, the last on the content's last), edge2")
        eq(s.line(y + 1).strip(), "", f"{label}: a line of air under it")
        ys = [row_of(w, n) for n in names]
        eq(ys, list(range(y + 2, y + 2 + 2 * len(names), 2)), f"{label}: its rows under it, a row every second line")
        for r in ys:
            eq(s.line(r + 1).strip(), "", f"air under row {r}")
            assert s.cells[r + 1][0][2] != 24 and s.cells[r + 1][50][2] != 24, f"the band stays on the row's own line, not the air at {r + 1}"
        y = ys[-1] + 2
        if label == "active":
            eq(ys[0], 4, "the newest first, under the first label")
            eq(s.cells[ys[0]][0][:3], (POINTER, 16, 24), "the one pointer (U+FF011), the accent, in the band's first cell, on the first row")
    one_accent(s, "the downloads")
    for name in ("Tears of Steel", "debian-13.1.0", "Nosferatu", "Big Buck Bunny"):
        r = row_of(w, name)
        assert s.cells[r][2][0] not in (" ", ""), f"{name}: its icon at column 2"
        eq(cellstr(s, r)[5:5 + len(name)], name, f"{name}: its name at column 5")
    # one state column, right-aligned: every word ends on column 90; how far on 97 (a column in from the content's last)
    for name, word, pct in (("Tears of Steel", "asking", ""), ("Sintel", "finding", ""), ("Night of the Living", "12.4 MB/s", "43%"),
                            ("debian-13.1.0", "4.2 MB/s", "48%"), ("[SubsPlease]", "stalled", "1%"), ("全十五編", "870 kB/s", "46%"),
                            ("ubuntu-26.04", "checking", "68%"), ("archlinux", "queued", "0%"), ("The General", "the disk is full", "13%"),
                            ("Metropolis", "could not reach it", ""), ("Nosferatu", "paused", "31%"), ("Big Buck Bunny", "finished", "100%"),
                            ("fedora-45", "finished", "100%")):
        r = row_of(w, name)
        eq(end_of(s, r, word), S1, f"{name}: {word} ends at the state's column's end")
        eq(s.cells[r][S1 - 1][1], 21, f"{name}: the state muted")
        if pct:
            eq((end_of(s, r, pct), s.cells[r][C1 - 1][1]), (C1, 21), f"{name}: how far, {pct}, right-aligned, muted")
        else:
            eq(cellstr(s, r)[S1:].strip(" "), "", f"{name}: nothing known: no percent")
    for name in ("Big Buck Bunny", "Nosferatu", "ubuntu-26.04", "Sintel"):
        assert "/s" not in s.line(row_of(w, name)), f"{name}: a speed only while bytes come"
    # the pips: a level, ten cells (two a cell), those done lit, the rest faint; the same column on every row that has
    # one; none while nothing is known (asking, finding), the place left empty
    dl = row_of(w, "debian-13.1.0")
    meter = [c for c in s.line(dl) if c in meter_letters()]
    eq(len(meter), 10, f"ten cells of pips: {s.line(dl)!r}")
    eq(meter, [PIP_ON] * 4 + [PIP_OFF] * 6, "48 %: four cells lit, six not (no segment part-way)")
    for name in ("Night of the Living", "debian-13.1.0", "[SubsPlease]", "全十五編", "ubuntu-26.04", "archlinux", "The General", "Nosferatu",
                 "Big Buck Bunny", "fedora-45"):
        r = row_of(w, name)
        eq(cellstr(s, r).index(next(c for c in cellstr(s, r) if c in meter_letters())), P0, f"{name}: its pips from column {P0}")
        eq(cellstr(s, r)[P0 + 10:P0 + 13], "   ", f"{name}: the one gutter, three columns, after the pips")
    x = P0
    eq((s.cells[dl][x][1], s.cells[dl][x + 9][1]), (None, 22), "lit in the words' ink, to come faint")
    eq(s.cells[row_of(w, "Nosferatu")][x][1], 21, "a paused one's lit muted")
    eq(s.cells[row_of(w, "fedora-45")][x][1], None, "a finished one's lit whole, the words' ink")
    for name in ("Sintel", "Tears of Steel", "Metropolis"):
        assert not any(c in meter_letters() for c in s.line(row_of(w, name))), f"{name}: nothing known yet: no pips at all"
    eq(cellstr(s, row_of(w, "Sintel"))[P0 - 3:P0 + 13], " " * 16, "and the pips' place stays empty")
    names = [n for ns in groups.values() for n in ns]
    ends = [5 + len(cellstr(s, row_of(w, n))[5:P0].rstrip(" ")) for n in names]
    assert max(ends) <= P0 - 3, f"every name ends three columns before the pips at least: {max(ends)}"
    # the keys' line: tiles, what the row under the cursor takes first, its first key on the icons' column; one blank line above it
    foot = last(w)
    for word in ("remove", "find", "paste"):
        assert word in foot, f"{word!r} on the keys' line: {foot!r}"
    assert "\U000ff001" in foot and "pause" not in foot, f"a link still asked of its site: no pause: {foot!r}"
    eq(foot.index("\U000ff001"), 2, "the first key on the list's left edge: the icons' column")
    eq(s.line(s.rows - 2).strip(), "", "a blank line above the keys")
    w.keys("j", "j")
    on(w, "Night of the Living")
    assert "pause" in last(w), last(w)
    # a wide window: the columns stay at the right edge (how far ending a column in), the name has the rest
    w.resize(40, 160)
    w.settle(0.3)
    s = w.screen
    r = row_of(w, "debian-13.1.0")
    eq((cellstr(s, r).index(PIP_ON), end_of(s, r, "4.2 MB/s"), end_of(s, r, "48%")), (120, 151, 158), "the columns at the right edge, the same gutters")
    eq(end_of(s, row_of(w, "Internet Archive"), "1951.mp4"), 5 + len("Internet Archive Prelinger Collection Duck and Cover 1951.mp4"), "the longest name whole")
    # a window shorter than the list: it scrolls with the cursor, the pitch of two kept, the keys and their blank line free;
    # a group's first row brings its label into view
    w.resize(24, 100)
    w.keys("G")
    w.settle(0.2)
    s = w.screen
    on(w, "fedora-45")
    shown = [row_of(w, n) for n in names if s.find(n)]
    assert 5 <= len(shown) <= 10 and shown[-1] <= s.rows - 3, f"{shown}\n{s.dump()}"
    assert not s.find("Tears of Steel"), "the top scrolled out\n" + s.dump()
    eq(s.line(s.rows - 2).strip(), "", "a blank line above the keys")
    w.keys("g")
    w.settle(0.2)
    on(w, "Tears of Steel")
    eq(cellstr(w.screen, 2)[1:7], "active", "back at the top: its label with it")
    # narrower: how far goes first, then the pips (the speed, the state's one column stay), then the state shrinks; what
    # stopped a download is said whole while it fits, else "failed"
    w.resize(24, 56)
    w.settle(0.2)
    check_screen(w.screen, 56)
    assert w.screen.find("the disk is full") and w.screen.find("MB/s") and not w.screen.find("43%") and any(
        c in meter_letters() for y in range(24) for c in w.screen.line(y)), w.screen.dump()
    w.resize(24, 44)
    w.settle(0.2)
    check_screen(w.screen, 44)
    assert w.screen.find("the disk is full") and w.screen.find("MB/s") and not any(c in meter_letters() for y in range(24) for c in w.screen.line(y)), w.screen.dump()
    w.resize(24, 36)
    w.settle(0.2)
    check_screen(w.screen, 36)
    assert not w.screen.find("the disk is full") and w.screen.find("failed"), w.screen.dump()
    eq(w.close(), 0, "ends clean")


def every_size():
    """From a sliver to a wall of a screen, the downloads, the line and the results: no crash, nothing past the edge."""
    mock(slow=0)
    secret()
    w = window(34, 100)
    w.has("finished")
    sizes = [(2, 2), (2, 8), (3, 8), (6, 20), (10, 30), (12, 40), (20, 44), (24, 62), (30, 60), (24, 84), (30, 104), (50, 238),
             (70, 400), (8, 100), (3, 300)]
    for stage in ("downloads", "line", "results"):
        if stage == "line":
            w.keys("/", "d", "e", "b", "i", "a", "n")
        elif stage == "results":
            w.resize(24, 100)
            w.keys("\r")
            w.has("found", 8)
        for rows, cols in sizes:
            w.resize(rows, cols)
            w.settle(0.12)
            assert not w.dead, f"it ended at {rows}x{cols} ({stage}): {w.tail[-1500:].decode('utf-8', 'replace')}"
            check_screen(w.screen, cols)
    eq(w.close(), 0, "ends clean")


def search():
    """/ to the line (Prowlarr woken while you type), Enter: the sites answer one by one, a slow one holding up nothing;
    the results replace the list, the best seeded first; Enter on one adds it from its hash (no site, no key) and says
    so; one with only a site's link goes as a link; Esc: the downloads again."""
    mock(slow=2.5)
    secret()
    w = window(34, 100)
    w.has("finished")
    s = w.screen
    w.keys("/")
    assert any("--busy" in c for c in calls("kawa-prowlarr")), "Prowlarr woken as the line takes the keyboard"
    assert 25 not in s.modes, "foot's own cursor hidden: the screen draws its caret (§7 Field)"
    eq(s.line(0)[4:12], "torrents", "the heading stays; the line under it, after a blank line")
    eq({s.cells[1][x][:2] for x in range(2, s.cols - 2)}, {("\U000ff083", 16)}, "the box's top line on the row under the heading (S246.6)")
    eq(cellstr(s, 1)[:2] + cellstr(s, 1)[-2:], "\U000ff082\U000ff084\U000ff085\U000ff086", "its corners, the stair beside them")
    eq(cellstr(s, 3)[:2] + cellstr(s, 3)[-2:], "\U000ff089\U000ff08b\U000ff08c\U000ff08d", "its bottom on the row under the line")
    eq((s.cells[2][0][:2], s.cells[2][s.cols - 1][:2]), ((FIELD_L, 16), (FIELD_R, 16)), "its walls at the window's first and last columns, in the accent: the keyboard is here")
    eq(s.cells[2][2][:2], (CARET, 16), "the one caret (U+FF012, the accent) 12 px in from the wall, no ghost words, no chevron")
    assert not any(s.cells[y][0][2] == 24 for y in range(s.rows)), "no cursor's band while you type"
    one_accent(s, "the line")
    for c in "debian":
        w.keys(c)
    eq(cellstr(s, 2)[2:9], "debian" + CARET, "typed from the box's third column, the caret after it")
    w.keys("\r")
    w.has("debian-13.1.0-amd64-netinst.iso", 5)
    assert not s.find("Nosferatu"), "the results in the list's place\n" + s.dump()
    assert w_icon("HOURGLASS") in s.line(2) or s.find("7 found"), "the hourglass in the count's place while a site is still asked\n" + s.dump()
    w.has("7 found", 8)
    y1, y2, dead = row_of(w, "netinst.iso"), row_of(w, "DVD x86_64"), row_of(w, "woody")
    assert y1 < y2 < dead, "the best seeded first, none seeding last"
    eq(y1, 4, "on the list's first line: the heading, the search line, each after a blank line")
    eq(row_of(w, "DVD x86_64"), 6, "a row every second line")
    on(w, "netinst.iso")
    eq(cellstr(s, y1)[83], w_icon("SPROUT"), "the seedling at the state's column's right end (S246.7)")
    eq(end_of(s, y1, "1204"), 91, "how many share it right-aligned after it, where the state ends")
    eq(end_of(s, y1, "754 MB"), 70, "its size right-aligned in the pips' column")
    eq(end_of(s, 2, "7 found"), 91, "the count right-aligned in the state's column")
    eq(s.cells[dead][5][1], 22, "none seeding: faint")
    one_accent(s, "the results")
    w.keys("\r")
    a = asked("add")[-1]
    assert a["kind"] == "magnet" and ("ab" * 20) in a["value"] and "apikey" not in a["value"], a
    eq(a["source"], "thepiratebay", "where it was found")
    w.has("added: debian-13.1.0-amd64-netinst.iso", 3)
    assert s.find("woody"), "the results stay until Esc"
    w.keys("j", "j")
    on(w, "debian live 13")
    w.keys("\r")
    eq(asked("add")[-1]["kind"], "url", "no hash: its link")
    w.keys("\x1b")
    w.has("Nosferatu", 3)
    assert not s.find("woody") and not s.find(FIELD_L), "Esc: the downloads, the box gone\n" + s.dump()
    eq((cellstr(s, 2)[1:7], row_of(w, "Tears of Steel")), ("active", 4), "the list back on its first line, under its label")
    w.keys("/", *"debian", "\r")
    w.has("7 found", 1)                            # (the same search again: from memory, at once)
    eq(w.close(), 0, "ends clean")
    assert any("--idle" in c for c in calls("kawa-prowlarr")), "Prowlarr told it may sleep"


def no_key_no_prowlarr():
    """What stops a search is said where its results would be, in words, with a failure's mark."""
    mock()
    w = window()
    w.has("finished")
    w.keys("/", "x", "\r")
    w.has("no Prowlarr key", 5)
    assert w.screen.find("repair"), w.screen.dump()
    eq(w.close(), 0, "ends clean")


def prowlarr_down():
    """Prowlarr that says it will not start: said at once, not after a minute and a half of waiting."""
    with open(os.path.join(TMP, "stubs/kawa-prowlarr"), "w", encoding="utf-8") as f:
        f.write("#!/bin/sh\nexit 1\n")
    mock()
    os.environ["KAWA_PROWLARR_URL"] = "http://127.0.0.1:1"
    secret()
    w = window()
    w.has("finished")
    w.keys("/", "x", "\r")
    w.has("Prowlarr did not start", 6)
    eq(w.close(), 0, "ends clean")


def first_view():
    """Nothing downloaded yet: the window opens on the search line, the caret there."""
    mock(("--empty",))
    w = window()
    w.has("nothing yet", 5)
    w.settle(0.3)
    eq(w.screen.cells[2][2][:2], (CARET, 16), "the caret in the box")
    eq(w.screen.cells[2][0][:2], (FIELD_L, 16), "the box has the keyboard: its hairline the accent")
    eq(w.close(), 0, "ends clean")


def offer_enter():
    """A magnet on the clipboard as the window opens: offered on one line, first, the cursor on it; Enter adds it, says so,
    and the line goes."""
    mock()
    H = "12" * 20
    clip(f"magnet:?xt=urn:btih:{H}&dn=From.The.Clipboard")
    w = window()
    w.has("From The Clipboard", 5)
    s = w.screen
    y = row_of(w, "From The Clipboard")
    eq(y, 2, "first")
    eq(s.line(y)[2], w_icon("MAGNET"), "the magnet's icon")
    on(w, "From The Clipboard")
    assert cellstr(s, y).rstrip().endswith("\U000ff002 add") and "\U000ff065" in s.line(y), f"Enter's tile, then add: {s.line(y)!r}"
    eq(asked("add"), [], "nothing added before Enter")
    w.keys("\r")
    a = asked("add")[-1]
    eq(a["kind"], "magnet", "Enter adds it")
    assert H in a["value"], a
    w.has("added: From The Clipboard", 3)
    assert not s.find("From The Clipboard ") or row_of(w, "added: From The Clipboard") == s.rows - 1, "offered once\n" + s.dump()
    eq(w.close(), 0, "ends clean")


def offer_other_key():
    """Any other key leaves the offer, adding nothing: a move lands on what stood under it; / goes on to the line. A magnet
    already downloading, or a link that is no magnet, is not offered."""
    mock()
    clip("magnet:?xt=urn:btih:" + "12" * 20 + "&dn=From.The.Clipboard")
    w = window()
    w.has("From The Clipboard", 5)
    w.keys("j")
    w.settle(0.2)
    assert not w.screen.find("From The Clipboard"), "j: the offer left\n" + w.screen.dump()
    on(w, "Tears of Steel")
    eq(asked("add"), [], "leaving it adds nothing")
    eq(w.close(), 0, "ends clean")
    w = window()
    w.has("From The Clipboard", 5)
    w.keys("/")
    assert not w.screen.find("From The Clipboard") and w.screen.cells[2][2][0] == CARET, "/: left, and on to the line\n" + w.screen.dump()
    eq(w.close(), 0, "ends clean")
    for text in ("magnet:?xt=urn:btih:" + "b" * 40 + "&dn=already", "https://example.org/a.torrent", "0123456789abcdef0123456789abcdef01234567"):
        clip(text)
        w = window()
        w.has("finished")
        w.settle(0.5)
        assert not any(w_icon("MAGNET") in w.screen.line(y) for y in range(2, w.screen.rows)), f"not offered: {text}\n" + w.screen.dump()
        eq(w.close(), 0, "ends clean")


def clipboard_once():
    """The clipboard read once, as the window opens: nothing reads it again — not a focus coming back, not time, not a
    key —, until Ctrl+V asks."""
    mock()
    clip("magnet:?xt=urn:btih:" + "12" * 20 + "&dn=Once")
    w = window()
    w.has("Once", 5)
    w.settle(0.3)
    eq(len(calls("wl-paste")), 1, "read once, as it opened")
    clip("magnet:?xt=urn:btih:" + "13" * 20 + "&dn=Later")
    for _ in range(3):
        os.write(w.fd, b"\x1b[O")
        os.write(w.fd, b"\x1b[I")
        w.settle(0.1)
    w.keys("j", "k", "/", "\x1b")
    end = time.monotonic() + 2
    while time.monotonic() < end:
        w.pump(0.1)
    eq(len(calls("wl-paste")), 1, "never again by itself: no watcher, no timer, no focus")
    assert not w.screen.find("Later"), w.screen.dump()
    w.keys("\x16")
    eq(len(calls("wl-paste")), 2, "Ctrl+V reads it, when asked")
    eq(w.close(), 0, "ends clean")


def paste_key():
    """Ctrl+V adds the clipboard's magnet link, and says so; a clipboard without one says that. A paste (the terminal's
    own) adds what it holds, a page's source and all; on the search line, words are typed."""
    mock()
    w = window()
    w.has("finished")
    m = "magnet:?xt=urn:btih:" + "cd" * 20 + "&dn=Pasted.One"
    clip(m)
    w.keys("\x16")
    eq(asked("add")[-1]["value"], m, "Ctrl+V: the clipboard's magnet added")
    w.has("added: Pasted One", 3)
    for text in ("just words", ""):
        clip(text)
        n = len(asked("add"))
        w.keys("\x16")
        w.has("no magnet link in the clipboard", 3)
        eq(len(asked("add")), n, "nothing added")
    m2 = "magnet:?xt=urn:btih:" + "ce" * 20 + "&dn=From.A.Page"
    w.paste(f'<a href="{m2.replace("&", "&amp;")}">the film</a>')
    eq(asked("add")[-1]["value"], m2, "a page's source, pasted on the list")
    w.keys("/")
    n = len(asked("add"))
    w.paste("hokusai  wave")
    eq(cellstr(w.screen, 2)[2:14], "hokusai wave", "words pasted on the line are typed")
    eq(len(asked("add")), n, "and add nothing")
    eq(w.close(), 0, "ends clean")


def pause_resume():
    """p on the download under the cursor: pauses one that comes, resumes one paused, tries a failed one again (a link's:
    its site asked again); the keys' line says which."""
    mock()
    w = window(34, 100)
    w.has("finished")

    def go(name):
        for _ in range(20):
            if w.screen.cells[row_of(w, name)][0][2] == 24:
                return
            w.keys("j")
        on(w, name)

    go("debian-13.1.0")
    assert "pause" in last(w), last(w)
    w.keys("p")
    eq(asked()[-1], {"op": "pause", "id": "b" * 40}, "p pauses")
    go("The General")
    assert "try again" in last(w), last(w)
    w.keys("p")
    eq(asked()[-1], {"op": "resume", "id": "1" * 40}, "p on a failure: again")
    go("Metropolis")
    w.keys("p")
    eq(asked()[-1], {"op": "retry", "id": "url-ff0022"}, "a link's: its site asked again")
    go("Nosferatu")
    assert "resume" in last(w), last(w)
    w.keys("p")
    eq(asked()[-1], {"op": "resume", "id": "2" * 40}, "p resumes")
    eq(w.close(), 0, "ends clean")


def remove_confirm():
    """d asks once, on the row itself (its name, y and n as tiles); only y removes it, its files kept; Delete asks too."""
    mock()
    w = window()
    w.has("finished")
    for _ in range(3):
        w.keys("j")
    on(w, "debian-13.1.0")
    w.keys("d")
    y = row_of(w, "remove debian-13.1.0-amd64-DVD-1.iso?")
    eq(w.screen.cells[y][0][2], 24, "asked on its own row")
    tiled = "".join(chr(0xff000 + ord(c) % 0x80) if ord(c) >= 0x100000 else c for c in w.screen.line(y))   # (S246.2: a sign dropped or raised)
    assert "\U000ff079" in tiled and "\U000ff06e" in tiled, f"y and n as tiles: {w.screen.line(y)!r}"
    w.keys("n")
    eq(asked("remove"), [], "n keeps it")
    assert w.screen.find("debian-13.1.0-amd64-DVD-1.iso") and not w.screen.find("remove debian"), w.screen.dump()
    w.keys("d", "y")
    eq(asked()[-1], {"op": "remove", "id": "b" * 40}, "d y removes it, nothing about its files")
    w.keys(b"\x1b[3~")
    assert w.screen.find("remove "), "Delete asks too\n" + w.screen.dump()
    w.keys("x")
    eq(len(asked("remove")), 1, "any other key keeps it")
    eq(w.close(), 0, "ends clean")


def no_animation():
    """Nothing on the screen moves (S225.18): with bytes coming, a magnet being looked for and a site asked, the window
    sets no timer and draws nothing until the engine says something new or a key is pressed."""
    mock()
    w = window()
    w.has("finished")
    w.settle(0.5)
    before, shown = w.screen.updates, w.screen.dump()
    end = time.monotonic() + 3
    while time.monotonic() < end:
        w.pump(0.1)
    eq(w.screen.updates, before, "no frame drawn on a timer: nothing animates")
    eq(w.screen.dump(), shown, "the same screen")
    for name in ("Night of the Living", "Sintel"):
        assert w_icon("DOWNLOAD" if name.startswith("Night") else "HOURGLASS") == w.screen.line(row_of(w, name))[2], "a still sign"
    w.keys("j")
    assert w.screen.updates > before, "a key draws"
    eq(w.close(), 0, "ends clean")
    import app
    a = app.App()
    a.connected = True
    eq(a.next_wait(), None, "the loop waits for the tty, the engine or a signal: no timeout")


def hand_over():
    """A link clicked with no window: added, one notice 'added: NAME', no window (S206.2). The launcher: a window. With one
    open: added there, a notice, the window asks for you, no second window. Each exit right."""
    mock()
    me = [sys.executable, os.path.join(REPO, "bin/kawa-torrents")]
    m0 = "magnet:?xt=urn:btih:" + "56" * 20 + "&dn=Clicked.Alone"
    r = subprocess.run([*me, "--open", m0], capture_output=True, text=True, check=False)
    eq(r.returncode, 0, r.stderr)
    eq(len(calls("kawa-term")), 0, "no window put in front of you for a link")
    eq(asked("add")[-1]["value"], m0, "added by the engine")
    n = calls("notify-send")
    eq(len(n), 1, "one notice")
    assert "added: Clicked Alone" in n[0], n
    r = subprocess.run([*me, "--open"], capture_output=True, text=True, check=False)
    eq(r.returncode, 0, r.stderr)
    c = calls("kawa-term")
    eq(len(c), 1, "the launcher: a window")
    assert "--app kawa-torrents Torrents" in c[0], c
    m = "magnet:?xt=urn:btih:" + "34" * 20 + "&dn=From.The.Browser"
    w = window()
    w.has("finished")
    r = subprocess.run([*me, "--open", m], capture_output=True, text=True, check=False)
    eq(r.returncode, 0, r.stderr)
    eq(len(calls("kawa-term")), 1, "no second window")
    eq(asked("add")[-1]["value"], m, "added to the one open")
    w.settle(0.2)
    eq(w.screen.bells, 1, "the window asks for you (foot: a bell; dwl: its workspace lit)")
    assert any("added: From The Browser" in n for n in calls("notify-send")), calls("notify-send")
    r = subprocess.run([*me, "--open", "https-not-a-link"], capture_output=True, text=True, check=False)
    eq(r.returncode, 1, "not a link")
    assert any("not a magnet link" in n for n in calls("notify-send")), calls("notify-send")
    r = subprocess.run([*me, "--open"], capture_output=True, text=True, check=False)
    eq(r.returncode, 0, "the launcher, with a window open")
    w.settle(0.2)
    assert w.screen.bells >= 2, "the launcher's entry with the window elsewhere: it asks for you too"
    # a second window started directly goes the same way, its link handed over
    r = subprocess.run([*me, m], capture_output=True, text=True, check=False)
    eq(r.returncode, 0, r.stderr)
    eq(len(calls("kawa-term")), 1, "still no second window")
    # add, with no window asked for
    r = subprocess.run([*me, "add", m, "no-link"], capture_output=True, text=True, check=False)
    eq(r.returncode, 1, "one of them no link")
    assert "added: " in r.stdout and "not a magnet link" in r.stderr, (r.stdout, r.stderr)
    eq(w.close(), 0, "ends clean")


def engine_lost():
    """The engine gone from under the window: it says so, keeps its place, and is back the moment the engine is."""
    p = mock()
    w = window()
    w.has("finished")
    p.kill()
    p.wait(5)
    w.has("the engine does not answer", 5)
    assert w.screen.find("finished"), "what it knew stays"
    assert not w.dead
    os.unlink(os.path.join(os.environ["XDG_RUNTIME_DIR"], "kawa-torrents.sock"))
    p = mock()
    end = time.monotonic() + 6
    while w.screen.find("the engine does not answer") and time.monotonic() < end:
        w.pump(0.1)
    assert not w.screen.find("the engine does not answer"), w.screen.dump()
    eq(w.close(), 0, "ends clean")


def hostile_names():
    """A torrent's name is a stranger's words: an escape, a bell, a writing-direction override never reach the terminal."""
    import common as cm
    bad = "evil\x1b[2J\x1b]0;owned\x07name‮.mkv"
    out = cm.reading(bad)
    assert "\x1b" not in out and "\x07" not in out and "‮" not in out, repr(out)
    # through the real engine: a magnet's name, as a stranger's link would have it
    e = spawn_engine()
    c = e.client()
    c.ask({"op": "add", "kind": "magnet", "value": "magnet:?xt=urn:btih:" + "ef" * 20 + "&dn=" + urllib.parse.quote(bad)})
    r = c.wait(lambda: c.rows.get("ef" * 20), 10, "its row")
    assert "\x1b" not in r["name"] and "‮" not in r["name"], repr(r["name"])
    c.close()
    e.stop()


def single_window():
    """One window: the lock is the file kawa-downloads looks at, and dies with the process, however it ends."""
    mock()
    w = window()
    w.has("finished")
    r = subprocess.run([os.path.join(REPO, "bin/kawa-downloads"), "--help"], capture_output=True, text=True, check=False)
    eq(r.returncode, 0, r.stderr)
    import cli
    assert cli.window_open(), "held while it is open"
    os.kill(w.pid, signal.SIGKILL)
    os.waitpid(w.pid, 0)
    w.dead = True
    assert not cli.window_open(), "gone with it"


def terminal_restored():
    """Hung up, killed by TERM, q, Ctrl+Q: the terminal is put back each time, its modes off."""
    mock()
    for how in ("q", "ctrl-q", "term", "hup"):
        w = window(34, 80)
        w.has("finished")
        if how == "q":
            w.keys("q")
        elif how == "ctrl-q":
            w.keys(b"\x11")
        elif how == "term":
            os.kill(w.pid, signal.SIGTERM)
        else:
            os.kill(w.pid, signal.SIGHUP)
        end = time.monotonic() + 5
        while not w.dead and time.monotonic() < end:
            w.pump(0.05)
        for mode in (1003, 1006, 1004, 2004, 1049):
            assert mode not in w.screen.modes, f"{how}: mode {mode} left on"
        eq(w.screen.shape, 0, f"{how}: the terminal's own cursor back")
        _, status = os.waitpid(w.pid, 0)
        eq(status, 0, f"{how}: ends clean")


def frame():
    """Not a check: the screen at 100 × 24 on the mock, as text (icons by name), for the eyes. FRAME_AT: downloads,
    results, offer."""
    at = os.environ.get("FRAME_AT", "downloads")
    mock(slow=0)
    secret()
    if at == "offer":
        clip("magnet:?xt=urn:btih:" + "12" * 20 + "&dn=Hokusai.Thirty-six.Views.of.Mount.Fuji.1080p")
    w = window(34, 100)
    w.has("finished" if at != "offer" else "Hokusai")
    if at == "results":
        w.keys("/", *"debian", "\r")
        w.has("found", 8)
    w.settle(0.4)
    names = {v: k for k, v in icons_().items()}
    for y in range(w.screen.rows):
        out = []
        for c, *_ in w.screen.cells[y]:
            if c and ord(c[0]) >= 0xf0000:
                n = names.get(c, "")
                out.append("▶" if c == POINTER else "█" if c == CARET else "●" if c == PIP_ON else "·" if c == PIP_OFF else "▌" if n == "BAND_EDGE" else ">" if n == "CHEVRON_RIGHT" else "■" if n == "READ" else "□" if n == "READ_OFF"
                           else "▣" if n.startswith("READ_") else "⇣" if n == "DOWNLOAD" else "⧗" if n == "HOURGLASS"
                           else "✓" if n == "CHECK" else "✘" if n == "CROSS" else "‖" if n == "PAUSE" else "U" if n == "MAGNET"
                           else "♣" if n == "SPROUT" else "[" if c == "\U000ff001" else "]" if c == "\U000ff002"
                           else chr(ord(c) - 0xff000) if 0xff020 <= ord(c) < 0xff07f else "?")
            else:
                out.append(c if c else "")
        print("".join(out).rstrip())
    w.close()


# ── Prowlarr ────────────────────────────────────────────────────────────────────────────────
class FakeProwlarr(BaseHTTPRequestHandler):
    """Prowlarr's API, as far as add and tend ask: what it says lives on the server object."""
    def log_message(self, *a):
        pass

    def reply(self, data, code=200):
        body = json.dumps(data).encode()
        self.send_response(code)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def body(self):
        n = int(self.headers.get("Content-Length") or 0)
        return json.loads(self.rfile.read(n) or b"null")

    def do_GET(self):
        d = self.server.d
        p = self.path.split("?")[0]
        if p.endswith("/indexer"):
            self.reply(list(d["indexers"].values()))
        elif p.endswith("/indexerstatus"):
            self.reply(d["status"])
        elif p.endswith("/indexer/schema"):
            self.reply([{"definitionName": n, "fields": []} for n in d["known"]])
        elif p.endswith("/appprofile"):
            self.reply([{"id": 1}])
        else:
            self.reply({}, 404)

    def do_POST(self):
        d = self.server.d
        p = self.path.split("?")[0]
        b = self.body()
        if p.endswith("/indexer/test"):
            d["tests"].append(b["id"])
            self.reply({} if b["id"] in d["answering"] else [{"errorMessage": "no"}], 200 if b["id"] in d["answering"] else 400)
        elif p.endswith("/indexer"):
            if b.get("enable") and "forceSave" not in self.path and b["definitionName"] in d["unreachable"]:
                self.reply([{"errorMessage": "cannot reach"}], 400)
                return
            b["id"] = d["next"] = d["next"] + 1
            d["indexers"][b["id"]] = b
            self.reply(b)
        elif p.endswith("/command"):
            d["commands"].append(b["name"])
            self.reply({"id": 9, "status": "completed"})
        else:
            self.reply({}, 404)

    def do_PUT(self):
        i = int(self.path.split("?")[0].rsplit("/", 1)[1])
        self.server.d["indexers"][i] = self.body()
        self.reply({})

    def do_DELETE(self):
        i = int(self.path.split("?")[0].rsplit("/", 1)[1])
        del self.server.d["indexers"][i]
        self.reply({})


def fake_prowlarr(indexers=(), **kw):
    srv = ThreadingHTTPServer(("127.0.0.1", 0), FakeProwlarr)
    srv.daemon_threads = True
    srv.d = {"indexers": {i["id"]: i for i in indexers}, "status": [], "known": [], "answering": set(), "tests": [], "commands": [],
             "unreachable": set(), "next": 100, **kw}
    threading.Thread(target=srv.serve_forever, daemon=True).start()
    os.environ["KAWA_PROWLARR_URL"] = f"http://127.0.0.1:{srv.server_address[1]}"
    return srv.d


def run_prowlarr(cmd, key="k" * 32):
    return subprocess.run([sys.executable, "-I", os.path.join(LIB, "prowlarr.py"), cmd], input=key, capture_output=True, text=True, check=False)


def ix(i, name, on=True):
    return {"id": i, "definitionName": name, "name": name, "enable": on}


def prowlarr_tend():
    """Those that fail are rested and tried again each time; what you switched off stays; a whole network down rests nothing."""
    d = fake_prowlarr([ix(1, "nyaasi"), ix(2, "SubsPlease"), ix(3, "yts", on=False), ix(4, "Knaben")], status=[{"indexerId": 2}], answering={1, 3, 4})
    r = run_prowlarr("tend")
    eq(r.returncode, 0, r.stderr)
    eq(d["indexers"][2]["enable"], False, "the failing one rested")
    assert "SubsPlease: rested" in r.stdout, r.stdout
    assert "CheckHealth" in d["commands"], "its page told at once"
    rested = os.path.join(STATE, "rested")
    eq(open(rested).read().split(), ["2"], "noted")
    eq(d["indexers"][3]["enable"], False, "the one you switched off stays")
    eq(sorted(set(d["tests"])), [2], "only those with a failure are tested")
    # next time it answers: on again; yours still off
    d["status"], d["tests"] = [], []
    d["answering"].add(2)
    r = run_prowlarr("tend")
    eq(d["indexers"][2]["enable"], True, "back")
    assert "answers again" in r.stdout, r.stdout
    eq(open(rested).read().split(), [], "not rested any more")
    eq(d["indexers"][3]["enable"], False, "yours is yours")
    # everything failing: it is the network, not the sites
    d = fake_prowlarr([ix(1, "nyaasi"), ix(2, "Knaben")], status=[{"indexerId": 1}, {"indexerId": 2}], answering=set())
    r = run_prowlarr("tend")
    eq((d["indexers"][1]["enable"], d["indexers"][2]["enable"]), (True, True), "nothing rested when none answers")
    # one you switched on yourself is yours again
    d = fake_prowlarr([ix(5, "SubsPlease", on=True)], answering={5})
    os.makedirs(STATE, exist_ok=True)
    with open(rested, "w") as f:
        f.write("5\n")
    run_prowlarr("tend")
    eq(open(rested).read().split(), [], "yours again")
    # no Prowlarr: exit 2, said
    os.environ["KAWA_PROWLARR_URL"] = "http://127.0.0.1:1"
    r = run_prowlarr("tend")
    eq(r.returncode, 2, "no answer")
    assert "did not answer" in r.stderr, r.stderr


def prowlarr_add():
    """The usual sites each added once; Tokyo Toshokan out; one that cannot be reached saved rested, not failing."""
    import prowlarr as pr
    wanted = [n for n, _ in pr.INDEXERS]
    assert "tokyotosho" not in [n.lower() for n in wanted], "out of the list"
    d = fake_prowlarr([ix(1, "nyaasi"), ix(2, "tokyotosho")], known=wanted, unreachable={"SubsPlease"})
    r = run_prowlarr("add")
    eq(r.returncode, 0, r.stderr)
    assert 2 not in d["indexers"], "Tokyo Toshokan taken out"
    names = sorted(i["definitionName"] for i in d["indexers"].values())
    eq(names, sorted(wanted), "each once")
    sub = next(i for i in d["indexers"].values() if i["definitionName"] == "SubsPlease")
    eq(sub["enable"], False, "the one that cannot be reached: saved, rested")
    assert str(sub["id"]) in open(os.path.join(STATE, "rested")).read().split(), "noted: the next tend tries it"
    r = run_prowlarr("add")
    assert "all 7 in place" in r.stdout, r.stdout
    os.environ["KAWA_PROWLARR_URL"] = "http://127.0.0.1:1"
    eq(run_prowlarr("add").returncode, 2, "no Prowlarr")


def prowlarr_search():
    """A site Prowlarr is letting rest answers 400: no results, no trouble. secret() takes the key only from a private file."""
    import prowlarr as pr
    os.environ["KAWA_PROWLARR_URL"] = "http://127.0.0.1:1"
    p = os.path.join(HOME, ".config/fedokawaii/secrets.sh")
    os.makedirs(os.path.dirname(p), exist_ok=True)
    with open(p, "w") as f:
        f.write("# a comment\nOTHER=1\nPROWLARR_API_KEY=" + "a" * 32 + "\n")
    os.chmod(p, 0o600)
    eq(pr.secret(), "a" * 32, "its key")
    os.chmod(p, 0o644)
    eq(pr.secret(), "", "not a private file: not read")
    os.chmod(p, 0o600)
    with open(p, "w") as f:
        f.write("PROWLARR_API_KEY=short\n")
    eq(pr.secret(), "", "not a key")
    os.remove(p)
    eq(pr.secret(), "", "no file")


if __name__ == "__main__":
    fn = globals().get(sys.argv[1]) if len(sys.argv) > 1 else None
    if fn is None or not callable(fn):
        print("usage: torrents_checks.py SCENARIO", file=sys.stderr)
        sys.exit(2)
    fn()

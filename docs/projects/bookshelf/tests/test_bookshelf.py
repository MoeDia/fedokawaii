"""Runs against a real PostgreSQL: a database of its own is made for the run and dropped after.
Needs PGHOST/PGUSER (or a local server) as psql does; nothing is mocked."""
import os
import threading
import time
import unittest
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

import psycopg
import uvicorn

ROOT = Path(__file__).resolve().parent.parent
NAME = f"bookshelf_test_{os.getpid()}"


def setUpModule():
    with psycopg.connect("dbname=postgres", autocommit=True) as conn:
        conn.execute(f'CREATE DATABASE "{NAME}"')
    os.environ["DATABASE_URL"] = f"dbname={NAME}"
    from bookshelf import app

    global server, base
    server = uvicorn.Server(uvicorn.Config(app.app, host="127.0.0.1", port=0, log_level="warning"))
    threading.Thread(target=server.run, daemon=True).start()
    while not server.started:
        time.sleep(0.02)
    base = f"http://127.0.0.1:{server.servers[0].sockets[0].getsockname()[1]}"


def tearDownModule():
    server.should_exit = True
    with psycopg.connect("dbname=postgres", autocommit=True) as conn:
        conn.execute(f'DROP DATABASE "{NAME}" WITH (FORCE)')


def get(path):
    return call(urllib.request.Request(base + path))


def post(path, **fields):
    data = urllib.parse.urlencode(fields).encode()
    return call(urllib.request.Request(base + path, data=data))


def call(request):
    try:
        with urllib.request.urlopen(request) as r:
            return r.status, r.read().decode()
    except urllib.error.HTTPError as e:
        with e:
            return e.code, e.read().decode()


class Shelf(unittest.TestCase):
    def setUp(self):
        with psycopg.connect(os.environ["DATABASE_URL"]) as conn:
            conn.execute((ROOT / "schema.sql").read_text())
            conn.execute((ROOT / "seed.sql").read_text())

    def test_page_lists_the_books_with_progress(self):
        status, html = get("/")
        self.assertEqual(status, 200)
        self.assertIn('<progress max="248" value="124"', html)
        self.assertIn("page 124 of 248", html)
        self.assertIn("not started", html)

    def test_search_finds_by_title_and_by_author(self):
        self.assertIn("Kokoro", get("/books?q=kokoro")[1])
        found = get("/books?q=yoshikawa")[1]
        self.assertIn("Musashi", found)
        self.assertNotIn("Kokoro", found)
        self.assertIn("no book matches", get("/books?q=zzz")[1])

    def test_search_wildcards_are_plain_text(self):
        self.assertIn("no book matches", get("/books?q=%25")[1])
        self.assertIn("no book matches", get("/books?q=K_koro")[1])

    def test_a_note_in_the_search_cannot_inject_sql(self):
        status, html = get("/books?q=" + urllib.parse.quote("'; DROP SCHEMA shelf CASCADE; --"))
        self.assertEqual(status, 200)
        self.assertIn("Kokoro", get("/books")[1])

    def test_reading_progress_is_saved_per_day(self):
        status, html = post("/books/3/read", page="50")
        self.assertEqual((status, "page 50 of 175" in html), (200, True))
        post("/books/3/read", page="60")
        with psycopg.connect(os.environ["DATABASE_URL"]) as conn:
            rows = conn.execute("SELECT page FROM shelf.reads WHERE book_id = 3").fetchall()
        self.assertEqual(rows, [(60,)])

    def test_a_page_past_the_end_or_not_a_number_is_refused(self):
        for page in ("176", "0", "-3", "abc", ""):
            status, html = post("/books/3/read", page=page)
            self.assertEqual(status, 422, page)
            self.assertIn('role="alert"', html)
        self.assertEqual(post("/books/99/read", page="1")[0], 422)
        self.assertIn("not started", get("/books?q=snow")[1])

    def test_add_a_book_with_a_new_and_an_old_author(self):
        status, html = post("/books", title="Botchan", author="Natsume Soseki", pages="190")
        self.assertEqual(status, 200)
        self.assertIn("Botchan", html)
        with psycopg.connect(os.environ["DATABASE_URL"]) as conn:
            self.assertEqual(conn.execute("SELECT count(*) FROM shelf.authors").fetchone()[0], 3)
        self.assertEqual(post("/books", title="Botchan", author="Natsume Soseki", pages="190")[0], 409)
        self.assertEqual(post("/books", title="", author="x", pages="3")[0], 422)
        self.assertEqual(post("/books", title="x", author="y", pages="0")[0], 422)

    def test_titles_are_escaped(self):
        post("/books", title="<b>bold</b>", author="A & B", pages="10")
        html = get("/books")[1]
        self.assertIn("&lt;b&gt;bold&lt;/b&gt;", html)
        self.assertIn("A &amp; B", html)
        self.assertNotIn("<b>", html)

    def test_schema_refuses_bad_rows(self):
        with psycopg.connect(os.environ["DATABASE_URL"]) as conn:
            with self.assertRaises(psycopg.errors.CheckViolation):
                conn.execute("INSERT INTO shelf.books (title, author_id, pages) VALUES ('x', 1, 0)")
            conn.rollback()
            with self.assertRaises(psycopg.errors.ForeignKeyViolation):
                conn.execute("INSERT INTO shelf.reads (book_id, page) VALUES (99, 1)")


if __name__ == "__main__":
    unittest.main()

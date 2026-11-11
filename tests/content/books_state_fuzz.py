#!/usr/bin/env python3
"""books_state_fuzz.py — kawa-books' list (its ROWS pass) over its kept memory of every size and shape
(S60.3): pages.json (the page counts it keeps: missing, a folder, noise, JSON of another type, entries
whose count is text, negative, huge, a float, a list) and zathura's bookmarks.sqlite (missing, noise,
another schema, rows whose page is text, NULL, negative, huge, a float or bytes, whose time is in no
format, whose file is NULL or a number). The list must come out every time, nothing on stderr, every
line six fields, every row exactly as wide as asked, and pages.json left a dict. Failures print the seed.

    python3 -B -I books_state_fuzz.py KAWA_BOOKS DIR [--rounds N] [--seed S]"""
import argparse
import json
import os
import random
import re
import shutil
import sqlite3
import subprocess
import sys
import unicodedata

ap = argparse.ArgumentParser()
ap.add_argument("books")
ap.add_argument("dir")
ap.add_argument("--rounds", type=int, default=150)
ap.add_argument("--seed", type=int, default=None)
a = ap.parse_args()
ROWS = re.search(r"read -r -d '' ROWS <<'PY' \|\| true\n(.*?)\nPY\n", open(a.books).read(), re.S).group(1)
EXT = ["pdf", "epub", "mobi", "fb2", "xps", "oxps", "cbz", "cbr", "cb7"]
WIDTH = 45
NAMES = ["Reading Now.pdf", "Flow.epub", "Comic.cbz", "日本語の本.epub", "Old.mobi", "Tale.fb2"]
ENV = {"PATH": "/usr/bin:/bin", "LANG": "C.UTF-8", "ICON_BOOK": "B", "ICON_READ": "#", "ICON_READ_OFF": "."}


def odd(r):
    return r.choice([None, "12", "", -1, -10 ** 12, 0, 10 ** 15, 2.5, float("1e308"), True, [], {}, [3], "x" * 30])


def pages_json(r, path, books):
    shape = r.choice(["missing", "folder", "noise", "other", "entries", "entries", "entries"])
    if shape == "missing":
        return shape
    if shape == "folder":
        os.makedirs(path)
        return shape
    with open(path, "wb") as f:
        if shape == "noise":
            f.write(r.randbytes(r.randrange(1, 5000)))
        elif shape == "other":
            f.write(json.dumps(r.choice([[], [1, 2], "x", 3, None, True, {"a": 1}])).encode())
        else:
            d = {}
            for n in books:
                st = os.stat(n)
                d[n] = r.choice([[st.st_size, int(st.st_mtime), odd(r)], [st.st_size, int(st.st_mtime), r.randrange(1, 900)],
                                 [st.st_size], [], odd(r), [st.st_size, int(st.st_mtime)], [odd(r), odd(r), odd(r)]])
            f.write(json.dumps(d).encode())
    return shape


def bookmarks(r, path, books):
    shape = r.choice(["missing", "noise", "schema", "rows", "rows", "rows"])
    if shape == "missing":
        return shape
    if shape == "noise":
        with open(path, "wb") as f:
            f.write(r.randbytes(r.randrange(1, 9000)))
        return shape
    con = sqlite3.connect(path)
    if shape == "schema":
        con.execute("CREATE TABLE fileinfo (file TEXT)")
        con.execute("INSERT INTO fileinfo VALUES ('x')")
    else:
        con.execute("CREATE TABLE fileinfo (file, page, time)")
        for _ in range(r.randrange(0, 12)):
            file = r.choice(books + [None, 7, b"\xff", "/elsewhere/" + os.path.basename(r.choice(books)), ""])
            page = r.choice([r.randrange(0, 2000), "12", "x", None, -5, 10 ** 15, 2.5, b"\x00", 10 ** 18, -10 ** 18])
            when = r.choice(["2026-11-01 10:00:00", "2099-01-01 00:00:00", "1970-01-01 00:00:00", "yesterday", None, 5,
                             "2026-02-30 10:00:00", "9999-12-31 23:59:59", b"\xff", ""])
            con.execute("INSERT INTO fileinfo VALUES (?, ?, ?)", (file, page, when))
    con.commit()
    con.close()
    return shape


def cols(s):
    return sum(0 if unicodedata.category(c) in ("Mn", "Me", "Cf") else 2 if unicodedata.east_asian_width(c) in "WF" else 1
               for c in s)


seed = a.seed if a.seed is not None else random.randrange(10 ** 9)
print(f"seed {seed}")
fails = 0
for n in range(a.rounds):
    r = random.Random(seed * 1000 + n)
    shutil.rmtree(a.dir, ignore_errors=True)
    lib, cache, data = (os.path.join(a.dir, d) for d in ("books", "cache", "data"))
    for d in (lib, cache, data):
        os.makedirs(d)
    books = []
    for name in r.sample(NAMES, r.randrange(1, len(NAMES) + 1)):
        p = os.path.join(lib, name)
        with open(p, "wb") as f:
            f.write(b"%PDF-1.4 not really" if name.endswith(".pdf") else b"PK not really")
        books.append(p)
    pj, db = os.path.join(cache, "pages.json"), os.path.join(data, "bookmarks.sqlite")
    shape = f"pages.json {pages_json(r, pj, books)}, bookmarks {bookmarks(r, db, books)}"
    p = subprocess.run(["python3", "-I", "-c", ROWS, lib, cache, db, str(WIDTH)] + EXT, env=ENV, capture_output=True,
                       timeout=60)
    why = []
    out = p.stdout.decode("utf-8", "surrogateescape").splitlines()
    if p.returncode or p.stderr:
        why.append(f"exit {p.returncode}: {p.stderr.decode(errors='replace')[-700:]}")
    elif len(out) != len(books):
        why.append(f"{len(out)} rows for {len(books)} books")
    for line in out:
        f = line.split("\t")
        if len(f) != 6 or f[0] not in books:
            why.append(f"line {line!r}")
        elif cols(re.sub("\x1b\\[[0-9;]*m", "", f[1])) != WIDTH:
            why.append(f"row {cols(re.sub(chr(27) + r'\[[0-9;]*m', '', f[1]))} wide, not {WIDTH}: {f[1]!r}")
    try:
        if not isinstance(json.load(open(pj)), dict):
            why.append("pages.json left not a dict")
    except Exception as e:
        if shape.startswith("pages.json folder") is False:
            why.append(f"pages.json left unreadable: {e}")
    if why:
        fails += 1
        print(f"FAIL round {n} (--seed {seed} --rounds {n + 1}): {shape}\n  " + "\n  ".join(why[:3]))
print(f"{a.rounds} rounds, {fails} failed")
sys.exit(1 if fails else 0)

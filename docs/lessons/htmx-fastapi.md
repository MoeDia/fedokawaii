---
id: htmx-fastapi
title: Your server answers htmx
part: 2
minutes: 25
needs: [htmx-first, sql-bookshelf]
standard: 2
software: web 2026-11
---
## remember
```quiz
q: Which attribute keeps only one part of the answer?
a: hx-select
```

## example
A small table, a FastAPI app that answers with list items, and curl asking it:

```file shelf.sql
CREATE TABLE books (id int PRIMARY KEY, title text NOT NULL, pages int NOT NULL, read int NOT NULL);
INSERT INTO books VALUES (1, 'Kokoro', 248, 124), (2, 'Snow Country', 175, 0);
```
```file app.py
from html import escape

import psycopg
from fastapi import FastAPI
from fastapi.responses import HTMLResponse

app = FastAPI()


@app.get("/books", response_class=HTMLResponse)
def books():
    items = []
    with psycopg.connect() as conn:
        for title, pages, read in conn.execute("SELECT title, pages, read FROM books ORDER BY id"):
            items.append(f"<li>{escape(title)}: {read * 100 // pages} %</li>")
    return "\n".join(items)
```
```bash
psql -q -f shelf.sql
uvicorn app:app --log-level warning &
sleep 2
curl -s -w '\n' localhost:8000/books
kill %1
```
```output
<li>Kokoro: 50 %</li>
<li>Snow Country: 0 %</li>
```

## idea
FastAPI turns Python functions into a web server's answers. `app = FastAPI()` makes the app. `@app.get("/books")` above a function says: a GET for /books runs it, and what it returns is the answer.

```term FastAPI
a Python library: each function marked with @app.get or @app.post answers one path
```

```term decorator
a line starting with @ above a def; it hands the function to something, here to the app
```

uvicorn is the server that runs the app: `uvicorn app:app` means the file app.py, the name app in it. It listens on port 8000 until [[Ctrl+C]]; the traceback it then prints is only the stop.

```term uvicorn
the server that runs a FastAPI app: uvicorn FILE:NAME, port 8000 unless --port says other
```

In the example, curl asks as a browser would. Its `-w '\n'` adds a line break: the answer ends without one.

`response_class=HTMLResponse` sends the string as HTML, not as JSON. The answer is a part of a page, made for htmx to swap in. `escape` turns `<`, `>`, `&` and quotes into text, as textContent did on day 100: no title can become an element, so no XSS.

```term POST
a request that sends a change to the server; a GET, the kind you know, only reads
```

`StaticFiles` makes the app serve a folder's files too: your pages, style.css, htmx.min.js. Mounted at /, it answers whatever no function does, so put it last.

```python
app.mount("/", StaticFiles(directory="../site", html=True))
```

```term StaticFiles
serves a folder's files as they are; html=True answers / with index.html
```

## exercise
Warm-up: If day 101's server still runs, stop it with [[Ctrl+C]]. Press [[Super+Return]], then type dojo db and [[Enter]]. Type cd ~/dojo/sql, then nvim app.py. Import escape, psycopg, FastAPI and HTMLResponse as the example does, and make the app. Neovim says psycopg and fastapi could not be resolved: they are in the box, not on the PC. Copy the query from progress.py and put b.id first, after `SELECT` and after `GROUP BY`. Write books(): for each row, an li like `<li>Kokoro, Natsume Soseki: 50 %</li>`, or not started. Join them with "\n". Save and quit with :wq, then type dojo run -t 0 uvicorn app:app --host 0.0.0.0 --port 8000. In a second terminal: curl -s localhost:8000/books.

Real: Stop uvicorn. In app.py, import StaticFiles and add the idea's mount line at the end. Open ../site/index.html and give the list `hx-get="/books" hx-trigger="load"`. Open ../site/main.js: delete from the line `const response = await fetch` to the end. The database is the truth now: remove books.json. Predict: what does Snow Country say? Start uvicorn again, then dojo open and [[Ctrl+R]].

Stretch: A button on each li: `<button hx-post="/books/{book_id}/read" hx-target="#books">+10 pages</button>`. Add `def read(book_id: int):` under `@app.post("/books/{book_id}/read", response_class=HTMLResponse)`. It saves a read for today, 10 pages past the last one, and returns books(). Restart, reload, and click Snow Country's button twice. What does it say now? And dojo run python3 progress.py? Then take the button out: day 104's copy has no server to ask.

```term hx-post
like hx-get, but sends a POST: the server changes something, then answers
```

```term path parameter
a {name} in a path; /books/3/read hands 3 to the function as book_id, an int
```

```term coalesce
coalesce(a, b) gives a, or b when a is NULL: coalesce(max(page), 0) is 0 for no reads yet
```

```term ON CONFLICT
an INSERT ending ON CONFLICT (key) DO UPDATE SET: a row with that key is there? change it
```

```hint
It says not started: Snow Country has no reads, so the percent is NULL, None in Python. The page came from FastAPI, the list from your database.
```
```hint
INSERT INTO shelf.reads (book_id, page) SELECT %s, coalesce(max(page), 0) + 10 FROM shelf.reads WHERE book_id = %s ON CONFLICT (book_id, day) DO UPDATE SET page = excluded.page; excluded is the row that did not go in. Pass (book_id, book_id). The li's f-string then needs single quotes outside. The second click changes today's row: 20 * 100 / 175 is 11, so both say 11 %.
```

## check
```check
run: dojo db >/dev/null && grep -c 'StaticFiles(directory="../site", html=True)' app.py; grep -c 'hx-get="/books" hx-trigger="load"' ../site/index.html; grep -c fetch ../site/main.js; dojo run bash -c 'psql -X -q -c "TABLE shelf.books" >/dev/null 2>&1 || psql -X -q -f bookshelf.sql 2>/dev/null; python3 -B -c "import app; print(app.books())"' | grep -c '^<li>Kokoro, Natsume Soseki: '
in: sql
expect: 1
expect: 1
expect: 0
expect: 1
```

## answer
app.py serves your site and the list from the database; the page asks for it as it loads.

```file app.py
from html import escape

import psycopg
from fastapi import FastAPI
from fastapi.responses import HTMLResponse
from fastapi.staticfiles import StaticFiles

app = FastAPI()

query = """
SELECT b.id, b.title, a.name, max(r.page) * 100 / b.pages
FROM shelf.books b
JOIN shelf.authors a ON a.id = b.author_id
LEFT JOIN shelf.reads r ON r.book_id = b.id
GROUP BY b.id, b.title, a.name, b.pages
ORDER BY b.title
"""


@app.get("/books", response_class=HTMLResponse)
def books():
    items = []
    with psycopg.connect() as conn:
        for book_id, title, author, percent in conn.execute(query):
            done = "not started" if percent is None else f"{percent} %"
            items.append(f"<li>{escape(title)}, {escape(author)}: {done}</li>")
    return "\n".join(items)


app.mount("/", StaticFiles(directory="../site", html=True))
```
```do
cd ../site
sed -i 's|<ul id="books"></ul>|<ul id="books" hx-get="/books" hx-trigger="load"></ul>|' index.html
sed -i '/^const response/,$d' main.js
rm books.json
```

## behind
Why does app.py live in ~/dojo/sql, not in the site? StaticFiles hands out every file in its folder. In the site, anyone at the page could read your app's code. Beside bookshelf.sql it stays yours, and /app.py is a 404.

Why --host 0.0.0.0? Inside the box, uvicorn listens only to the box itself by default. 0.0.0.0 lets the dojo's port reach it. The dojo opens that port to your PC alone, 127.0.0.1, never to the network.

```term 0.0.0.0
listen on every address the machine has; inside the box, the way in from your PC
```

Your browser is the client, the side that asks; app.py is the server. Whoever sits at a client can change its page and ask anything. So the server checks: book_id: int refuses /books/x/read.

A browser may fetch a GET again by itself, or ahead of time. That is why the button posts.

```picture
<svg viewBox="0 0 440 104" role="img" aria-label="the page loads, htmx asks FastAPI for /books, FastAPI asks PostgreSQL, and list items come back into the page">
<g data-step="1"><path class="line" d="M10 30H110V70H10Z"/><text class="ink" x="34" y="55">page</text></g>
<g data-step="2"><path class="line" d="M170 30H270V70H170Z"/><text class="ink" x="186" y="55">FastAPI</text><path class="mark" d="M110 42H170"/></g>
<g data-step="3"><path class="line" d="M330 30H430V70H330Z"/><text class="ink" x="338" y="55">PostgreSQL</text><path class="mark" d="M270 50H330"/></g>
<g data-step="4"><path class="mark" d="M170 62H110"/><text class="ink" x="70" y="92">li, li, li</text></g>
</svg>
```

What your app answers:

```peek
grep -n -e '@app' -e 'app.mount' app.py
```

## mistakes
- The mount line above @app.get: StaticFiles answers /books first, with a 404.
- address already in use: a server from before runs on in the box. Stop it: dojo run pkill uvicorn, or dojo run pkill python3.
- uvicorn without --host 0.0.0.0 in the box: dojo open finds nothing on the port.
- A title put into the li without escape: a book named `<b>` turns the rest of the list bold, and day 100's attack runs.

## quiz
```quiz
q: Fill the gap: @app.___("/books") answers a GET for /books.
a: get
q: Which htmx attribute sends a request that changes something?
a: hx-post
q: Which function turns < into text before it goes into HTML?
a: escape
```

## next
Next: speed and access, measured: bytes, requests, contrast and keys.

## checked
- FastAPI, First Steps, 2026-11: https://fastapi.tiangolo.com/tutorial/first-steps/
- MDN, Client-server overview, 2026-11: https://developer.mozilla.org/en-US/docs/Learn_web_development/Extensions/Server-side/First_steps/Client-Server_overview
- FastAPI, Path Parameters, 2026-11: https://fastapi.tiangolo.com/tutorial/path-params/
- FastAPI, Custom Response, HTMLResponse, 2026-11: https://fastapi.tiangolo.com/advanced/custom-response/
- FastAPI, Static Files, 2026-11: https://fastapi.tiangolo.com/tutorial/static-files/
- Starlette, Static Files (html=True), 2026-11: https://starlette.dev/staticfiles/
- Uvicorn, Settings (--host, --port, --log-level), 2026-11: https://uvicorn.dev/settings/
- htmx, hx-post, 2026-11: https://htmx.org/attributes/hx-post/
- htmx, hx-target, 2026-11: https://htmx.org/attributes/hx-target/
- Python, html.escape, 3.15: https://docs.python.org/3.15/library/html.html
- PostgreSQL, INSERT (ON CONFLICT), 18: https://www.postgresql.org/docs/18/sql-insert.html
- RFC 9110, HTTP Semantics, safe methods (IETF, 2022): https://www.rfc-editor.org/rfc/rfc9110.html#name-safe-methods

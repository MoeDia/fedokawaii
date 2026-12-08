---
id: proj-authors
title: Week 14 project: the authors, live
part: 2
minutes: 25
needs: [htmx-fastapi, proj-shelfpage]
standard: 2
software: web 2026-11
---
## remember
```quiz
q: Fill the gap: @app.___("/books") answers a GET for /books.
a: get
q: Which function turns < into text before it goes into HTML?
a: escape
```

## example
A table of books, a FastAPI app that counts them by author, and curl asking it:

```file shelf.sql
CREATE TABLE books (title text NOT NULL, author text NOT NULL);
INSERT INTO books VALUES ('Kokoro', 'Natsume Soseki'), ('Botchan', 'Natsume Soseki'), ('Musashi', 'Eiji Yoshikawa');
```
```file app.py
from html import escape

import psycopg
from fastapi import FastAPI
from fastapi.responses import HTMLResponse

app = FastAPI()


@app.get("/authors", response_class=HTMLResponse)
def authors():
    items = []
    with psycopg.connect() as conn:
        for name, count in conn.execute("SELECT author, count(*) FROM books GROUP BY author ORDER BY author"):
            items.append(f"<li>{escape(name)}: {count}</li>")
    return "\n".join(items)
```
```bash
psql -q -f shelf.sql
uvicorn app:app --log-level warning &
sleep 2
curl -s -w '\n' localhost:8000/authors
kill %1
```
```output
<li>Eiji Yoshikawa: 1</li>
<li>Natsume Soseki: 2</li>
```

## idea
Today there is nothing new. Your shelf page from last week gets a live part: its authors, counted by the database each time the page opens.

Build it in four pieces and look after each one.

1. The question: in SQL, each author with the number of their books and the pages of all of them, the most pages first.
2. The answer: a second function in app.py, authors(), at /authors. It returns one list item for each author.
3. The order: the new route goes above the app.mount line.
4. The page: shelf.html loads htmx, and gets an empty list that asks /authors as the page loads.

The page stays plain HTML. The server sends the list items, and htmx puts them in place.

## exercise
Warm-up: Predict first. Your app ends with app.mount("/", ...), and you add @app.get("/authors") under it. What does /authors answer? You see it in piece 3.

Real: Press [[Super+Return]]: a terminal opens. Type dojo db and press [[Enter]], then cd ~/dojo/sql and [[Enter]]. Type nvim app.py and press [[Enter]].

Piece 1: Under query, write a second string, by_author. Select a.name, count(*) and sum(b.pages) from shelf.authors a, joined to shelf.books b on b.author_id = a.id. Group by a.name, and order by sum(b.pages), the most pages first.

Piece 2 and 3: Above the app.mount line, write authors() under @app.get("/authors", response_class=HTMLResponse). Loop over the rows. Make an li like `<li>Natsume Soseki: 1 book, 248 pages</li>`, and write books for more than one. Escape the name. Save with :wq.

Piece 4: Type nvim ../site/shelf.html. In head, copy the htmx script line from index.html. In main, before the first article, add `<ul id="authors" hx-get="/authors" hx-trigger="load"></ul>`. Save with :wq. Type dojo run -t 0 uvicorn app:app --host 0.0.0.0 --port 8000. In a second terminal, type dojo open, then go to shelf.html.

Stretch: The list sits inside the grid, as one more card. Is that a good place for it? Choose: inside main's grid, or in its own section above it, and say why.

```hint
Routes are tried in the order they were made. The mount at / takes every path that reaches it first.
```
```hint
With the route under the mount, /authors answers 404: StaticFiles finds no such file. In the stretch, the authors are not a book, so a section of their own reads better.
```

## check
```check
run: dojo db >/dev/null && grep -c 'hx-get="/authors" hx-trigger="load"' ../site/shelf.html; grep -c 'src="htmx.min.js"' ../site/shelf.html; dojo run bash -c 'psql -X -q -c "TABLE shelf.books" >/dev/null 2>&1 || psql -X -q -f bookshelf.sql 2>/dev/null; python3 -B -c "import app; print(app.authors())"' | grep -E '^<li>(Eiji Yoshikawa|Natsume Soseki|Yasunari Kawabata):'
in: sql
expect: 1
expect: 1
expect: <li>Eiji Yoshikawa: 1 book, 970 pages</li>
expect: <li>Natsume Soseki: 1 book, 248 pages</li>
expect: <li>Yasunari Kawabata: 1 book, 175 pages</li>
```

## answer
authors() sits above the mount, so the router reaches it; the page asks for it as it loads.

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

by_author = """
SELECT a.name, count(*), sum(b.pages)
FROM shelf.authors a
JOIN shelf.books b ON b.author_id = a.id
GROUP BY a.name
ORDER BY sum(b.pages) DESC
"""


@app.get("/books", response_class=HTMLResponse)
def books():
    items = []
    with psycopg.connect() as conn:
        for book_id, title, author, percent in conn.execute(query):
            done = "not started" if percent is None else f"{percent} %"
            items.append(f"<li>{escape(title)}, {escape(author)}: {done}</li>")
    return "\n".join(items)


@app.get("/authors", response_class=HTMLResponse)
def authors():
    items = []
    with psycopg.connect() as conn:
        for name, count, pages in conn.execute(by_author):
            word = "book" if count == 1 else "books"
            items.append(f"<li>{escape(name)}: {count} {word}, {pages} pages</li>")
    return "\n".join(items)


app.mount("/", StaticFiles(directory="../site", html=True))
```
```do
cd ../site
sed -i 's|  <link rel="stylesheet" href="shelf.css">|&\n  <script src="htmx.min.js" integrity="sha384-2OatzQy1H+Zd/IIrjr1TcuDGqLXeHhbooAyJY1KdQMKnr4LZ22k31GBLdYKHmVjg"></script>|' shelf.html
sed -i 's|  <main class="shelf">|&\n    <ul id="authors" hx-get="/authors" hx-trigger="load"></ul>|' shelf.html
```

## behind
Starlette, the router under FastAPI, tries the routes in the order they were made. The mount at / matches every path. So a route made after it is never reached.

The database does the counting. Python only turns each row into one line of HTML, with the name escaped.

```picture
<svg viewBox="0 0 456 96" role="img" aria-label="the page loads, htmx asks /authors, the route asks the database, the list comes back">
<g data-step="1"><rect class="line" x="8" y="14" width="96" height="30" rx="2"/><text class="ink" x="56" y="34" text-anchor="middle">page</text><text class="soft" x="8" y="66">load</text></g>
<g data-step="2"><path class="line" d="M104 29 H136"/><rect class="line" x="136" y="14" width="96" height="30" rx="2"/><text class="ink" x="184" y="34" text-anchor="middle">/authors</text><text class="soft" x="136" y="66">htmx asks</text></g>
<g data-step="3"><path class="line" d="M232 29 H264"/><rect class="line" x="264" y="14" width="96" height="30" rx="2"/><text class="ink" x="312" y="34" text-anchor="middle">GROUP BY</text><text class="soft" x="264" y="66">counts</text></g>
<g data-step="4"><path class="line" d="M360 29 H384"/><rect class="mark" x="384" y="14" width="64" height="30" rx="2"/><text class="mark" x="416" y="34" text-anchor="middle">li</text></g>
</svg>
```

Peek: the routes in the order the router tries them.

```peek
grep -n -e '@app' -e 'app.mount' app.py
```

## mistakes
- The new route under app.mount: /authors answers 404, and the list stays empty.
- An f-string with the name not escaped: an author named with a < breaks the page.
- Selecting b.title as well: PostgreSQL refuses a column that is neither grouped nor counted.

## quiz
```quiz
q: In which order does the router try the routes?
a: the order they were made
q: Which attribute makes the list ask as the page opens?
a: hx-trigger
q: Which clause makes one row for each author?
a: GROUP BY
```

## next
Next: speed and access, measured: bytes, requests, contrast and keys.

## checked
- FastAPI, First Steps, 2026-11: https://fastapi.tiangolo.com/tutorial/first-steps/
- FastAPI, Custom Response, HTMLResponse, 2026-11: https://fastapi.tiangolo.com/advanced/custom-response/
- Starlette, Routing (route priority: matched in order; 1.8.0 in the dojo), 2026-12: https://starlette.dev/routing/
- htmx, hx-trigger (load), 2026-11: https://htmx.org/attributes/hx-trigger/
- Python, html.escape, 3.15: https://docs.python.org/3.15/library/html.html
- PostgreSQL documentation, GROUP BY and HAVING, 18: https://www.postgresql.org/docs/18/queries-table-expressions.html

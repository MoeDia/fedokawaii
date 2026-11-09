# bookshelf

A reading log in the browser: your books and authors in PostgreSQL, search as you type, and the page you
reached today. FastAPI answers, htmx swaps the answers in; there is no JavaScript framework and no build step.

![the bookshelf page: three books with progress bars, the search box and the add form](docs/screenshot.png)

## Run

```sh
dnf install postgresql-server python3-psycopg3 python3-fastapi python3-uvicorn   # or: pip install .
createdb bookshelf && export DATABASE_URL="dbname=bookshelf"
psql -d bookshelf -f schema.sql -f seed.sql
curl -Lo bookshelf/static/htmx.min.js https://unpkg.com/htmx.org@2/dist/htmx.min.js   # served from here, no CDN at run time
python3 -m bookshelf          # http://127.0.0.1:8000
```

`DATABASE_URL` is a libpq connection string; empty, the usual `PG*` variables and the local socket apply.
The server listens on 127.0.0.1 only.

## How it is built

- `schema.sql`: schema `shelf` with `authors`, `books`, `reads`. Checks and keys keep bad rows out
  (no page past the end of a book, one row per book per day).
- `bookshelf/db.py`: every statement, values always as parameters. Search is `ILIKE` on title and author with
  `%` and `_` taken literally.
- `bookshelf/views.py`: the HTML; everything from the database passes through `html.escape`.
- `bookshelf/app.py`: `GET /`, `GET /books?q=`, `POST /books`, `POST /books/{id}/read`. Mistakes come back as
  a 4xx with a short message, which `static/app.js` shows above the list.

## Tests

They need a PostgreSQL you can create databases in (in the dojo: `dojo db`, then `dojo run`):

```sh
python3 -m unittest discover -s tests -t .
```

Each run makes its own database, starts the real server on a free port, talks to it over HTTP, and drops
the database after.

## Licence

MIT, see `LICENSE`. htmx is 0BSD, downloaded by you.

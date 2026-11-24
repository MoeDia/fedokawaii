---
id: sql-bookshelf
title: The bookshelf: your books, your schema
part: 2
minutes: 25
needs: [sql-psycopg]
standard: 2
software: postgresql 18
---
## remember
```quiz
q: What stands for a value in psycopg's SQL?
a: %s
```

## example
A shelf of books and the pages read each day; the query says how far each book is:

```sql
CREATE SCHEMA shelf;
CREATE TABLE shelf.books (
  id int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  title text NOT NULL,
  pages int NOT NULL CHECK (pages > 0)
);
CREATE TABLE shelf.reads (
  book_id int NOT NULL REFERENCES shelf.books (id),
  day date NOT NULL DEFAULT current_date,
  page int NOT NULL CHECK (page > 0),
  PRIMARY KEY (book_id, day)
);
INSERT INTO shelf.books (title, pages) VALUES ('Kokoro', 248), ('Musashi', 970) RETURNING id, title;
INSERT INTO shelf.reads VALUES (1, '2026-11-01', 40), (1, '2026-11-02', 124), (2, '2026-11-02', 97);
SELECT b.title, max(r.page) * 100 / b.pages AS percent
FROM shelf.books b JOIN shelf.reads r ON r.book_id = b.id
GROUP BY b.title, b.pages ORDER BY b.title;
```
```output
 id |  title
----+---------
  1 | Kokoro
  2 | Musashi
(2 rows)

  title  | percent
---------+---------
 Kokoro  |      50
 Musashi |      10
(2 rows)
```

## idea
A schema is a named folder of tables inside one database. shelf.books is the table books in the schema shelf, so it never meets the books of the earlier lessons. The bookshelf is yours from today: the web app of the coming lessons reads its three tables: authors, books and reads.

```term CREATE SCHEMA
CREATE SCHEMA shelf: a folder of tables; its tables are shelf.NAME
```
```term GENERATED ALWAYS AS IDENTITY
GENERATED ALWAYS AS IDENTITY: PostgreSQL numbers the rows 1, 2, 3 by itself
```

An identity column gives each new row the next number, so an INSERT leaves the id out. RETURNING id shows the numbers it gave. A row of reads is one book on one day: the page you reached. The key is the two columns together, so one book has one row a day. The book's progress is the highest page reached, as a share of its pages.

## exercise
Warm-up: Press [[Super+Return]]. Type dojo db, dojo and psql, each with [[Enter]]. Type CREATE SCHEMA trial; and CREATE TABLE trial.t (id int GENERATED ALWAYS AS IDENTITY, n int); and [[Enter]]. Type INSERT INTO trial.t (n) VALUES (7), (8) RETURNING id; and [[Enter]]. Predict first: which ids come back? Then INSERT INTO trial.t VALUES (5, 9); and read the ERROR. Leave with DROP SCHEMA trial CASCADE; then \q and exit.

Real: Type cd ~/dojo/sql, then nvim bookshelf.sql. Start with DROP SCHEMA IF EXISTS shelf CASCADE; and CREATE SCHEMA shelf; below it. Make shelf.authors: an identity id, a name NOT NULL and UNIQUE. Make shelf.books: an identity id, a title, an author_id that REFERENCES shelf.authors, pages over 0. Add the example's shelf.reads. Authors, in order: Natsume Soseki, Eiji Yoshikawa, Yasunari Kawabata. Their books: Kokoro, 248 pages; Musashi, 970; Snow Country, 175. Reads: Kokoro page 40 on 2026-11-01, 124 on 2026-11-02; Musashi 97 on 2026-11-02. Save, then run dojo run psql -f bookshelf.sql.

Then open nvim progress.py. A string in three quotes, """ to """, may span lines: put the query in one. Ask for each book's title, author and percent, by title, with a LEFT JOIN to shelf.reads so Snow Country stays. Print lines like Kokoro, Natsume Soseki: 50 %, or not started when the percent is None. Save, then run dojo run python3 progress.py.

Stretch: Predict first. Add your own book, its author and a read: each new id is 4. Run both files again. Where is your book? Keep it.

```hint
CREATE TABLE shelf.authors (id int GENERATED ALWAYS AS IDENTITY PRIMARY KEY, name text NOT NULL UNIQUE); and in shelf.books: author_id int NOT NULL REFERENCES shelf.authors (id). The authors get the ids 1, 2 and 3 in the order they go in.
```
```hint
FROM shelf.books b JOIN shelf.authors a ON a.id = b.author_id LEFT JOIN shelf.reads r ON r.book_id = b.id, then GROUP BY b.title, a.name, b.pages. A book with no reads has max(r.page) NULL, and psycopg gives NULL to Python as None.
```

## check
```check
run: dojo db >/dev/null && dojo run bash -c "psql -X -q -c 'TABLE shelf.books' >/dev/null 2>&1 || psql -X -q -v ON_ERROR_STOP=1 -f bookshelf.sql >/dev/null 2>&1; python3 progress.py 2>&1 | grep -iE '^(Kokoro|Musashi|Snow Country),|error'"
in: sql
expect: Kokoro, Natsume Soseki: 50 %
expect: Musashi, Eiji Yoshikawa: 10 %
expect: Snow Country, Yasunari Kawabata: not started
```

## answer
bookshelf.sql makes the shelf from nothing each time it runs; progress.py reads it.

```file bookshelf.sql
DROP SCHEMA IF EXISTS shelf CASCADE;
CREATE SCHEMA shelf;
CREATE TABLE shelf.authors (
  id int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name text NOT NULL UNIQUE
);
CREATE TABLE shelf.books (
  id int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  title text NOT NULL,
  author_id int NOT NULL REFERENCES shelf.authors (id),
  pages int NOT NULL CHECK (pages > 0)
);
CREATE TABLE shelf.reads (
  book_id int NOT NULL REFERENCES shelf.books (id),
  day date NOT NULL DEFAULT current_date,
  page int NOT NULL CHECK (page > 0),
  PRIMARY KEY (book_id, day)
);
INSERT INTO shelf.authors (name) VALUES ('Natsume Soseki'), ('Eiji Yoshikawa'), ('Yasunari Kawabata');
INSERT INTO shelf.books (title, author_id, pages) VALUES ('Kokoro', 1, 248), ('Musashi', 2, 970), ('Snow Country', 3, 175);
INSERT INTO shelf.reads VALUES (1, '2026-11-01', 40), (1, '2026-11-02', 124), (2, '2026-11-02', 97);
```
```file progress.py
import psycopg

query = """
SELECT b.title, a.name, max(r.page) * 100 / b.pages
FROM shelf.books b
JOIN shelf.authors a ON a.id = b.author_id
LEFT JOIN shelf.reads r ON r.book_id = b.id
GROUP BY b.title, a.name, b.pages
ORDER BY b.title
"""

with psycopg.connect() as conn:
    for title, author, percent in conn.execute(query):
        if percent is None:
            print(f"{title}, {author}: not started")
        else:
            print(f"{title}, {author}: {percent} %")
```
```do
dojo run psql -X -q -f bookshelf.sql
```

## behind
DROP SCHEMA shelf CASCADE drops the schema and every table in it. So bookshelf.sql is the file to start again from, not one to run each day. A day's reading goes in with one INSERT, and pg_dump -n shelf keeps a copy of the whole shelf. GENERATED ALWAYS refuses an id you choose yourself; the numbers only go up, and one taken by a failed INSERT is not used again. max(r.page) * 100 / b.pages divides whole numbers, so the answer is one too: 7 * 100 / 9 is 77, not 77.8. PostgreSQL drops what is after the point.

```picture
<svg viewBox="0 0 440 80" role="img" aria-label="authors, books and reads: each book points at its author, each read at its book">
<g data-step="1"><rect class="line" x="8" y="24" width="112" height="32" rx="2"/><text class="ink" x="64" y="45" text-anchor="middle">shelf.authors</text></g>
<g data-step="2"><rect class="mark" x="164" y="24" width="112" height="32" rx="2"/><text class="mark" x="220" y="45" text-anchor="middle">shelf.books</text><line class="line" x1="164" y1="40" x2="120" y2="40"/></g>
<g data-step="3"><rect class="line" x="320" y="24" width="112" height="32" rx="2"/><text class="ink" x="376" y="45" text-anchor="middle">shelf.reads</text><line class="line" x1="320" y1="40" x2="276" y2="40"/></g>
</svg>
```

Peek at the schemas of the database: psql's \dn lists them.

```peek
dojo run psql -c "\dn"
```

## mistakes
- cannot insert a non-DEFAULT value into column "id": an identity column numbers itself. Leave id out of the INSERT's columns.
- The earlier lessons' books instead of yours: books without shelf. is the table of the schema public. Write shelf.books.
- A book missing from the progress list: a plain JOIN to shelf.reads drops a book with no reads. LEFT JOIN keeps it.
- duplicate key value violates unique constraint "reads_pkey": that book has a row for that day already. Change it with UPDATE.

## quiz
```quiz
q: Which statement makes a folder of tables?
a: CREATE SCHEMA
q: Which word makes an INSERT give back the ids it made?
a: RETURNING
q: What does psycopg give Python for a NULL?
a: None
```

## next
Next: the web, starting with a page of plain HTML. Later lessons show this shelf on it.

## checked
- PostgreSQL documentation, schemas, 18: https://www.postgresql.org/docs/18/ddl-schemas.html
- PostgreSQL documentation, identity columns, 18: https://www.postgresql.org/docs/18/ddl-identity-columns.html
- PostgreSQL documentation, INSERT (RETURNING, OVERRIDING), 18: https://www.postgresql.org/docs/18/sql-insert.html
- PostgreSQL documentation, DROP SCHEMA, 18: https://www.postgresql.org/docs/18/sql-dropschema.html
- PostgreSQL documentation, mathematical operators (integer division), 18: https://www.postgresql.org/docs/18/functions-math.html
- PostgreSQL documentation, pg_dump -n, 18: https://www.postgresql.org/docs/18/app-pgdump.html
- psycopg 3 documentation, adapting basic Python types (NULL is None), 3.3: https://www.psycopg.org/psycopg3/docs/basic/adapt.html
- Python tutorial, strings (triple quotes), 3.15: https://docs.python.org/3.15/tutorial/introduction.html#text

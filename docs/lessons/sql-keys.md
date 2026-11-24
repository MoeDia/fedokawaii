---
id: sql-keys
title: Keys and the rules a table keeps
part: 2
minutes: 25
needs: [sql-tables-types]
standard: 2
software: postgresql 18
---
## remember
```quiz
q: Which statement changes values in rows that are already there?
a: UPDATE
```

## example
Two tables: authors, and books that point at their author by number.

```sql
CREATE TABLE authors (
  id   int PRIMARY KEY,
  name text NOT NULL UNIQUE
);
CREATE TABLE books (
  id        int PRIMARY KEY,
  title     text NOT NULL,
  year      int CHECK (year > 0),
  author_id int REFERENCES authors (id)
);
INSERT INTO authors VALUES (1, 'Natsume Soseki'), (2, 'Eiji Yoshikawa');
INSERT INTO books VALUES
  (1, 'Kokoro', 1914, 1),
  (2, 'Botchan', 1906, 1),
  (3, 'Musashi', 1935, 2);
SELECT * FROM books;
```
```output
 id |  title  | year | author_id
----+---------+------+-----------
  1 | Kokoro  | 1914 |         1
  2 | Botchan | 1906 |         1
  3 | Musashi | 1935 |         2
(3 rows)
```

## idea
A rule on a column is a constraint. The table checks it on every change and refuses the change that breaks it, with an ERROR that names the rule.

```term PRIMARY KEY
the column that names each row: never NULL, never twice
```
```term REFERENCES
a foreign key: the value must be a key in the other table
```

NOT NULL refuses a missing value, NULL. UNIQUE refuses a value the column already has. CHECK (year > 0) refuses a row where the test is false. A NULL year is unknown, not false, so it passes.

Why two tables? With his name in every book's row, one fact is kept many times. Misspell it once, and there are two Sosekis. Here his name is written once, in authors; each book carries only his number, 1. One UPDATE corrects it for every book. That is normalisation.

```term normalisation
designing tables so each fact is written once; other tables point to it by its key
```

Two questions find the repeats. Does a cell hold two values? Give each its own row. Does a column tell about something other than its row's key? A publisher's city is about the publisher, not the book: it goes in a table of publishers.

## exercise
Warm-up: Press [[Super+Return]]. Type dojo db and press [[Enter]], then dojo and [[Enter]], then psql and [[Enter]]. Type CREATE TABLE t (id int PRIMARY KEY); and press [[Enter]]. Then INSERT INTO t VALUES (1); and [[Enter]], twice. Predict first: what does the second one say? Type DROP TABLE t; and [[Enter]], \q and [[Enter]], then exit and [[Enter]].

Real: Type cd ~/dojo/sql and press [[Enter]]. Type nvim keys.sql and press [[Enter]], then i. Start with DROP TABLE IF EXISTS books, authors; and copy the example's two CREATE TABLEs and both INSERTs. Then insert a fourth book whose author does not exist: (4, 'Ghost', 1950, 9). Last, SELECT count(*) FROM books; count(*) counts the rows. Press [[Esc]], type :wq and press [[Enter]]. Type dojo run psql -f keys.sql and press [[Enter]]. Read the ERROR: which rule refused Ghost?

Stretch: Predict, then try. Add DELETE FROM authors WHERE id = 1; before the count. Is Soseki gone? Then explain it back: type nvim ~/notes/explain-sql-keys.md and press [[Enter]], then i. A friend keeps one table: title, author, the author's birth year. In your own words, a few sentences: what can go wrong, and which two tables would you make? Save with [[Esc]] and :wq, then read the second hint.

```hint
The warm-up's second INSERT breaks the primary key: one value, twice.
```
```hint
DROP books first: it points at authors, so authors cannot go while books is still there. The count is 3 when the foreign key refused Ghost. Soseki stays: two books point at him.

Your words, the checklist: (1) an author's birth year is repeated in every one of his books; (2) change one row and forget another, and there are two truths; (3) delete his last book and his birth year is gone too; (4) authors (id, name, born) and books (id, title, author_id), with author_id REFERENCES authors (id); (5) the name for it: normalisation.
```

## check
```check
run: dojo db >/dev/null && dojo run psql -X -q -At -f keys.sql 2>/dev/null
in: sql
expect: 3
```

## answer
The file makes both tables with their rules, fills them, and tries a book with no author. The foreign key refuses it, so three books remain.

```file keys.sql
DROP TABLE IF EXISTS books, authors;
CREATE TABLE authors (
  id   int PRIMARY KEY,
  name text NOT NULL UNIQUE
);
CREATE TABLE books (
  id        int PRIMARY KEY,
  title     text NOT NULL,
  year      int CHECK (year > 0),
  author_id int REFERENCES authors (id)
);
INSERT INTO authors VALUES (1, 'Natsume Soseki'), (2, 'Eiji Yoshikawa');
INSERT INTO books VALUES
  (1, 'Kokoro', 1914, 1),
  (2, 'Botchan', 1906, 1),
  (3, 'Musashi', 1935, 2);
INSERT INTO books VALUES (4, 'Ghost', 1950, 9);
SELECT count(*) FROM books;
```
```do
dojo run psql -X -q -f keys.sql
```

## behind
A foreign key works both ways. A book cannot point at an author who is not there. An author cannot be deleted while a book still points at them. Both are refused. psql runs the rest of a file after an ERROR. The refused statement simply did nothing, so read every ERROR line.

```picture
<svg viewBox="0 0 440 80" role="img" aria-label="a new book's author number is looked up in authors; a number that is not there is refused">
<g data-step="1"><rect class="line" x="8" y="24" width="96" height="32" rx="2"/><text class="ink" x="56" y="45" text-anchor="middle">author 9</text></g>
<g data-step="2"><rect class="mark" x="140" y="24" width="140" height="32" rx="2"/><text class="mark" x="210" y="45" text-anchor="middle">in authors?</text></g>
<g data-step="3"><rect class="line" x="316" y="24" width="116" height="32" rx="2"/><text class="ink" x="374" y="45" text-anchor="middle">refused</text></g>
<g data-step="4"><text class="ink" x="210" y="74" text-anchor="middle">the key is looked up before the row goes in</text></g>
</svg>
```

Peek at a CHECK refusing a row: the ERROR names the rule, and DETAIL shows the row.

```peek
dojo run psql -c "CREATE TABLE t (n int CHECK (n > 0)); INSERT INTO t VALUES (-5)"
```

## mistakes
- DROP TABLE authors while books points at it: refused. Drop books first, or both in one DROP.
- A foreign key to a column that is not a key: REFERENCES needs a PRIMARY KEY or UNIQUE column.
- No NOT NULL on the foreign key: a book with no author is allowed, because NULL points nowhere and breaks no rule.
- Two authors in one cell, 'Soseki, Yoshikawa': = finds neither. One value a cell.

## quiz
```quiz
q: Which constraint names each row, never empty and never twice?
a: PRIMARY KEY
q: Which word makes a column point at a key in another table?
a: REFERENCES
q: Which constraint refuses NULL in a column?
a: NOT NULL
```

## next
Next: JOIN puts a book and its author side by side again.

## checked
- PostgreSQL documentation, constraints, 18: https://www.postgresql.org/docs/18/ddl-constraints.html
- PostgreSQL documentation, CREATE TABLE, 18: https://www.postgresql.org/docs/18/sql-createtable.html
- Database normalization description (Microsoft Learn; not top tier: an archived support page, though its three rules are the standard ones; PostgreSQL's manual has no page on it), 2025-05: https://learn.microsoft.com/en-us/previous-versions/troubleshoot/microsoft-365/microsoft-365-apps/access/database-normalization-description
- PostgreSQL documentation, psql exit status and ON_ERROR_STOP, 18: https://www.postgresql.org/docs/18/app-psql.html

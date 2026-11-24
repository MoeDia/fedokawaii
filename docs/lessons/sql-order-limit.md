---
id: sql-order-limit
title: ORDER BY sorts, LIMIT keeps the first few
part: 2
minutes: 25
needs: [sql-where]
standard: 2
software: postgresql 18
---
## remember
```quiz
q: Which words find the rows with no value?
a: IS NULL
```

## example
The same five books, newest first, and only the top three:

```sql
CREATE TABLE books (title text, author text, year int);
INSERT INTO books VALUES
  ('Musashi', 'Eiji Yoshikawa', 1935),
  ('The Book of Five Rings', 'Miyamoto Musashi', 1645),
  ('Kokoro', 'Natsume Soseki', 1914),
  ('Botchan', 'Natsume Soseki', 1906),
  ('Rashomon', 'Ryunosuke Akutagawa', 1915);
SELECT title, year FROM books ORDER BY year DESC LIMIT 3;
```
```output
  title   | year
----------+------
 Musashi  | 1935
 Rashomon | 1915
 Kokoro   | 1914
(3 rows)
```

## idea
A table has no order of its own. Without ORDER BY the database hands rows back in whatever order is quickest, and that order can change. ORDER BY says which column decides. ASC, the default, is smallest first; DESC is largest first. Text sorts letter by letter, and here every capital comes before every small letter: 'Zebra' sorts before 'apple'.

```term ORDER BY
ORDER BY column [ASC | DESC]: sort the answer by that column
```
```term LIMIT
LIMIT n: keep only the first n rows of the answer
```

The parts always come in this order: SELECT, FROM, WHERE, ORDER BY, LIMIT. ORDER BY author, year sorts by author, and by year among books by the same author. OFFSET 3 skips the first three rows: LIMIT 3 OFFSET 3 is the second page of three.

## exercise
Warm-up: Press [[Super+Return]]. Type dojo db and press [[Enter]], then dojo and [[Enter]], then psql and [[Enter]]. Type SELECT 'Botchan' < 'Kokoro'; and press [[Enter]]. Predict first: does Botchan sort before Kokoro? Type \q and [[Enter]], then exit and [[Enter]].

Real: Type cd ~/dojo/sql and press [[Enter]]. Type nvim oldest.sql and press [[Enter]], then i. Start with DROP TABLE IF EXISTS books; and copy the example's CREATE TABLE and INSERT lines. Last, write a SELECT for the titles of the two oldest books, the oldest first. Press [[Esc]], type :wq and press [[Enter]]. Type dojo run psql -f oldest.sql and press [[Enter]].

Stretch: Predict, then try. Take LIMIT 2 out, and sort by author, then by year. Where do Soseki's two books land, and which of them comes first? Then put the last line back as it was.

```hint
Oldest first is the smallest year first: ASC, which ORDER BY does when you say nothing.
```
```hint
SELECT title FROM books ORDER BY year LIMIT 2; ORDER BY before LIMIT.

ORDER BY author, year gives Musashi, The Book of Five Rings, Botchan, Kokoro, Rashomon: Natsume comes third by letter, and 1906 is before 1914.
```

## check
```check
run: dojo db >/dev/null && dojo run psql -X -q -At -f oldest.sql
in: sql
expect: The Book of Five Rings
expect: Botchan
```

## answer
The file sorts by year, smallest first, and keeps two rows.

```file oldest.sql
DROP TABLE IF EXISTS books;
CREATE TABLE books (title text, author text, year int);
INSERT INTO books VALUES
  ('Musashi', 'Eiji Yoshikawa', 1935),
  ('The Book of Five Rings', 'Miyamoto Musashi', 1645),
  ('Kokoro', 'Natsume Soseki', 1914),
  ('Botchan', 'Natsume Soseki', 1906),
  ('Rashomon', 'Ryunosuke Akutagawa', 1915);
SELECT title FROM books ORDER BY year LIMIT 2;
```
```do
dojo run psql -X -q -f oldest.sql
```

## behind
The database does not run the parts in the order you write them. It runs FROM, then WHERE, then SELECT, then ORDER BY, and LIMIT last. So LIMIT always cuts the sorted answer, never the table. NULL counts as larger than any value: last with ASC, first with DESC. NULLS FIRST or NULLS LAST says otherwise.

```picture
<svg viewBox="0 0 440 80" role="img" aria-label="rows are filtered, sorted, then cut to the first few">
<g data-step="1"><rect class="line" x="8" y="24" width="96" height="32" rx="2"/><text class="ink" x="56" y="45" text-anchor="middle">WHERE</text></g>
<g data-step="2"><rect class="line" x="140" y="24" width="140" height="32" rx="2"/><text class="ink" x="210" y="45" text-anchor="middle">ORDER BY</text></g>
<g data-step="3"><rect class="mark" x="316" y="24" width="116" height="32" rx="2"/><text class="mark" x="374" y="45" text-anchor="middle">LIMIT</text></g>
<g data-step="4"><text class="ink" x="210" y="74" text-anchor="middle">LIMIT cuts the sorted answer</text></g>
</svg>
```

Peek at a sort with NULL in it: the row with no number lands last.

```peek
dojo run psql -c 'SELECT * FROM (VALUES (2), (NULL), (1)) AS t(n) ORDER BY n'
```

## mistakes
- LIMIT with no ORDER BY: some rows come back, but which ones is up to the database.
- LIMIT before ORDER BY: psql answers with a syntax error. ORDER BY comes first.
- DESC on the wrong column: ORDER BY author, year DESC sorts only the year from largest.

## quiz
```quiz
q: Which word sorts from largest to smallest?
a: DESC
q: Which word keeps only the first few rows?
a: LIMIT
q: Which word skips rows before LIMIT counts?
a: OFFSET
```

## next
Next: making tables with types of your own, and changing rows with INSERT, UPDATE and DELETE.

## checked
- PostgreSQL documentation, sorting rows, 18: https://www.postgresql.org/docs/18/queries-order.html
- PostgreSQL documentation, LIMIT and OFFSET, 18: https://www.postgresql.org/docs/18/queries-limit.html
- PostgreSQL documentation, SELECT, 18: https://www.postgresql.org/docs/18/sql-select.html

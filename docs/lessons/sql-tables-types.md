---
id: sql-tables-types
title: Tables with types; rows that change
part: 2
minutes: 25
needs: [sql-order-limit]
standard: 2
software: postgresql 18
---
## remember
```quiz
q: Which word keeps only the first few rows?
a: LIMIT
```

## example
A reading list: a table with four types, two rows, one finished, one given up.

```sql
CREATE TABLE reading (
  title    text,
  pages    int,
  started  date,
  finished boolean DEFAULT false
);
INSERT INTO reading (title, pages, started) VALUES
  ('Kokoro', 248, '2026-11-01'),
  ('Botchan', 176, '2026-11-05');
UPDATE reading SET finished = true WHERE title = 'Kokoro';
DELETE FROM reading WHERE title = 'Botchan';
SELECT * FROM reading;
```
```output
 title  | pages |  started   | finished
--------+-------+------------+----------
 Kokoro |   248 | 2026-11-01 | t
(1 row)
```

## idea
CREATE TABLE gives every column a name and a type. The type decides what the column accepts and how it sorts. DEFAULT is the value a column takes when an INSERT leaves it out.

```term column type
text words, int whole numbers, numeric exact decimals, boolean true or false, date one day
```
```term UPDATE / DELETE
UPDATE table SET column = value WHERE condition · DELETE FROM table WHERE condition
```

INSERT can name its columns. The values fill those columns in that order; the rest take their DEFAULT, or NULL when there is none. UPDATE and DELETE take a WHERE, the same one SELECT uses. Write the WHERE as a SELECT first and look at the rows it finds. Then use that same WHERE in your UPDATE or DELETE. '2026-11-01'::date turns the text into a date: :: names the type you want.

## exercise
Warm-up: Press [[Super+Return]]. Type dojo db and press [[Enter]], then dojo and [[Enter]], then psql and [[Enter]]. Type SELECT '2026-11-01'::date + 30; and press [[Enter]]. Predict first: which day comes back? Then try SELECT 'yes'::boolean; and [[Enter]]. Type \q and [[Enter]], then exit and [[Enter]].

Real: Type cd ~/dojo/sql and press [[Enter]]. Type nvim reading.sql and press [[Enter]], then i. Start with DROP TABLE IF EXISTS reading; and copy the example's CREATE TABLE. Insert three books: Kokoro, 248 pages, started 2026-11-01; Botchan, 176 pages, started 2026-11-05; Rashomon, 32 pages, started 2026-11-07. Mark Rashomon finished with an UPDATE. Last, SELECT title, finished FROM reading ORDER BY title; Press [[Esc]], type :wq and press [[Enter]]. Type dojo run psql -f reading.sql and press [[Enter]].

Stretch: Predict, then try. Add UPDATE reading SET pages = pages + 10; with no WHERE at all, and a SELECT after it. How many rows change? Then take both lines out again.

```hint
'2026-11-01'::date turns the text into a date; adding a whole number adds days.
```
```hint
INSERT INTO reading (title, pages, started) VALUES ('Kokoro', 248, '2026-11-01'), and the other two rows, each in brackets, a comma between them and a semicolon after the last.

With no WHERE, psql answers UPDATE 3: every row changes.
```

## check
```check
run: dojo db >/dev/null && dojo run psql -X -q -At -f reading.sql
in: sql
expect: Botchan|f
expect: Kokoro|f
expect: Rashomon|t
```

## answer
The file makes the table, fills it, changes one row, and reads two columns in order.

```file reading.sql
DROP TABLE IF EXISTS reading;
CREATE TABLE reading (
  title    text,
  pages    int,
  started  date,
  finished boolean DEFAULT false
);
INSERT INTO reading (title, pages, started) VALUES
  ('Kokoro', 248, '2026-11-01'),
  ('Botchan', 176, '2026-11-05'),
  ('Rashomon', 32, '2026-11-07');
UPDATE reading SET finished = true WHERE title = 'Rashomon';
SELECT title, finished FROM reading ORDER BY title;
```
```do
dojo run psql -X -q -f reading.sql
```

## behind
A type is a promise the database keeps for you. It checks every value on its way in. 'soon' is not a date, so it is refused. 2.5 pages is quietly rounded to 3: int holds only whole numbers. A value of the wrong kind never gets in, so a SELECT never has to guess. Money and other sums that must be exact take numeric: real and double precision are approximate.

```picture
<svg viewBox="0 0 440 80" role="img" aria-label="a value is checked against the column's type before it is stored">
<g data-step="1"><rect class="line" x="8" y="24" width="96" height="32" rx="2"/><text class="ink" x="56" y="45" text-anchor="middle">'soon'</text></g>
<g data-step="2"><rect class="mark" x="140" y="24" width="140" height="32" rx="2"/><text class="mark" x="210" y="45" text-anchor="middle">date?</text></g>
<g data-step="3"><rect class="line" x="316" y="24" width="116" height="32" rx="2"/><text class="ink" x="374" y="45" text-anchor="middle">refused</text></g>
<g data-step="4"><text class="ink" x="210" y="74" text-anchor="middle">the type is checked on the way in</text></g>
</svg>
```

Peek at a value that does not fit: the database says which type refused it.

```peek
dojo run psql -c "SELECT 'soon'::date"
```

## mistakes
- UPDATE or DELETE with no WHERE: every row changes, or every row is gone. psql does not ask first.
- Values in the wrong order: INSERT fills the columns in the order you name them, or the table's own order when you name none.
- A date as 01/11/2026: PostgreSQL here reads it as 11 January. Write '2026-11-01', year first.

## quiz
```quiz
q: Which statement changes values in rows that are already there?
a: UPDATE
q: Which word gives a column its value when an INSERT leaves it out?
a: DEFAULT
q: Which type holds true or false?
a: boolean
```

## next
Next: keys, and the rules a table enforces: NOT NULL, UNIQUE and CHECK.

## checked
- PostgreSQL documentation, creating a table, 18: https://www.postgresql.org/docs/18/ddl-basics.html
- PostgreSQL documentation, data types, 18: https://www.postgresql.org/docs/18/datatype.html
- PostgreSQL documentation, numeric types (real is inexact), 18: https://www.postgresql.org/docs/18/datatype-numeric.html
- PostgreSQL documentation, modifying data, 18: https://www.postgresql.org/docs/18/dml.html
- PostgreSQL documentation, date and time input, 18: https://www.postgresql.org/docs/18/datatype-datetime.html

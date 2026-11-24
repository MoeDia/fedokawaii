---
id: sql-where
title: WHERE keeps the rows that match
part: 2
minutes: 25
needs: [sql-first-select]
standard: 2
software: postgresql 18
---
## remember
```quiz
q: Which word names the table a SELECT reads from?
a: FROM
```

## example
Five books, and one question: which were written before 1920?

```sql
CREATE TABLE books (title text, author text, year int);
INSERT INTO books VALUES
  ('Musashi', 'Eiji Yoshikawa', 1935),
  ('The Book of Five Rings', 'Miyamoto Musashi', 1645),
  ('Kokoro', 'Natsume Soseki', 1914),
  ('Botchan', 'Natsume Soseki', 1906),
  ('Rashomon', 'Ryunosuke Akutagawa', 1915);
SELECT title, year FROM books WHERE year < 1920;
```
```output
         title          | year
------------------------+------
 The Book of Five Rings | 1645
 Kokoro                 | 1914
 Botchan                | 1906
 Rashomon               | 1915
(4 rows)
```

## idea
WHERE comes after FROM and holds a condition. The database tests it on every row and keeps only the rows where it is true. Musashi, from 1935, fails the test and stays out.

```term WHERE
WHERE condition: keep only the rows where the condition is true
```
```term AND / OR
AND: both conditions true; OR: at least one; NOT turns a condition around
```

Comparisons are = for equal, <> for not equal (PostgreSQL also takes !=), and < > <= >=. One = sign, not two. Text is compared exactly, capitals too: 'Kokoro' and 'kokoro' are different. BETWEEN 1900 AND 1920 is a short way to write year >= 1900 AND year <= 1920; both ends count.

## exercise
Warm-up: Press [[Super+Return]]. Type dojo db and press [[Enter]], then dojo and [[Enter]], then psql and [[Enter]]. Type SELECT 1914 < 1920; and press [[Enter]]. Predict first: what does the answer say? Then try SELECT 'Kokoro' = 'kokoro'; and [[Enter]]. Type \q and [[Enter]], then exit and [[Enter]].

Real: Type cd ~/dojo/sql and press [[Enter]]. Type nvim soseki.sql and press [[Enter]], then i. The first line is DROP TABLE IF EXISTS books; then copy the example's CREATE TABLE and INSERT lines. Last, write a SELECT for the titles by Natsume Soseki written after 1910. Press [[Esc]], type :wq and press [[Enter]]. Type dojo run psql -f soseki.sql and press [[Enter]]. One row comes back.

Stretch: Predict, then try. Change AND to OR and run the file again. Which books come back now, and why is Musashi one of them? Put AND back. Then explain it back: type nvim ~/notes/explain-sql-where.md and press [[Enter]], then i. In three or four sentences of your own, say what WHERE does to a row, and how AND differs from OR. Save with [[Esc]] and :wq, then read the second hint.

```hint
psql answers t for true and f for false.
```
```hint
WHERE author = 'Natsume Soseki' AND year > 1910; one condition on each side of AND, the name in single quotes.

OR brings four books: Musashi is from 1935, so its second condition is true, and one is enough.

Your words, the checklist: (1) WHERE tests the condition on every row and keeps the true ones; (2) AND needs both conditions true; (3) OR needs at least one; (4) an example of your own, with one = sign and its text in single quotes.
```

## check
```check
run: dojo db >/dev/null && dojo run psql -X -q -At -f soseki.sql
in: sql
expect: Kokoro
```

## answer
The file makes the table again, then keeps the rows where both conditions are true.

```file soseki.sql
DROP TABLE IF EXISTS books;
CREATE TABLE books (title text, author text, year int);
INSERT INTO books VALUES
  ('Musashi', 'Eiji Yoshikawa', 1935),
  ('The Book of Five Rings', 'Miyamoto Musashi', 1645),
  ('Kokoro', 'Natsume Soseki', 1914),
  ('Botchan', 'Natsume Soseki', 1906),
  ('Rashomon', 'Ryunosuke Akutagawa', 1915);
SELECT title FROM books WHERE author = 'Natsume Soseki' AND year > 1910;
```
```do
dojo run psql -X -q -f soseki.sql
```

## behind
A missing value in SQL is NULL: not zero, not empty, but unknown. Any comparison with NULL is unknown too, so WHERE year = NULL keeps no row at all, not even the rows with no year. To find them, write WHERE year IS NULL; and IS NOT NULL for the rest.

```term NULL
SQL's mark for a missing value: unknown, not zero and not empty text
```

```picture
<svg viewBox="0 0 440 80" role="img" aria-label="each row is tested; true rows are kept, false and unknown rows are left out">
<g data-step="1"><rect class="line" x="8" y="24" width="96" height="32" rx="2"/><text class="ink" x="56" y="45" text-anchor="middle">5 rows</text></g>
<g data-step="2"><rect class="mark" x="140" y="24" width="140" height="32" rx="2"/><text class="mark" x="210" y="45" text-anchor="middle">year &lt; 1920</text></g>
<g data-step="3"><rect class="line" x="316" y="24" width="116" height="32" rx="2"/><text class="ink" x="374" y="45" text-anchor="middle">4 rows</text></g>
<g data-step="4"><text class="ink" x="210" y="74" text-anchor="middle">only true passes; false and NULL stay out</text></g>
</svg>
```

Peek at a comparison with NULL: its cell stays empty, because the answer is unknown, not true and not false.

```peek
dojo run psql -c 'SELECT NULL = NULL'
```

## mistakes
- Two equal signs: == is not SQL. One = compares.
- Text without quotes: WHERE author = Soseki looks for a column called soseki.
- year = NULL: it keeps nothing. Write year IS NULL.

## quiz
```quiz
q: Which word keeps only the rows that match a condition?
a: WHERE
q: Which two signs does standard SQL use for not equal?
a: <>
q: Which words find the rows with no value?
a: IS NULL
```

## next
Next: ORDER BY puts the rows in order, and LIMIT keeps the first few.

## checked
- PostgreSQL documentation, 18: https://www.postgresql.org/docs/18/tutorial-select.html
- PostgreSQL documentation, comparison operators, 18: https://www.postgresql.org/docs/18/functions-comparison.html
- PostgreSQL documentation, logical operators, 18: https://www.postgresql.org/docs/18/functions-logical.html

---
id: sql-group-by
title: count, sum and avg; GROUP BY and HAVING
part: 2
minutes: 25
needs: [sql-joins]
standard: 2
software: postgresql 18
---
## remember
```quiz
q: Which join keeps every row of the first table, matched or not?
a: LEFT JOIN
```

## example
How many books, and the oldest year, for each author:

```sql
CREATE TABLE books (title text, author text, year int);
INSERT INTO books VALUES
  ('Musashi', 'Eiji Yoshikawa', 1935),
  ('Kokoro', 'Natsume Soseki', 1914),
  ('Botchan', 'Natsume Soseki', 1906),
  ('I Am a Cat', 'Natsume Soseki', 1905),
  ('Rashomon', 'Ryunosuke Akutagawa', 1915);
SELECT author, count(*) AS n, min(year) AS first
FROM books
GROUP BY author
ORDER BY n DESC, author;
```
```output
       author        | n | first
---------------------+---+-------
 Natsume Soseki      | 3 |  1905
 Eiji Yoshikawa      | 1 |  1935
 Ryunosuke Akutagawa | 1 |  1915
(3 rows)
```

## idea
An aggregate turns many rows into one value: count(*) counts rows, sum adds, avg is the mean, min and max find the ends. GROUP BY author makes one group for each author and one answer row for each group. AS gives an answer column a name you can sort by.

```term GROUP BY
GROUP BY column: one answer row for each different value
```
```term HAVING
HAVING condition: keeps whole groups, after they are counted
```

Every column in the SELECT must be grouped or inside an aggregate: a group of three Soseki books has no single title. Grouping by a primary key is the one exception: each group is one row of that table. WHERE keeps rows before they are grouped; HAVING keeps groups after. count(year) counts only the rows where year is not NULL; count(*) counts every row.

## exercise
Warm-up: Press [[Super+Return]]. Type dojo db and press [[Enter]], then dojo and [[Enter]], then psql and [[Enter]]. Type SELECT count(*), count(n), sum(n), avg(n) FROM (VALUES (2), (4), (NULL::int)) x(n); and press [[Enter]]. Predict first: is the avg 2 or 3? Type \q and [[Enter]], then exit and [[Enter]].

Real: Type cd ~/dojo/sql and press [[Enter]]. Type nvim prolific.sql and press [[Enter]], then i. Start with DROP TABLE IF EXISTS books; and copy the example's CREATE TABLE and INSERT. Last, write a SELECT for each author with more than one book: the author and how many. Press [[Esc]], type :wq and press [[Enter]]. Type dojo run psql -f prolific.sql and press [[Enter]].

Stretch: Predict, then try. Add WHERE year > 1910 before the GROUP BY. Does Soseki still have more than one book? Then take the WHERE out again.

```hint
count and avg skip NULL; count(*) does not. The mean is of the values that are there. avg of whole numbers is an exact decimal: 3 shows as 3.0000000000000000.
```
```hint
SELECT author, count(*) FROM books GROUP BY author HAVING count(*) > 1; a condition on a count goes in HAVING, not WHERE.

After 1910 Soseki has only Kokoro, so no group is left: 0 rows.
```

## check
```check
run: dojo db >/dev/null && dojo run psql -X -q -At -f prolific.sql
in: sql
expect: Natsume Soseki|3
```

## answer
The file groups the books by author, counts each group, and keeps the groups with more than one.

```file prolific.sql
DROP TABLE IF EXISTS books;
CREATE TABLE books (title text, author text, year int);
INSERT INTO books VALUES
  ('Musashi', 'Eiji Yoshikawa', 1935),
  ('Kokoro', 'Natsume Soseki', 1914),
  ('Botchan', 'Natsume Soseki', 1906),
  ('I Am a Cat', 'Natsume Soseki', 1905),
  ('Rashomon', 'Ryunosuke Akutagawa', 1915);
SELECT author, count(*) FROM books GROUP BY author HAVING count(*) > 1;
```
```do
dojo run psql -X -q -f prolific.sql
```

## behind
The parts run in this order, whatever order they are written in: FROM, WHERE, GROUP BY, HAVING, SELECT, ORDER BY, LIMIT. So WHERE cannot use count(*): when WHERE runs, nothing is counted yet. ORDER BY comes after SELECT, so it can use a name made with AS, like n.

```picture
<svg viewBox="0 0 440 80" role="img" aria-label="rows are filtered by WHERE, grouped, then groups are filtered by HAVING">
<g data-step="1"><rect class="line" x="8" y="24" width="96" height="32" rx="2"/><text class="ink" x="56" y="45" text-anchor="middle">WHERE</text></g>
<g data-step="2"><rect class="mark" x="140" y="24" width="140" height="32" rx="2"/><text class="mark" x="210" y="45" text-anchor="middle">GROUP BY</text></g>
<g data-step="3"><rect class="line" x="316" y="24" width="116" height="32" rx="2"/><text class="ink" x="374" y="45" text-anchor="middle">HAVING</text></g>
<g data-step="4"><text class="ink" x="210" y="74" text-anchor="middle">rows are kept, then grouped, then groups are kept</text></g>
</svg>
```

Peek at a column that is neither grouped nor counted: the database says which one.

```peek
dojo run psql -c "SELECT n, count(*) FROM (VALUES (1, 'a'), (1, 'b')) x(n, l) GROUP BY l"
```

## mistakes
- WHERE count(*) > 1: aggregate functions are not allowed in WHERE. Use HAVING.
- SELECT title, count(*) FROM books GROUP BY author: title must appear in the GROUP BY clause or be used in an aggregate function.
- count(column) where you meant count(*): rows with NULL in that column are not counted.

## quiz
```quiz
q: Which clause makes one answer row for each different value?
a: GROUP BY
q: Which clause keeps or drops whole groups after counting?
a: HAVING
q: Which aggregate gives the mean of a column?
a: avg
```

## next
Next: an index, and EXPLAIN, which shows how the database finds your rows.

## checked
- PostgreSQL documentation, aggregate functions (tutorial), 18: https://www.postgresql.org/docs/18/tutorial-agg.html
- PostgreSQL documentation, aggregate functions, 18: https://www.postgresql.org/docs/18/functions-aggregate.html
- PostgreSQL documentation, GROUP BY and HAVING, 18: https://www.postgresql.org/docs/18/queries-table-expressions.html
- PostgreSQL documentation, SELECT, order of processing, 18: https://www.postgresql.org/docs/18/sql-select.html

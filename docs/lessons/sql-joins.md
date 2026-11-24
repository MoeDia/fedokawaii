---
id: sql-joins
title: JOIN puts two tables side by side
part: 2
minutes: 25
needs: [sql-keys]
standard: 2
software: postgresql 18
---
## remember
```quiz
q: Which word makes a column point at a key in another table?
a: REFERENCES
```

## example
Each book next to its author's name, read from two tables at once:

```sql
CREATE TABLE authors (id int PRIMARY KEY, name text NOT NULL);
CREATE TABLE books (
  id int PRIMARY KEY, title text NOT NULL, author_id int REFERENCES authors (id)
);
INSERT INTO authors VALUES (1, 'Natsume Soseki'), (2, 'Eiji Yoshikawa'), (3, 'Yukio Mishima');
INSERT INTO books VALUES (1, 'Kokoro', 1), (2, 'Botchan', 1), (3, 'Musashi', 2);
SELECT b.title, a.name
FROM books b JOIN authors a ON a.id = b.author_id
ORDER BY b.title;
```
```output
  title  |      name
---------+----------------
 Botchan | Natsume Soseki
 Kokoro  | Natsume Soseki
 Musashi | Eiji Yoshikawa
(3 rows)
```

## idea
JOIN pairs each row of one table with the rows of the other where ON is true. Here each book finds the author whose id is its author_id. A short name after a table, books b, lets you write b.title: the column title of books. When both tables have an id, the short name says which one you mean.

```term JOIN ON
FROM a JOIN b ON condition: the pairs of rows where the condition is true
```
```term LEFT JOIN
every row of the left table, with NULLs where the right has no match
```

Mishima has no book here, so a plain JOIN leaves him out: it keeps only rows that found a partner. LEFT JOIN keeps every row of the table written first, and fills the other table's columns with NULL where nothing matched.

## exercise
Warm-up: Press [[Super+Return]]. Type dojo db and press [[Enter]], then dojo and [[Enter]], then psql and [[Enter]]. Type SELECT * FROM (VALUES (1), (2)) x(n) JOIN (VALUES (2), (3)) y(m) ON x.n = y.m; and press [[Enter]]. Predict first: how many rows come back? Type \q and [[Enter]], then exit and [[Enter]].

Real: Type cd ~/dojo/sql and press [[Enter]]. Type nvim pairs.sql and press [[Enter]], then i. Start with DROP TABLE IF EXISTS books, authors; and copy the example's tables and INSERTs. Last, list every author's name with the titles of their books, the authors with no book too, sorted by name, then title. Press [[Esc]], type :wq and press [[Enter]]. Type dojo run psql -f pairs.sql and press [[Enter]].

Stretch: Predict, then try. Swap the two tables: FROM books b LEFT JOIN authors a. Does Mishima still appear? Then swap them back.

```hint
VALUES makes a small table in place; x(n) names it x and its column n. Only 2 is on both sides.
```
```hint
FROM authors a LEFT JOIN books b ON b.author_id = a.id ORDER BY a.name, b.title; authors first, because every author must stay.

Swapped, Mishima is gone: books is now the left table, and no book has him.
```

## check
```check
run: dojo db >/dev/null && dojo run psql -X -q -At -f pairs.sql
in: sql
expect: Eiji Yoshikawa|Musashi
expect: Natsume Soseki|Botchan
expect: Natsume Soseki|Kokoro
expect: Yukio Mishima|
```

## answer
The file makes both tables, then keeps every author, with a title where one matches and an empty cell where none does.

```file pairs.sql
DROP TABLE IF EXISTS books, authors;
CREATE TABLE authors (id int PRIMARY KEY, name text NOT NULL);
CREATE TABLE books (
  id int PRIMARY KEY, title text NOT NULL, author_id int REFERENCES authors (id)
);
INSERT INTO authors VALUES (1, 'Natsume Soseki'), (2, 'Eiji Yoshikawa'), (3, 'Yukio Mishima');
INSERT INTO books VALUES (1, 'Kokoro', 1), (2, 'Botchan', 1), (3, 'Musashi', 2);
SELECT a.name, b.title
FROM authors a LEFT JOIN books b ON b.author_id = a.id
ORDER BY a.name, b.title;
```
```do
dojo run psql -X -q -f pairs.sql
```

## behind
Think of a JOIN as every pair of rows: a row of authors next to a row of books. ON keeps only the true pairs. Three authors and three books make nine pairs; ON keeps three. The database usually finds the matches a quicker way, without trying every pair. Without ON, a plain JOIN is a syntax error. Write CROSS JOIN and you really do get all nine. It is almost never what you meant.

```picture
<svg viewBox="0 0 440 80" role="img" aria-label="a book row and an author row are paired when the author number matches the author's id">
<g data-step="1"><rect class="line" x="8" y="24" width="96" height="32" rx="2"/><text class="ink" x="56" y="45" text-anchor="middle">Kokoro, 1</text></g>
<g data-step="2"><rect class="mark" x="140" y="24" width="140" height="32" rx="2"/><text class="mark" x="210" y="45" text-anchor="middle">1 = id?</text></g>
<g data-step="3"><rect class="line" x="316" y="24" width="116" height="32" rx="2"/><text class="ink" x="374" y="45" text-anchor="middle">1, Soseki</text></g>
<g data-step="4"><text class="ink" x="210" y="74" text-anchor="middle">ON decides which pairs are kept</text></g>
</svg>
```

Peek at a join with no ON: every row meets every row.

```peek
dojo run psql -c "SELECT * FROM (VALUES ('a'), ('b')) x(l) CROSS JOIN (VALUES (1), (2), (3)) y(n)"
```

## mistakes
- A plain JOIN where some rows have no partner: those rows quietly vanish. LEFT JOIN keeps them.
- id with no table name when both tables have an id: column reference "id" is ambiguous. Write a.id or b.id.
- The ON joins the wrong columns, a.id = b.id: it pairs author 1 with book 1, which means nothing.

## quiz
```quiz
q: Which word, after JOIN, gives the condition a pair must meet?
a: ON
q: Which join keeps every row of the first table, matched or not?
a: LEFT JOIN
q: Which join pairs every row with every row?
a: CROSS JOIN
```

## next
Next: count, sum and avg, and GROUP BY: one answer for each author.

## checked
- PostgreSQL documentation, joins between tables, 18: https://www.postgresql.org/docs/18/tutorial-join.html
- PostgreSQL documentation, the FROM clause and joined tables, 18: https://www.postgresql.org/docs/18/queries-table-expressions.html
- PostgreSQL documentation, VALUES lists, 18: https://www.postgresql.org/docs/18/queries-values.html

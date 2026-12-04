---
id: proj-lending
title: Week 11 project: who has my book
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
q: Which clause keeps only the rows where a test is true?
a: WHERE
```

## example
A loan points at a friend, and the table refuses a loan to nobody:

```sql
CREATE TABLE friends (id int PRIMARY KEY, name text NOT NULL);
CREATE TABLE loans (
  id int PRIMARY KEY,
  title text NOT NULL,
  friend_id int NOT NULL REFERENCES friends (id)
);
INSERT INTO friends VALUES (1, 'Aiko');
INSERT INTO loans VALUES (1, 'Kokoro', 1);
SELECT title FROM loans;
```
```output
 title
--------
 Kokoro
(1 row)
```

## idea
Today there is nothing new. You build one small database from the week. It remembers which of your books a friend has. Each fact is written once, and the rules refuse a loan that makes no sense.

Build it in four pieces and run after each one.

1. The tables: friends and loans, with keys.
2. The rules: a loan needs a friend and a title.
3. The rows: two friends, three loans, and one loan to a friend who is not there.
4. The questions: who has what, newest loan first, and only the first two.

## exercise
Warm-up: Predict first. A loan names friend 9, and no friend 9 exists. Is the loan stored? You see it in piece 3.

Real: Press [[Super+Return]]: a terminal opens. Type mkdir -p ~/dojo/sql and press [[Enter]], then cd ~/dojo/sql and [[Enter]]. Type nvim lending.sql and press [[Enter]], then i.

Piece 1 and 2: Start with DROP TABLE IF EXISTS loans, friends; and copy the example's two CREATE TABLEs. Add a column lent date NOT NULL to loans, after title.

Piece 3: Insert friends 1 Aiko and 2 Ren. Insert four loans. Loan 1 is Kokoro to 1 on 2026-11-02, and loan 2 is Botchan to 2 on 2026-11-20. Loan 3 is Musashi to 1 on 2026-12-01, and loan 4 is Ghost to 9 on 2026-12-02.

Piece 4: Type SELECT title, lent FROM loans WHERE friend_id = 1 ORDER BY lent DESC LIMIT 2; Press [[Esc]], type :wq and press [[Enter]]. Type dojo db and [[Enter]], then dojo run psql -f lending.sql and [[Enter]]. Read the ERROR, then the two rows.

Stretch: Write one line: why is Aiko's name in friends only, and not in every loan?

```hint
The date column is lent date NOT NULL. Dates are written in single quotes: '2026-12-01'.
```
```hint
Ghost is refused by the foreign key, so the question prints Musashi, then Kokoro. Aiko's name is written once: to correct a spelling, change one row.
```

## check
```check
run: dojo db >/dev/null && dojo run psql -X -q -At -f lending.sql 2>/dev/null
in: sql
expect: Musashi|2026-12-01
expect: Kokoro|2026-11-02
```

## answer
The file makes both tables, fills them, and asks. The foreign key refuses Ghost.

```file lending.sql
DROP TABLE IF EXISTS loans, friends;
CREATE TABLE friends (id int PRIMARY KEY, name text NOT NULL);
CREATE TABLE loans (
  id int PRIMARY KEY,
  title text NOT NULL,
  lent date NOT NULL,
  friend_id int NOT NULL REFERENCES friends (id)
);
INSERT INTO friends VALUES (1, 'Aiko'), (2, 'Ren');
INSERT INTO loans VALUES
  (1, 'Kokoro', '2026-11-02', 1),
  (2, 'Botchan', '2026-11-20', 2),
  (3, 'Musashi', '2026-12-01', 1);
INSERT INTO loans VALUES (4, 'Ghost', '2026-12-02', 9);
SELECT title, lent FROM loans WHERE friend_id = 1 ORDER BY lent DESC LIMIT 2;
```
```do
dojo run psql -X -q -f lending.sql
```

## behind
Four habits make a small database you can trust. Keys name each row. NOT NULL leaves no hole. REFERENCES refuses a loan to nobody. WHERE, ORDER BY and LIMIT turn the table into an answer: keep the true rows, sort them, cut the list. The order of the clauses is fixed: WHERE first, then ORDER BY, then LIMIT.

```picture
<svg viewBox="0 0 440 80" role="img" aria-label="rows are filtered, then sorted, then cut">
<g data-step="1"><rect class="line" x="8" y="24" width="96" height="32" rx="2"/><text class="ink" x="56" y="45" text-anchor="middle">WHERE</text></g>
<g data-step="2"><rect class="line" x="164" y="24" width="112" height="32" rx="2"/><text class="ink" x="220" y="45" text-anchor="middle">ORDER BY</text></g>
<g data-step="3"><rect class="mark" x="336" y="24" width="96" height="32" rx="2"/><text class="mark" x="384" y="45" text-anchor="middle">LIMIT</text></g>
</svg>
```

Peek: the table as the server keeps it.

```peek
dojo run psql -c '\d loans'
```

## mistakes
- Dropping friends before loans: refused, because loans still points at it.
- A date without quotes: 2026-12-01 is read as a sum.
- ORDER BY before WHERE: a syntax error. The order is WHERE, ORDER BY, LIMIT.

## quiz
```quiz
q: What refuses a loan to a friend who is not there?
a: the foreign key
q: Which word sorts the newest first?
a: DESC
q: Which clause cuts the list to two rows?
a: LIMIT
```

## next
Next: JOIN puts a loan and its friend side by side again.

## checked
- PostgreSQL documentation, constraints, 18: https://www.postgresql.org/docs/18/ddl-constraints.html
- PostgreSQL documentation, ORDER BY and LIMIT, 18: https://www.postgresql.org/docs/18/queries-limit.html
- PostgreSQL documentation, date and time types, 18: https://www.postgresql.org/docs/18/datatype-datetime.html

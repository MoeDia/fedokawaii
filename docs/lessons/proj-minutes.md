---
id: proj-minutes
title: Week 12 project: minutes by author
part: 2
minutes: 25
needs: [sql-bookshelf]
standard: 2
software: postgresql 18
---
## remember
```quiz
q: Which clause keeps or drops whole groups after counting?
a: HAVING
q: Which statement keeps every change since BEGIN?
a: COMMIT
```

## example
Two tables, one day's reading put in as one transaction, and the minutes added up by author:

```sql
CREATE TABLE books (id int PRIMARY KEY, author text NOT NULL);
CREATE TABLE sittings (book_id int REFERENCES books (id), minutes int);
BEGIN;
INSERT INTO books VALUES (1, 'Natsume Soseki'), (2, 'Eiji Yoshikawa');
INSERT INTO sittings VALUES (1, 40), (1, 35), (2, 25);
COMMIT;
SELECT b.author, sum(s.minutes) AS minutes
FROM books b JOIN sittings s ON s.book_id = b.id
GROUP BY b.author
ORDER BY minutes DESC;
```
```output
     author     | minutes
----------------+---------
 Natsume Soseki |      75
 Eiji Yoshikawa |      25
(2 rows)
```

## idea
Today there is nothing new. You build one small reading log from the week. Each sitting is a book and its minutes. Each day goes in whole, or not at all.

Build it in four pieces and run after each one.

1. The tables: books, and sittings that point at a book.
2. The rule: a sitting has more than zero minutes.
3. The days: three days, each its own transaction. One day holds a mistake.
4. The question: minutes by author, largest first, only the authors read for 30 minutes or more.

A sitting is a time you sat down with one book.

## exercise
Warm-up: Predict first. On the second day you read Botchan for 30 minutes, then typed 0 minutes for Musashi. Do the 30 minutes count? You see it in piece 3.

Real: Press [[Super+Return]]: a terminal opens. Type cd ~/dojo/sql and press [[Enter]]. Type nvim minutes.sql and press [[Enter]], then i.

Piece 1 and 2: Start with DROP TABLE IF EXISTS sittings, books; then copy the example's tables. Give books a title text NOT NULL column after id. Give sittings a day date NOT NULL column before minutes. Make minutes int NOT NULL CHECK (minutes > 0).

Piece 3: Insert four books: 1 Kokoro and 2 Botchan by Natsume Soseki, 3 Musashi by Eiji Yoshikawa, 4 Rashomon by Ryunosuke Akutagawa. Day one, 2026-12-01: Kokoro 40, Musashi 25. Day two, 2026-12-02: Botchan 30, then Musashi 0, as two INSERTs. Day three, 2026-12-03: Botchan 35, Musashi 20, Rashomon 15. Put each day between BEGIN; and COMMIT;.

Piece 4: Write the example's SELECT, and add HAVING sum(s.minutes) >= 30 after GROUP BY. Press [[Esc]], type :wq and press [[Enter]]. Type dojo db and [[Enter]], then dojo run psql -X -q -f minutes.sql and [[Enter]]. Read the ERROR, then the two rows.

Stretch: Akutagawa read for 15 minutes and is not in the answer. Which clause dropped him? Change one word to find out.

```hint
After an error inside BEGIN, PostgreSQL refuses the rest of that transaction. Its COMMIT then becomes a ROLLBACK.
```
```hint
The 30 minutes are lost with the 0: Soseki has 75, Yoshikawa 45. HAVING dropped Akutagawa: with >= 10 he comes back.
```

## check
```check
run: dojo db >/dev/null && dojo run psql -X -q -At -f minutes.sql 2>/dev/null
in: sql
expect: Natsume Soseki|75
expect: Eiji Yoshikawa|45
```

## answer
Each day is its own transaction. The CHECK refuses the 0, so day two is rolled back whole.

```file minutes.sql
DROP TABLE IF EXISTS sittings, books;
CREATE TABLE books (id int PRIMARY KEY, title text NOT NULL, author text NOT NULL);
CREATE TABLE sittings (
  book_id int NOT NULL REFERENCES books (id),
  day date NOT NULL,
  minutes int NOT NULL CHECK (minutes > 0)
);
INSERT INTO books VALUES
  (1, 'Kokoro', 'Natsume Soseki'), (2, 'Botchan', 'Natsume Soseki'),
  (3, 'Musashi', 'Eiji Yoshikawa'), (4, 'Rashomon', 'Ryunosuke Akutagawa');
BEGIN;
INSERT INTO sittings VALUES (1, '2026-12-01', 40), (3, '2026-12-01', 25);
COMMIT;
BEGIN;
INSERT INTO sittings VALUES (2, '2026-12-02', 30);
INSERT INTO sittings VALUES (3, '2026-12-02', 0);
COMMIT;
BEGIN;
INSERT INTO sittings VALUES (2, '2026-12-03', 35), (3, '2026-12-03', 20), (4, '2026-12-03', 15);
COMMIT;
SELECT b.author, sum(s.minutes)
FROM books b JOIN sittings s ON s.book_id = b.id
GROUP BY b.author
HAVING sum(s.minutes) >= 30
ORDER BY sum(s.minutes) DESC;
```
```do
dojo run psql -X -q -f minutes.sql
```

## behind
The question runs in a fixed order. FROM and JOIN make the pairs first. GROUP BY gathers the pairs of each author. HAVING drops the small groups, and ORDER BY sorts what is left.

The transaction protects the days. A day with a mistake leaves no half day behind it.

```picture
<svg viewBox="0 0 456 80" role="img" aria-label="rows are joined, grouped, the small groups dropped, the rest sorted">
<g data-step="1"><rect class="line" x="8" y="24" width="88" height="32" rx="2"/><text class="ink" x="52" y="45" text-anchor="middle">JOIN</text></g>
<g data-step="2"><rect class="line" x="124" y="24" width="96" height="32" rx="2"/><text class="ink" x="172" y="45" text-anchor="middle">GROUP BY</text></g>
<g data-step="3"><rect class="line" x="248" y="24" width="88" height="32" rx="2"/><text class="ink" x="292" y="45" text-anchor="middle">HAVING</text></g>
<g data-step="4"><rect class="mark" x="364" y="24" width="84" height="32" rx="2"/><text class="mark" x="406" y="45" text-anchor="middle">ORDER</text></g>
</svg>
```

Peek: the rule as the server keeps it.

```peek
dojo run psql -X -c '\d sittings'
```

## mistakes
- Putting the 0 in its own transaction: then Botchan's 30 minutes stay, and day two is half kept.
- HAVING before GROUP BY: a syntax error. The order is GROUP BY, HAVING, ORDER BY.
- WHERE sum(s.minutes) >= 30: WHERE sees single rows, never a group's sum.

## quiz
```quiz
q: What happens to a whole transaction when one of its statements fails?
a: it is rolled back
q: Which clause drops the groups with too few minutes?
a: HAVING
q: Which clause makes one answer row for each author?
a: GROUP BY
```

## next
Next: the web, starting with a page of plain HTML. Later lessons show this shelf on it.

## checked
- PostgreSQL documentation, transactions (tutorial), 18: https://www.postgresql.org/docs/18/tutorial-transactions.html
- PostgreSQL documentation, aggregate functions (tutorial), 18: https://www.postgresql.org/docs/18/tutorial-agg.html
- PostgreSQL documentation, GROUP BY and HAVING, 18: https://www.postgresql.org/docs/18/queries-table-expressions.html
- PostgreSQL documentation, constraints (CHECK), 18: https://www.postgresql.org/docs/18/ddl-constraints.html

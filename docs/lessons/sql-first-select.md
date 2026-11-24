---
id: sql-first-select
title: A table, and the question you ask it
part: 2
minutes: 25
needs: [reading-docs]
standard: 2
software: postgresql 18
---
## remember
```quiz
q: Which flag shows a command's own short help?
a: --help
```

## example
Three books go into a table. Then one question asks for two of its columns:

```sql
CREATE TABLE books (title text, author text, year int);
INSERT INTO books VALUES
  ('Musashi', 'Eiji Yoshikawa', 1935),
  ('The Book of Five Rings', 'Miyamoto Musashi', 1645),
  ('Kokoro', 'Natsume Soseki', 1914);
SELECT title, year FROM books;
```
```output
         title          | year
------------------------+------
 Musashi                | 1935
 The Book of Five Rings | 1645
 Kokoro                 | 1914
(3 rows)
```

## idea
A database keeps data in tables. A table has named columns, and each row holds one thing: here, one book. SQL is the language you use to ask the database. Its answer is a table too.

```term database
a named set of tables that PostgreSQL keeps on disk
```
```term SQL
the language you ask a database in: SELECT title FROM books;
```
```term table
rows and named columns; every row has the same columns
```
```term SELECT
SELECT columns FROM table: read those columns of every row
```

SELECT names the columns you want, FROM names the table. SELECT * means every column. A semicolon ends each statement. The words are not case-sensitive, but writing SQL's own words in capitals keeps them apart from your names. Your own names are folded to lowercase, unless you put them in double quotes. Text goes in single quotes: 'Kokoro'.

The database here is PostgreSQL. It runs in the dojo box, so nothing you do there can touch your files outside ~/dojo.

```term psql
the terminal program that sends your SQL to PostgreSQL and shows the answer
```

## exercise
Warm-up: Press [[Super+Return]]: a terminal opens. Type dojo db and press [[Enter]]: PostgreSQL starts in the box. The very first time, the box is built too: that takes minutes and the internet. Then type dojo and press [[Enter]] to step into the box. Type psql and press [[Enter]]. The prompt becomes dojo=#. Type SELECT 6 * 7; and press [[Enter]]. Predict first: what is the column called? Type \q and press [[Enter]] to leave psql, then exit and [[Enter]] to leave the box.

Real: Type mkdir -p ~/dojo/sql and press [[Enter]], then cd ~/dojo/sql and [[Enter]]. Type nvim shelf.sql and press [[Enter]], then i. The first line is DROP TABLE IF EXISTS books; so the file can run again. Below it, copy the example's CREATE TABLE and INSERT lines. Last, write a SELECT for title and author. Press [[Esc]], type :wq and press [[Enter]]. Type dojo run psql -f shelf.sql and press [[Enter]].

Stretch: Predict, then try. Change your SELECT to SELECT * FROM books; and run the file again. How many columns come back, and in which order? Then change the line back.

```hint
A column made by a calculation has no name of its own. PostgreSQL calls it ?column?.
```
```hint
SELECT title, author FROM books; with the comma between the two names and the semicolon at the end.

SELECT * gives three columns, title, author, year: the order CREATE TABLE names them in.
```

## check
```check
run: dojo db >/dev/null && dojo run psql -X -q -At -f shelf.sql
in: sql
expect: Musashi|Eiji Yoshikawa
expect: The Book of Five Rings|Miyamoto Musashi
expect: Kokoro|Natsume Soseki
```

## answer
The file drops the old table, makes it again, fills it, and asks for two columns.

```file shelf.sql
DROP TABLE IF EXISTS books;
CREATE TABLE books (title text, author text, year int);
INSERT INTO books VALUES
  ('Musashi', 'Eiji Yoshikawa', 1935),
  ('The Book of Five Rings', 'Miyamoto Musashi', 1645),
  ('Kokoro', 'Natsume Soseki', 1914);
SELECT title, author FROM books;
```
```do
dojo run psql -X -q -f shelf.sql
```

## behind
psql is a client: a program that asks a server. It sends your text to the PostgreSQL server and draws the answer. The server checks each statement, plans how to read the table, then reads it. Every column has a type. text holds words and int holds whole numbers. So a year written as a word, 'nineteen', is refused.

```picture
<svg viewBox="0 0 440 80" role="img" aria-label="psql sends the statement to the server, the server reads the table and sends rows back">
<g data-step="1"><rect class="line" x="8" y="24" width="96" height="32" rx="2"/><text class="ink" x="56" y="45" text-anchor="middle">psql</text></g>
<g data-step="2"><rect class="line" x="140" y="24" width="140" height="32" rx="2"/><text class="ink" x="210" y="45" text-anchor="middle">server plans</text></g>
<g data-step="3"><rect class="mark" x="316" y="24" width="116" height="32" rx="2"/><text class="mark" x="374" y="45" text-anchor="middle">books</text></g>
<g data-step="4"><text class="ink" x="210" y="74" text-anchor="middle">3 rows come back</text></g>
</svg>
```

Peek at what psql knows about your table: its columns and their types.

```peek
dojo run psql -c '\d books'
```

## mistakes
- Forgetting the semicolon: psql waits, and its prompt turns to dojo-#.
- Double quotes around text: "Kokoro" means a column called Kokoro. Text takes single quotes.
- A NOTICE that the table does not exist, skipping, on the first run: DROP TABLE IF EXISTS says so, and it is fine.

## quiz
```quiz
q: Which word names the table a SELECT reads from?
a: FROM
q: Which sign after SELECT means every column?
a: *
q: Which sign ends a statement in SQL?
a: ;
```

## next
Next: WHERE, which keeps only the rows that match a question.

## checked
- PostgreSQL documentation, 18: https://www.postgresql.org/docs/18/tutorial-select.html
- PostgreSQL documentation, SELECT, 18: https://www.postgresql.org/docs/18/sql-select.html
- PostgreSQL documentation, psql, 18: https://www.postgresql.org/docs/18/app-psql.html

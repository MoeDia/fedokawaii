---
id: sql-psycopg
title: psycopg 3: PostgreSQL from Python, safely
part: 2
minutes: 25
needs: [sql-backups]
standard: 2
software: postgresql 18
---
## remember
```quiz
q: Which program writes a table out as a file of SQL?
a: pg_dump
```

## example
Python opens the database, makes a table, puts two books in and asks for the long one:

```python
import psycopg

with psycopg.connect() as conn:
    conn.execute("DROP TABLE IF EXISTS wishlist")
    conn.execute("CREATE TABLE wishlist (title text PRIMARY KEY, pages int)")
    for title, pages in [("Kokoro", 248), ("Snow Country", 175)]:
        conn.execute("INSERT INTO wishlist VALUES (%s, %s)", (title, pages))
    for title, pages in conn.execute("SELECT title, pages FROM wishlist WHERE pages > %s", (200,)):
        print(title, pages)
```
```output
Kokoro 248
```

## idea
psycopg is the library Python uses to talk to PostgreSQL; version 3 is imported as psycopg. psycopg.connect() with nothing in the brackets finds the database the way plain psql does in the box: user dojo, database dojo. conn.execute runs a statement. A SELECT gives back rows, and each row is a tuple: its values in round brackets, in a fixed order, like (13,). A for loop unpacks them; fetchone() gives just the first row.

```term psycopg.connect()
psycopg.connect(): open a connection to the database
```
```term %s
%s: a placeholder; the value comes from the tuple after the SQL
```

Values never go into the SQL string with an f-string. They go in a tuple after it, one %s for each, and psycopg sends them apart from the SQL. A title like Ken's Diary then stays a title, quote and all, and nothing typed in can become SQL. One value is still a tuple: (200,), with the comma.

The with block is one transaction. When it ends without an error, psycopg runs COMMIT; when an error leaves it, ROLLBACK. Then the connection is closed.

## exercise
Warm-up: Press [[Super+Return]]. Type dojo db and press [[Enter]], then dojo and [[Enter]], then python3 and [[Enter]]. Type import psycopg and press [[Enter]], then conn = psycopg.connect() and [[Enter]]. Type conn.execute("SELECT %s + %s", (6, 7)).fetchone() and press [[Enter]]. Predict first: what comes back, and is it a number or a tuple? Type conn.close() and [[Enter]], exit() and [[Enter]], then exit and [[Enter]].

Real: Type cd ~/dojo/sql and press [[Enter]]. Type nvim wishlist.py and press [[Enter]], then i. Import psycopg and open a with block like the example's. Neovim says psycopg could not be resolved: it is in the box, not on the PC. In the block, start with DROP TABLE IF EXISTS wishlist so the file can run again, then the example's CREATE TABLE. Put three books in with %s: Kokoro, 248 pages; Musashi, 970 pages; Hokusai's Fuji, 102 pages. Print the number of books, then every book over 200 pages, longest first, each as title: pages. Press [[Esc]], type :wq and press [[Enter]]. Type dojo run python3 wishlist.py and press [[Enter]].

Stretch: Attack your own table. In a new file, find.py: import psycopg, name = input("Title: "), a with block, and in it print(conn.execute(f"SELECT title FROM wishlist WHERE title = '{name}'").fetchall()). Type dojo run python3 find.py and [[Enter]], then Kokoro and [[Enter]]: one row. Predict first: how many rows does x' OR 'x' = 'x find? Run it again with that as the title. Now mend it with %s and (name,), and attack again.

```hint
The count is one row with one value: conn.execute("SELECT count(*) FROM wishlist").fetchone()[0] is the number. print(n, "books") prints 3 books.
```
```hint
SELECT title, pages FROM wishlist WHERE pages > %s ORDER BY pages DESC with (200,) after it, and print(f"{title}: {pages}") for each row: the f-string makes the line Python prints, not the SQL.

The attack finds all three books: its quotes make WHERE title = 'x' OR 'x' = 'x', true for every row. Mended: conn.execute("SELECT title FROM wishlist WHERE title = %s", (name,)). The attack finds [], no book, for no title reads x' OR 'x' = 'x in full.
```

## check
```check
run: dojo db >/dev/null && dojo run python3 wishlist.py 2>&1
in: sql
expect: 3 books
expect: Musashi: 970
expect: Kokoro: 248
```

## answer
The file makes the table again, puts the three books in with placeholders, and prints what it finds. Hokusai's quote goes in as a value, so it breaks nothing.

```file wishlist.py
import psycopg

books = [("Kokoro", 248), ("Musashi", 970), ("Hokusai's Fuji", 102)]

with psycopg.connect() as conn:
    conn.execute("DROP TABLE IF EXISTS wishlist")
    conn.execute("CREATE TABLE wishlist (title text PRIMARY KEY, pages int)")
    for title, pages in books:
        conn.execute("INSERT INTO wishlist VALUES (%s, %s)", (title, pages))
    print(conn.execute("SELECT count(*) FROM wishlist").fetchone()[0], "books")
    rows = conn.execute("SELECT title, pages FROM wishlist WHERE pages > %s ORDER BY pages DESC", (200,))
    for title, pages in rows:
        print(f"{title}: {pages}")
```
```do
dojo run python3 wishlist.py
```

## behind
With an f-string, the quote in Hokusai's Fuji ends the SQL string early. PostgreSQL reads INSERT INTO wishlist VALUES ('Hokusai's Fuji', 102) and stops at the s. The error leaves the with block, so psycopg rolls back all of it, the DROP TABLE too. The table is the one the run before left. A name like x' OR 'x' = 'x is worse: it changes what the query means and finds every row. One like x'; DELETE FROM wishlist; -- empties the table. That trick is SQL injection. A placeholder sends the value on its own, so it is only ever data.

```term SQL injection
text someone types in that the database then runs as SQL
```

```picture
<svg viewBox="0 0 440 80" role="img" aria-label="The SQL with a placeholder and the values travel to PostgreSQL apart">
<g data-step="1"><rect class="line" x="8" y="8" width="232" height="28" rx="2"/><text class="ink" x="124" y="27" text-anchor="middle">VALUES (%s, %s)</text></g>
<g data-step="2"><rect class="mark" x="8" y="44" width="232" height="28" rx="2"/><text class="mark" x="124" y="63" text-anchor="middle">("Hokusai's Fuji", 102)</text></g>
<g data-step="3"><rect class="line" x="296" y="24" width="136" height="32" rx="2"/><text class="ink" x="364" y="45" text-anchor="middle">PostgreSQL</text></g>
</svg>
```

Peek at the same name asked both ways: the f-string says Kokoro matches it, the placeholder says no.

```peek
dojo run python3 -c "import psycopg; c = psycopg.connect(); n = \"x' OR 'x' = 'x\"; print(c.execute(f\"SELECT 'Kokoro' = '{n}'\").fetchone(), c.execute('SELECT %s = %s', ('Kokoro', n)).fetchone())"
```

## mistakes
- TypeError: object of type 'int' has no len(): one value written as (200) is only a number. Write (200,).
- syntax error at or near "$1": a placeholder stands for a value, never for a table or a column name.
- Rows gone after the script ends: conn = psycopg.connect() without a with block keeps nothing until conn.commit().
- current transaction is aborted: an error caught with try inside the with block still spoils the transaction, and nothing in the block is kept.

## quiz
```quiz
q: What stands for a value in psycopg's SQL?
a: %s
q: Which word does psycopg run when a with block ends without an error?
a: COMMIT
q: How is the one value 200 written as parameters?
a: (200,)
```

## next
Next: the bookshelf, your own books in a schema of your own, the database a web app reads later.

## checked
- psycopg 3 documentation, basic module usage, 3.3: https://www.psycopg.org/psycopg3/docs/basic/usage.html
- psycopg 3 documentation, passing parameters to SQL queries, 3.3: https://www.psycopg.org/psycopg3/docs/basic/params.html
- psycopg 3 documentation, transactions management, 3.3: https://www.psycopg.org/psycopg3/docs/basic/transactions.html
- OWASP, SQL Injection Prevention Cheat Sheet (parameterized queries), 2026-11: https://cheatsheetseries.owasp.org/cheatsheets/SQL_Injection_Prevention_Cheat_Sheet.html
- PostgreSQL documentation, libpq environment variables, 18: https://www.postgresql.org/docs/18/libpq-envars.html
- PostgreSQL documentation, string constants, 18: https://www.postgresql.org/docs/18/sql-syntax-lexical.html
- Fedora packages, python3-psycopg3 (3.3.9 in Fedora 45), 45: https://packages.fedoraproject.org/pkgs/python-psycopg3/python3-psycopg3/

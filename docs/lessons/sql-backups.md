---
id: sql-backups
title: pg_dump keeps a copy, psql puts it back
part: 2
minutes: 25
needs: [sql-transactions]
standard: 2
software: postgresql 18
---
## remember
```quiz
q: Which statement throws away every change since BEGIN?
a: ROLLBACK
```

## example
Dump a table to a file, then put it back into a new, empty database:

```sql
DROP TABLE IF EXISTS books;
CREATE TABLE books (id int PRIMARY KEY, title text NOT NULL, year int);
INSERT INTO books VALUES (1, 'Kokoro', 1914), (2, 'Botchan', 1906);
\! pg_dump -t books -f books-backup.sql
\! dropdb --if-exists restored
\! createdb restored
\! psql -X -q -d restored -f books-backup.sql >/dev/null
\! psql -X -d restored -c 'SELECT * FROM books'
```
```output
 id |  title  | year
----+---------+------
  1 | Kokoro  | 1914
  2 | Botchan | 1906
(2 rows)
```

## idea
pg_dump writes a database, or with -t one table, as a file of SQL: the CREATE TABLE, the rows, then the keys. Reading that file with psql makes it all again. In psql, \! runs the rest of the line in the shell, so the example stays in one psql. createdb makes a new, empty database and dropdb removes one; psql -d chooses which database to talk to. A backup you never put back is a hope, not a backup: restoring into a new database is the proof.

```term pg_dump
pg_dump -t table -f file.sql: the table as SQL in a file
```
```term restore
psql -d database -f file.sql: run the dump to make it again
```

The file holds the table as it was at the moment pg_dump began, even if rows change while it writes. Near the top come SET lines that make the restore act the same everywhere. A \restrict line opens the file and \unrestrict ends it: between them, psql obeys no other backslash command. The rows come as one COPY, much faster than an INSERT for each.

## exercise
Warm-up: Press [[Super+Return]]. Type dojo db and press [[Enter]], then cd ~/dojo/sql and [[Enter]]. Type dojo run psql -c "CREATE TABLE IF NOT EXISTS notes (t text)" and press [[Enter]], then dojo run pg_dump -t notes and [[Enter]]. Predict first: where in the output is the CREATE TABLE? Then dojo run psql -c "DROP TABLE notes" and [[Enter]].

Real: Type nvim five.sql and press [[Enter]], then i. Write DROP TABLE IF EXISTS books; then a books table with an id PRIMARY KEY, a title and a year. Add an INSERT of five books. Press [[Esc]], type :wq and press [[Enter]]. Type nvim backup.sh and press [[Enter]], then i. On one line psql -X -q -f five.sql, on the next a pg_dump of books into books-backup.sql. Press [[Esc]], type :wq and press [[Enter]]. Type dojo run bash backup.sh and press [[Enter]]. Then prove it, each line followed by [[Enter]]: dojo run dropdb --if-exists restored, dojo run createdb restored, then dojo run psql -d restored -f books-backup.sql. Last, dojo run psql -d restored -c "SELECT count(*) FROM books".

Stretch: Predict, then try. Run dojo run psql -f books-backup.sql into the dojo database, where books is still there. What does the restore say?

```hint
backup.sh is two lines: psql -X -q -f five.sql makes the table, pg_dump -t books -f books-backup.sql writes it out.
```
```hint
The restore is psql reading the dump, in the new database: -d restored says which one. A count of 5 is the proof.
```

## check
```check
run: dojo db >/dev/null && dojo run bash -c 'dropdb --if-exists restored && createdb restored && psql -X -q -d restored -f books-backup.sql >/dev/null && psql -X -At -d restored -c "SELECT count(*) FROM books"' 2>/dev/null
in: sql
expect: 5
```

## answer
five.sql makes the five books, backup.sh loads them and dumps the table; the check puts the dump into a new database and counts the books there.

```file five.sql
DROP TABLE IF EXISTS books;
CREATE TABLE books (id int PRIMARY KEY, title text NOT NULL, year int);
INSERT INTO books VALUES
  (1, 'Musashi', 1935), (2, 'Kokoro', 1914), (3, 'Botchan', 1906),
  (4, 'I Am a Cat', 1905), (5, 'Rashomon', 1915);
```
```file backup.sh
psql -X -q -f five.sql
pg_dump -t books -f books-backup.sql
```
```do
dojo run bash backup.sh
```

## behind
pg_dump reads inside one transaction that sees the database as it was when the dump began. So a backup is never half old and half new, and others can still write. The primary key is added after the rows are in: building it once is faster than checking every row as it comes. pg_dump -Fc writes a compressed file instead, read back by pg_restore; the plain SQL file is one you can read in nvim. The database lives in the box, and dojo reset empties it. A dump in ~/dojo stays.

```picture
<svg viewBox="0 0 440 80" role="img" aria-label="pg_dump writes the table to a file; psql reads it into a new database">
<g data-step="1"><rect class="line" x="8" y="24" width="96" height="32" rx="2"/><text class="ink" x="56" y="45" text-anchor="middle">dojo</text></g>
<g data-step="2"><rect class="mark" x="140" y="24" width="140" height="32" rx="2"/><text class="mark" x="210" y="45" text-anchor="middle">books-backup.sql</text></g>
<g data-step="3"><rect class="line" x="316" y="24" width="116" height="32" rx="2"/><text class="ink" x="374" y="45" text-anchor="middle">restored</text></g>
<g data-step="4"><text class="ink" x="122" y="74" text-anchor="middle">pg_dump</text><text class="ink" x="298" y="74" text-anchor="middle">psql -f</text></g>
</svg>
```

Peek at the head of a dump: the SET lines come before any table.

```peek
dojo run bash -c "psql -qc 'CREATE TABLE peek (n int)' && pg_dump -t peek | grep -m 5 '^SET'; psql -qc 'DROP TABLE peek'"
```

## mistakes
- relation "books" already exists, duplicate key value, multiple primary keys for table "books" are not allowed: three errors, one cause. The dump went into a database that still has the table. Restore into a new one, or dump with --clean --if-exists so the file drops the table first.
- A row reading set_config while restoring: that is one of the dump's own SET lines, not an error. psql -q does not hide it; >/dev/null does.
- pg_dump: error: no matching tables were found: the name after -t is not a table in this database. Look with psql -c '\dt'.

## quiz
```quiz
q: Which program writes a table out as a file of SQL?
a: pg_dump
q: Which program makes a new, empty database?
a: createdb
q: Which short psql option chooses the database to talk to?
a: -d
```

## next
Next: psycopg, which talks to PostgreSQL from Python, with the values kept apart from the SQL.

## checked
- PostgreSQL documentation, pg_dump, 18: https://www.postgresql.org/docs/18/app-pgdump.html
- PostgreSQL documentation, SQL dump and restore, 18: https://www.postgresql.org/docs/18/backup-dump.html
- PostgreSQL documentation, createdb, 18: https://www.postgresql.org/docs/18/app-createdb.html
- PostgreSQL documentation, dropdb, 18: https://www.postgresql.org/docs/18/app-dropdb.html
- PostgreSQL documentation, pg_restore, 18: https://www.postgresql.org/docs/18/app-pgrestore.html
- PostgreSQL documentation, populating a database, 18: https://www.postgresql.org/docs/18/populate.html
- PostgreSQL documentation, psql meta-commands (\!), 18: https://www.postgresql.org/docs/18/app-psql.html

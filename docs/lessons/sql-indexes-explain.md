---
id: sql-indexes-explain
title: An index, and EXPLAIN showing the plan
part: 2
minutes: 25
needs: [sql-group-by]
standard: 2
software: postgresql 18
---
## remember
```quiz
q: Which clause keeps or drops whole groups after counting?
a: HAVING
```

## example
A table of 100000 readings, asked for one row: first without an index, then with one.

```sql
CREATE TABLE readings (id int, temp int);
INSERT INTO readings SELECT n, n % 40 FROM generate_series(1, 100000) n;
ANALYZE readings;
EXPLAIN (COSTS OFF) SELECT temp FROM readings WHERE id = 500;
CREATE INDEX readings_id ON readings (id);
EXPLAIN (COSTS OFF) SELECT temp FROM readings WHERE id = 500;
```
```output
      QUERY PLAN
----------------------
 Seq Scan on readings
   Filter: (id = 500)
(2 rows)

                QUERY PLAN
------------------------------------------
 Index Scan using readings_id on readings
   Index Cond: (id = 500)
(2 rows)
```

## idea
generate_series(1, 100000) makes the numbers 1 to 100000, one row each; n % 40 is the remainder after dividing by 40. EXPLAIN shows the plan: how the database will find the rows, without running the query. A Seq Scan reads every row and keeps the ones that pass the Filter. An index is a sorted list of one column's values, each pointing at its row. An Index Scan looks the value up and reads only that row.

```term database index
CREATE INDEX name ON table (column): a sorted lookup for that column
```
```term EXPLAIN
EXPLAIN query: the plan; EXPLAIN ANALYZE query: runs it and adds real rows and times
```

ANALYZE looks over the table's rows, a sample of them when there are many, so the planner guesses well how many rows a condition keeps. COSTS OFF hides the planner's cost guesses, so the plan is short. A PRIMARY KEY and a UNIQUE column get an index of their own: you only make the others.

## exercise
Warm-up: Press [[Super+Return]]. Type dojo db and press [[Enter]], then dojo and [[Enter]], then psql and [[Enter]]. Copy the example's first three lines. Type EXPLAIN ANALYZE SELECT temp FROM readings WHERE id = 500; and press [[Enter]], and read the Execution Time and the Rows Removed by Filter. Copy the example's CREATE INDEX line, then run the same EXPLAIN ANALYZE again. Predict first: how many times faster? Type DROP TABLE readings; and [[Enter]], \q and [[Enter]], then exit and [[Enter]].

Real: Type cd ~/dojo/sql and press [[Enter]]. Type nvim find.sql and press [[Enter]], then i. Start with DROP TABLE IF EXISTS readings; and copy the example's CREATE TABLE, INSERT and ANALYZE. Make an index named readings_id on id, then write EXPLAIN (COSTS OFF) for the query that asks for the temp of id 500. Press [[Esc]], type :wq and press [[Enter]]. Type dojo run psql -f find.sql and press [[Enter]].

Stretch: Predict, then try. Ask EXPLAIN about WHERE id > 50 instead. Does the database still use the index, when nearly every row matches? Then put id = 500 back.

```hint
The index comes after the rows are in: CREATE INDEX readings_id ON readings (id); then the EXPLAIN.
```
```hint
EXPLAIN (COSTS OFF) SELECT temp FROM readings WHERE id = 500; the plan's first line says Index Scan using readings_id.

For id > 50 the plan is a Seq Scan again.
```

## check
```check
run: dojo db >/dev/null && dojo run psql -X -q -At -f find.sql 2>/dev/null
in: sql
expect: Index Scan using readings_id on readings
expect:   Index Cond: (id = 500)
```

## answer
The file makes the readings, lets ANALYZE look them over, adds an index on id, and shows that the lookup uses it.

```file find.sql
DROP TABLE IF EXISTS readings;
CREATE TABLE readings (id int, temp int);
INSERT INTO readings SELECT n, n % 40 FROM generate_series(1, 100000) n;
ANALYZE readings;
CREATE INDEX readings_id ON readings (id);
EXPLAIN (COSTS OFF) SELECT temp FROM readings WHERE id = 500;
```
```do
dojo run psql -X -q -f find.sql
```

## behind
Without the index, EXPLAIN ANALYZE says Rows Removed by Filter: 99999: all 443 pages of the table are read to keep one row. With it, about three pages are read, and the Execution Time drops from a few milliseconds to a few hundredths of one, or less. An index is not free: every INSERT and UPDATE must change it too, and it takes room on disk. When most rows match, as in WHERE id > 50, the planner reads the whole table instead. One pass through it is cheaper than a lookup for each row.

```term disk page
8 kB: the piece of a table or an index PostgreSQL reads at once
```

```picture
<svg viewBox="0 0 440 96" role="img" aria-label="a seq scan reads every row; an index scan goes straight to one">
<g data-step="1"><rect class="line" x="8" y="12" width="200" height="20" rx="2"/><text class="ink" x="108" y="27" text-anchor="middle">Seq Scan: every row</text></g>
<g data-step="2"><rect class="mark" x="232" y="12" width="200" height="20" rx="2"/><text class="mark" x="332" y="27" text-anchor="middle">Index Scan: one lookup</text></g>
<g data-step="3"><text class="ink" x="108" y="56" text-anchor="middle">443 pages read</text><text class="ink" x="332" y="56" text-anchor="middle">3 pages read</text></g>
<g data-step="4"><text class="ink" x="220" y="86" text-anchor="middle">the plan picks whichever reads less</text></g>
</svg>
```

Peek at the index a primary key makes by itself. Index Only Scan: the index alone has the answer.

```peek
dojo run psql -c "CREATE TEMP TABLE t (id int PRIMARY KEY); EXPLAIN (COSTS OFF) SELECT * FROM t WHERE id = 1"
```

## mistakes
- WHERE id + 0 = 500: the index is on id, not on id + 0, so the plan is a Seq Scan again. Keep the column bare.
- A Seq Scan on a table of five rows is right, not a bug: the whole table is one page.
- EXPLAIN ANALYZE on an UPDATE or DELETE really changes the rows: it runs the query.

## quiz
```quiz
q: Which word shows the plan without running the query?
a: EXPLAIN
q: Which plan reads every row of the table?
a: Seq Scan
q: Which statement makes a sorted lookup for one column?
a: CREATE INDEX
```

## next
Next: BEGIN, COMMIT and ROLLBACK, so a change of several steps happens all at once or not at all.

## checked
- PostgreSQL documentation, indexes, 18: https://www.postgresql.org/docs/18/indexes-intro.html
- PostgreSQL documentation, using EXPLAIN, 18: https://www.postgresql.org/docs/18/using-explain.html
- PostgreSQL documentation, EXPLAIN, 18: https://www.postgresql.org/docs/18/sql-explain.html
- PostgreSQL documentation, CREATE INDEX, 18: https://www.postgresql.org/docs/18/sql-createindex.html
- PostgreSQL documentation, ANALYZE, 18: https://www.postgresql.org/docs/18/sql-analyze.html
- PostgreSQL documentation, database page layout, 18: https://www.postgresql.org/docs/18/storage-page-layout.html
- PostgreSQL documentation, generate_series, 18: https://www.postgresql.org/docs/18/functions-srf.html

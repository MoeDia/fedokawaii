---
id: sql-transactions
title: BEGIN, COMMIT, ROLLBACK: all or nothing
part: 2
minutes: 25
needs: [sql-indexes-explain]
standard: 2
software: postgresql 18
---
## remember
```quiz
q: Which word shows the plan without running the query?
a: EXPLAIN
```

## example
Delete every row inside a transaction, look, then take it back:

```sql
CREATE TABLE wallets (name text PRIMARY KEY, coins int CHECK (coins >= 0));
INSERT INTO wallets VALUES ('Aiko', 100), ('Ken', 20);
BEGIN;
DELETE FROM wallets;
SELECT count(*) FROM wallets;
ROLLBACK;
SELECT * FROM wallets ORDER BY name;
```
```output
 count
-------
     0
(1 row)

 name | coins
------+-------
 Aiko |   100
 Ken  |    20
(2 rows)
```

## idea
A transaction is a group of statements that happens all at once or not at all. BEGIN starts one. COMMIT keeps every change in it; ROLLBACK throws them all away, as if none had run. Until COMMIT, the changes are seen only inside the transaction: another psql still sees the old rows.

```term transaction
a group of statements that happens all at once or not at all
```
```term BEGIN
BEGIN: start a transaction; its changes wait for COMMIT
```
```term COMMIT
COMMIT: keep every change since BEGIN, for everyone to see
```
```term ROLLBACK
ROLLBACK: forget every change since BEGIN
```

Without BEGIN, each statement is a transaction of its own and is kept as soon as it ends. Inside one, an ERROR spoils the rest: every statement after it is refused with current transaction is aborted, and COMMIT then does a ROLLBACK. That is the point: moving coins from Aiko to Ken is two UPDATEs, and either both happen or neither does.

## exercise
Warm-up: Press [[Super+Return]]. Type dojo db and press [[Enter]], then dojo and [[Enter]], then psql and [[Enter]]. Copy the example's CREATE TABLE and INSERT. Type BEGIN; and [[Enter]], then SELECT 1/0; and [[Enter]], then SELECT 1; and [[Enter]]. Predict first: what does the SELECT 1 say? Watch the prompt: * is inside a transaction, ! is one that failed. Type COMMIT; and [[Enter]], and read what psql answers. Type DROP TABLE wallets; and [[Enter]], \q and [[Enter]], then exit and [[Enter]].

Real: Type cd ~/dojo/sql and press [[Enter]]. Type nvim transfer.sql and press [[Enter]], then i. Start with DROP TABLE IF EXISTS wallets; and copy the example's CREATE TABLE and INSERT. Write a transaction that moves 30 coins from Aiko to Ken and is kept. Then write a second one that moves 500 coins, adding to Ken first. Aiko has too few, so her UPDATE breaks the CHECK. End it with COMMIT: psql answers ROLLBACK. Last, write SELECT * FROM wallets ORDER BY name; to see both. Press [[Esc]], type :wq and press [[Enter]]. Type dojo run psql -f transfer.sql and press [[Enter]].

Stretch: Predict, then try. Take BEGIN and COMMIT away from the second move. How many coins does Ken have now? Put both back. Then explain it back: type nvim ~/notes/explain-sql-transactions.md and press [[Enter]], then i. In a few sentences of your own: why must the two UPDATEs be one transaction? Save with [[Esc]] and :wq, then read the second hint.

```hint
Each move is BEGIN; an UPDATE that takes from Aiko, an UPDATE that gives to Ken, COMMIT; UPDATE wallets SET coins = coins - 30 WHERE name = 'Aiko';
```
```hint
After the first move Aiko has 70 and Ken 50. The second move fails at Aiko's UPDATE, its COMMIT becomes a ROLLBACK, and Ken's 500 are taken back: still 70 and 50. Without BEGIN and COMMIT, Ken has 550.

Your words, the checklist: (1) a move is two changes, one takes and one gives; (2) if only one happens, coins are lost or made from nothing; (3) COMMIT keeps both, ROLLBACK neither; (4) an error inside, or a power cut before COMMIT, keeps neither; (5) until COMMIT nobody else sees the half-done move.
```

## check
```check
run: dojo db >/dev/null && dojo run psql -X -At -f transfer.sql 2>/dev/null | tail -n 3
in: sql
expect: ROLLBACK
expect: Aiko|70
expect: Ken|50
```

## answer
The file moves 30 coins in a kept transaction, then tries to move 500: the CHECK refuses Aiko's UPDATE, and the whole second move is undone.

```file transfer.sql
DROP TABLE IF EXISTS wallets;
CREATE TABLE wallets (name text PRIMARY KEY, coins int CHECK (coins >= 0));
INSERT INTO wallets VALUES ('Aiko', 100), ('Ken', 20);
BEGIN;
UPDATE wallets SET coins = coins - 30 WHERE name = 'Aiko';
UPDATE wallets SET coins = coins + 30 WHERE name = 'Ken';
COMMIT;
BEGIN;
UPDATE wallets SET coins = coins + 500 WHERE name = 'Ken';
UPDATE wallets SET coins = coins - 500 WHERE name = 'Aiko';
COMMIT;
SELECT * FROM wallets ORDER BY name;
```
```do
dojo run psql -X -q -f transfer.sql
```

## behind
A COMMIT is safe on disk before it returns: the change is written to the write-ahead log first. A power cut just after COMMIT keeps it all; one just before keeps none of it. Without BEGIN, the second move would keep Ken's +500 even though Aiko's -500 failed: coins made from nothing. Two psql windows show the rest: rows changed inside an open transaction are not seen by the other window until COMMIT.

```term write-ahead log
the file where PostgreSQL writes each change first, before it changes the table itself
```

```picture
<svg viewBox="0 0 440 80" role="img" aria-label="BEGIN, then changes, then COMMIT keeps them or ROLLBACK forgets them">
<g data-step="1"><rect class="line" x="8" y="24" width="96" height="32" rx="2"/><text class="ink" x="56" y="45" text-anchor="middle">BEGIN</text></g>
<g data-step="2"><rect class="line" x="140" y="24" width="140" height="32" rx="2"/><text class="ink" x="210" y="45" text-anchor="middle">UPDATE, UPDATE</text></g>
<g data-step="3"><rect class="mark" x="316" y="8" width="116" height="28" rx="2"/><text class="mark" x="374" y="27" text-anchor="middle">COMMIT</text><rect class="line" x="316" y="44" width="116" height="28" rx="2"/><text class="ink" x="374" y="63" text-anchor="middle">ROLLBACK</text></g>
</svg>
```

Peek at a COMMIT after an error: psql says what really happened.

```peek
dojo run psql -c "BEGIN" -c "SELECT 1/0" -c "COMMIT"
```

## mistakes
- current transaction is aborted, commands ignored until end of transaction block: an earlier statement failed. Type ROLLBACK; and start again.
- A BEGIN with no COMMIT: when psql ends, the open transaction is rolled back and the changes are gone.
- psql -c "UPDATE a; UPDATE b" runs the whole string as one transaction: one error and none of it is kept.

## quiz
```quiz
q: Which statement keeps every change since BEGIN?
a: COMMIT
q: Which statement throws away every change since BEGIN?
a: ROLLBACK
q: Which word does psql answer to COMMIT when a statement in the transaction failed?
a: ROLLBACK
```

## next
Next: pg_dump, which writes the whole table to a file, and psql, which puts it back.

## checked
- PostgreSQL documentation, transactions (tutorial), 18: https://www.postgresql.org/docs/18/tutorial-transactions.html
- PostgreSQL documentation, BEGIN, 18: https://www.postgresql.org/docs/18/sql-begin.html
- PostgreSQL documentation, COMMIT, 18: https://www.postgresql.org/docs/18/sql-commit.html
- PostgreSQL documentation, ROLLBACK, 18: https://www.postgresql.org/docs/18/sql-rollback.html
- PostgreSQL documentation, write-ahead logging, 18: https://www.postgresql.org/docs/18/wal-intro.html
- PostgreSQL documentation, psql -c, 18: https://www.postgresql.org/docs/18/app-psql.html

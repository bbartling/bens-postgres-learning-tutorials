# Day 10 — Delete rows on purpose

**Module 2 of 12 · Basic SQL**  
**Time:** about 40 minutes

[Course home](../README.md) · [← Day 9](../day009/README.md) · [Day 11 →](../day011/README.md)

## Plain English

`DELETE` removes rows. Without a `WHERE` clause it removes every row in the table. PostgreSQL will not ask "are you sure?"

The safe pattern is the one you already use in Excel when you filter first and then delete the visible rows: write the `WHERE`, look at the `SELECT` that uses the same `WHERE`, and only then delete. `RETURNING` shows what was removed.

The scratch table below has two throwaway rows and one keeper. The delete uses `LIKE 'TEMP.%'`, which is the SQL form of "starts with TEMP."

The campus telemetry is not touched.

## Step by step in pgAdmin

1. Open pgAdmin 4 and connect to the local server.
2. Right-click the database `hvac_learning` and choose **Query Tool**.
3. Paste the script below, or use **File, Open** on `lesson.sql` in this folder.
4. Press **F5**.
5. Read the result grids from top to bottom. A grid whose only column is `section` is a heading for the next grid.

## SQL

The script is [`lesson.sql`](lesson.sql). It is copied here so you can read it without leaving this page.

```sql
SET client_min_messages TO WARNING;

CREATE SCHEMA IF NOT EXISTS lab;

DROP TABLE IF EXISTS lab.point_notes;

CREATE TABLE lab.point_notes (
    point_id TEXT PRIMARY KEY,
    note TEXT NOT NULL
);

INSERT INTO lab.point_notes (point_id, note)
VALUES
    ('AHU-1.SAT', 'keep'),
    ('TEMP.1', 'delete me'),
    ('TEMP.2', 'delete me too');

SELECT '1. Rows that match the delete filter, before the delete' AS section;

SELECT point_id, note
FROM lab.point_notes
WHERE point_id LIKE 'TEMP.%'
ORDER BY point_id;

SELECT '2. Delete, and show the receipt' AS section;

DELETE FROM lab.point_notes
WHERE point_id LIKE 'TEMP.%'
RETURNING point_id, note;

SELECT '3. What remains' AS section;

SELECT point_id, note
FROM lab.point_notes
ORDER BY point_id;
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section                         
---------------------------------------------------------
 1. Rows that match the delete filter, before the delete
(1 row)

 point_id |     note      
----------+---------------
 TEMP.1   | delete me
 TEMP.2   | delete me too
(2 rows)

             section             
---------------------------------
 2. Delete, and show the receipt
(1 row)

 point_id |     note      
----------+---------------
 TEMP.1   | delete me
 TEMP.2   | delete me too
(2 rows)

     section     
-----------------
 3. What remains
(1 row)

 point_id  | note 
-----------+------
 AHU-1.SAT | keep
(1 row)
```

## Exercise

Build a three-row scratch table, delete every row inside a transaction, look at the count, then `ROLLBACK` and look at the count again. The second count should be 3. This is the drill for "I forgot the WHERE."

## Answer key

<details>
<summary>Answer key</summary>

Inside the transaction the table is empty. After `ROLLBACK` the three rows are back. A `COMMIT` in that spot would have left you with an empty table and no undo.

```sql
SET client_min_messages TO WARNING;

CREATE SCHEMA IF NOT EXISTS lab;

DROP TABLE IF EXISTS lab.delete_drill;

CREATE TABLE lab.delete_drill (
    point_id TEXT PRIMARY KEY
);

INSERT INTO lab.delete_drill (point_id)
VALUES ('AHU-1.SAT'), ('AHU-2.SAT'), ('AHU-3.SAT');

BEGIN;

DELETE FROM lab.delete_drill;

SELECT count(*) AS rows_if_you_forget_where FROM lab.delete_drill;

ROLLBACK;

SELECT count(*) AS rows_after_rollback FROM lab.delete_drill;
```

```text
rows_if_you_forget_where 
--------------------------
                        0
(1 row)

 rows_after_rollback 
---------------------
                   3
(1 row)
```

</details>

[Course home](../README.md) · [← Day 9](../day009/README.md) · [Day 11 →](../day011/README.md)

# Day 9 — Insert and update rows

**Module 2 of 12 · Basic SQL**  
**Time:** about 45 minutes

[Course home](../README.md) · [← Day 8](../day008/README.md) · [Day 10 →](../day010/README.md)

## Plain English

`INSERT` adds rows. `UPDATE` edits them. `RETURNING` is the receipt: PostgreSQL sends back the rows it just changed, so you do not have to run a second query to see what happened.

Do this on a scratch table. Updating `hvac.points` to "try something" is how a shared trend database gets a nickname in the description column that nobody can explain in July.

`BEGIN` and `ROLLBACK` are undo for a group of edits. `ROLLBACK` throws the edits away. `COMMIT` keeps them. pgAdmin runs the whole script in one go when you press F5, so the `BEGIN` and `ROLLBACK` below belong to the same run. There is no Ctrl+Z after a committed update.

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

SELECT '1. Insert, and show the row that landed' AS section;

INSERT INTO lab.point_notes (point_id, note)
VALUES ('AHU-1.SAT', 'Supply air temperature')
RETURNING point_id, note;

SELECT '2. Update the note' AS section;

UPDATE lab.point_notes
SET note = 'Supply air temperature, degrees F'
WHERE point_id = 'AHU-1.SAT'
RETURNING point_id, note;

SELECT '3. An insert that is thrown away' AS section;

BEGIN;

INSERT INTO lab.point_notes (point_id, note)
VALUES ('TEST.POINT', 'this should disappear');

ROLLBACK;

SELECT count(*) AS leftover_test_rows
FROM lab.point_notes
WHERE point_id = 'TEST.POINT';
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section                 
-----------------------------------------
 1. Insert, and show the row that landed
(1 row)

 point_id  |          note          
-----------+------------------------
 AHU-1.SAT | Supply air temperature
(1 row)

      section       
--------------------
 2. Update the note
(1 row)

 point_id  |               note                
-----------+-----------------------------------
 AHU-1.SAT | Supply air temperature, degrees F
(1 row)

             section              
----------------------------------
 3. An insert that is thrown away
(1 row)

 leftover_test_rows 
--------------------
                  0
(1 row)
```

## Exercise

On a scratch table `lab.answer_notes`, insert `AHU-2.SAT` with the note `check me`, update that note to `checked`, and return the updated row. The answer script creates the table itself.

## Answer key

<details>
<summary>Answer key</summary>

The receipt from `RETURNING` is the updated note, not the original one.

```sql
SET client_min_messages TO WARNING;

CREATE SCHEMA IF NOT EXISTS lab;

DROP TABLE IF EXISTS lab.answer_notes;

CREATE TABLE lab.answer_notes (
    point_id TEXT PRIMARY KEY,
    note TEXT NOT NULL
);

INSERT INTO lab.answer_notes (point_id, note)
VALUES ('AHU-2.SAT', 'check me');

UPDATE lab.answer_notes
SET note = 'checked'
WHERE point_id = 'AHU-2.SAT'
RETURNING point_id, note;
```

```text
point_id  |  note   
-----------+---------
 AHU-2.SAT | checked
(1 row)
```

</details>

[Course home](../README.md) · [← Day 8](../day008/README.md) · [Day 10 →](../day010/README.md)

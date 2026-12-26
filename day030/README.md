# Day 30 — Procedures, a saved sequence of steps

**Module 6 of 12 · Database programming**  
**Time:** about 45 minutes

[Course home](../README.md) · [← Day 29](../day029/README.md) · [Day 31 →](../day031/README.md)

## Plain English

A function returns a value. A procedure performs steps. Refresh a snapshot, then write a line that says you did it. That is a procedure. You call it with `CALL`, not with `SELECT`.

The procedure below refreshes a one-column daily outdoor-air snapshot and writes a note into `lab.refresh_log`. The note is the evidence that the call happened. The row count of the snapshot is the evidence that the refresh had something to store.

This is the shape of a nightly job, without the scheduler. The database can hold the steps. Something else, later, can call them on a clock. Do not put the schedule inside the procedure. A procedure that decides it is midnight will surprise you the day the server clock is wrong.

Re-running the script deletes the practice note first, so the grid stays one row.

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

DROP TABLE IF EXISTS lab.refresh_log;
DROP MATERIALIZED VIEW IF EXISTS lab.mv_oat_daily;

CREATE TABLE lab.refresh_log (
    note TEXT NOT NULL
);

CREATE MATERIALIZED VIEW lab.mv_oat_daily AS
SELECT ts::date AS day,
       round(avg(value), 2) AS mean_oat
FROM hvac.telemetry
WHERE point_id = 'SITE.OAT'
GROUP BY ts::date;

CREATE OR REPLACE PROCEDURE lab.refresh_oat(note TEXT)
LANGUAGE plpgsql
AS $$
BEGIN
    REFRESH MATERIALIZED VIEW lab.mv_oat_daily;
    DELETE FROM lab.refresh_log;
    INSERT INTO lab.refresh_log (note) VALUES (note);
END;
$$;

CALL lab.refresh_oat('day 30 practice');

SELECT '1. The note the procedure wrote' AS section;

SELECT note FROM lab.refresh_log;

SELECT '2. The snapshot it refreshed' AS section;

SELECT count(*) AS days,
       min(day) AS first_day,
       max(day) AS last_day
FROM lab.mv_oat_daily;
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section             
---------------------------------
 1. The note the procedure wrote
(1 row)

      note       
-----------------
 day 30 practice
(1 row)

           section            
------------------------------
 2. The snapshot it refreshed
(1 row)

 days | first_day  |  last_day  
------+------------+------------
   21 | 2024-01-08 | 2024-01-28
(1 row)
```

## Exercise

Call `lab.refresh_oat` with the note `exercise` and select that note back. The answer script creates the procedure if this session does not already have it.

## Answer key

<details>
<summary>Answer key</summary>

The procedure replaces the log each time it runs, so the only note left is the one you just passed in.

```sql
SET client_min_messages TO WARNING;

CREATE SCHEMA IF NOT EXISTS lab;

DROP TABLE IF EXISTS lab.refresh_log;
DROP MATERIALIZED VIEW IF EXISTS lab.mv_oat_daily;

CREATE TABLE lab.refresh_log (
    note TEXT NOT NULL
);

CREATE MATERIALIZED VIEW lab.mv_oat_daily AS
SELECT ts::date AS day, round(avg(value), 2) AS mean_oat
FROM hvac.telemetry
WHERE point_id = 'SITE.OAT'
GROUP BY ts::date;

CREATE OR REPLACE PROCEDURE lab.refresh_oat(note TEXT)
LANGUAGE plpgsql
AS $$
BEGIN
    REFRESH MATERIALIZED VIEW lab.mv_oat_daily;
    DELETE FROM lab.refresh_log;
    INSERT INTO lab.refresh_log (note) VALUES (note);
END;
$$;

CALL lab.refresh_oat('exercise');

SELECT note FROM lab.refresh_log;
```

```text
note   
----------
 exercise
(1 row)
```

</details>

[Course home](../README.md) · [← Day 29](../day029/README.md) · [Day 31 →](../day031/README.md)

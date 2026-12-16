# Day 31 — Indexes, a table of contents

**Module 7 of 12 · Performance engineering**  
**Time:** about 50 minutes

[Course home](../README.md) · [← Day 30](../day030/README.md) · [Day 32 →](../day032/README.md)

## Plain English

An index is a table of contents. It does not change the answers. It changes how much work PostgreSQL does to find them. The primary key on `hvac.telemetry` is already an index on `(point_id, ts)`.

To see the difference, the script copies three supply-air trends into `lab.sat_heap` with no index at all. The first plan is a sequential scan: read the copy from top to bottom and throw away rows that do not match. The second plan, after an index on `(point_id, ts)`, uses that index.

Read the cost numbers as a comparison, not as milliseconds. On this copy the sequential scan is estimated around 169 and the bitmap index scan around 61. Your costs will not match digit for digit. The node names should: `Seq Scan` first, then `Bitmap Index Scan`.

On a tiny table the sequential scan can still win. PostgreSQL is allowed to ignore an index. That is not a broken index. It is the planner deciding the table of contents is more work than just reading the chapter.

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

DROP TABLE IF EXISTS lab.sat_heap;

CREATE TABLE lab.sat_heap AS
SELECT ts, point_id, value
FROM hvac.telemetry
WHERE point_id IN ('AHU-1.SAT', 'AHU-2.SAT', 'AHU-3.SAT');

ANALYZE lab.sat_heap;

SELECT '1. Plan with no index' AS section;

EXPLAIN
SELECT *
FROM lab.sat_heap
WHERE point_id = 'AHU-2.SAT'
  AND ts >= TIMESTAMP '2024-01-18'
  AND ts < TIMESTAMP '2024-01-19';

CREATE INDEX sat_heap_point_ts ON lab.sat_heap (point_id, ts);

ANALYZE lab.sat_heap;

SELECT '2. Plan after the index' AS section;

EXPLAIN
SELECT *
FROM lab.sat_heap
WHERE point_id = 'AHU-2.SAT'
  AND ts >= TIMESTAMP '2024-01-18'
  AND ts < TIMESTAMP '2024-01-19';
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section        
-----------------------
 1. Plan with no index
(1 row)

                                                                               QUERY PLAN                                                                                
-------------------------------------------------------------------------------------------------------------------------------------------------------------------------
 Seq Scan on sat_heap  (cost=0.00..169.42 rows=97 width=24)
   Filter: ((ts >= '2024-01-18 00:00:00'::timestamp without time zone) AND (ts < '2024-01-19 00:00:00'::timestamp without time zone) AND (point_id = 'AHU-2.SAT'::text))
(2 rows)

         section         
-------------------------
 2. Plan after the index
(1 row)

                                                                                    QUERY PLAN                                                                                     
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
 Bitmap Heap Scan on sat_heap  (cost=2.62..60.68 rows=97 width=24)
   Recheck Cond: ((point_id = 'AHU-2.SAT'::text) AND (ts >= '2024-01-18 00:00:00'::timestamp without time zone) AND (ts < '2024-01-19 00:00:00'::timestamp without time zone))
   ->  Bitmap Index Scan on sat_heap_point_ts  (cost=0.00..2.60 rows=97 width=0)
         Index Cond: ((point_id = 'AHU-2.SAT'::text) AND (ts >= '2024-01-18 00:00:00'::timestamp without time zone) AND (ts < '2024-01-19 00:00:00'::timestamp without time zone))
(4 rows)
```

## Exercise

List the indexes on `hvac.telemetry`. The primary key is an index. You should see `telemetry_pkey` and nothing you created in `lab`.

## Answer key

<details>
<summary>Answer key</summary>

One index, the primary key. Day 31's extra index lives on `lab.sat_heap`, not on the campus table.

```sql
SET client_min_messages TO WARNING;

SELECT indexname
FROM pg_indexes
WHERE schemaname = 'hvac'
  AND tablename = 'telemetry'
ORDER BY indexname;
```

```text
indexname    
----------------
 telemetry_pkey
(1 row)
```

</details>

[Course home](../README.md) · [← Day 30](../day030/README.md) · [Day 32 →](../day032/README.md)

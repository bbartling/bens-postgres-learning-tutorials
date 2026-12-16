# Day 32 — Read a query plan

**Module 7 of 12 · Performance engineering**  
**Time:** about 45 minutes

[Course home](../README.md) · [← Day 31](../day031/README.md) · [Day 33 →](../day033/README.md)

## Plain English

`EXPLAIN` prints the plan. It does not run the query. `EXPLAIN ANALYZE` runs the query and adds actual times. Actual times move around from run to run, so this lesson uses `EXPLAIN` and talks about the stable part: the nodes.

Read a plan from the inside out. The indented node is done first. In the index plan, the bitmap index scan finds the matching locations, and the bitmap heap scan fetches those rows from the table.

`cost` is the planner's unit, not milliseconds. The first number is startup cost, the cost before the first row. The second is total cost. `rows` is the planner's estimate. After `ANALYZE` on the table, the estimate for this query is close to the 96 samples in a day.

A sequential scan of a selective query is the pattern to notice. If you asked for one point and one day and the plan reads the whole table, an index on `(point_id, ts)` is the first thing to check. The campus table already has that index, because it is the primary key. The copy in `lab` does not, until the script creates it.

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

CREATE INDEX sat_heap_point_ts ON lab.sat_heap (point_id, ts);

ANALYZE lab.sat_heap;

SELECT '1. A selective query' AS section;

EXPLAIN
SELECT *
FROM lab.sat_heap
WHERE point_id = 'AHU-2.SAT'
  AND ts >= TIMESTAMP '2024-01-18'
  AND ts < TIMESTAMP '2024-01-19';

SELECT '2. A query that matches almost every row' AS section;

EXPLAIN
SELECT count(*)
FROM lab.sat_heap
WHERE value IS NOT NULL;
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section        
----------------------
 1. A selective query
(1 row)

                                                                                    QUERY PLAN                                                                                     
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
 Bitmap Heap Scan on sat_heap  (cost=2.62..60.68 rows=97 width=24)
   Recheck Cond: ((point_id = 'AHU-2.SAT'::text) AND (ts >= '2024-01-18 00:00:00'::timestamp without time zone) AND (ts < '2024-01-19 00:00:00'::timestamp without time zone))
   ->  Bitmap Index Scan on sat_heap_point_ts  (cost=0.00..2.60 rows=97 width=0)
         Index Cond: ((point_id = 'AHU-2.SAT'::text) AND (ts >= '2024-01-18 00:00:00'::timestamp without time zone) AND (ts < '2024-01-19 00:00:00'::timestamp without time zone))
(4 rows)

                 section                  
------------------------------------------
 2. A query that matches almost every row
(1 row)

                            QUERY PLAN                             
-------------------------------------------------------------------
 Aggregate  (cost=139.30..139.31 rows=1 width=8)
   ->  Seq Scan on sat_heap  (cost=0.00..124.24 rows=6024 width=0)
         Filter: (value IS NOT NULL)
(3 rows)
```

## Exercise

`EXPLAIN` a primary-key lookup on the real table: one point, one timestamp, `AHU-2.SAT` at 2024-01-09 08:00. The plan should be an index scan or a bitmap index scan on `telemetry_pkey`, not a sequential scan of the whole history.

## Answer key

<details>
<summary>Answer key</summary>

The node names are the answer. Costs on your machine can differ. The condition in the plan should name `telemetry_pkey` and the point id.

```sql
SET client_min_messages TO WARNING;

EXPLAIN
SELECT value
FROM hvac.telemetry
WHERE point_id = 'AHU-2.SAT'
  AND ts = TIMESTAMP '2024-01-09 08:00:00';
```

```text
QUERY PLAN                                                  
--------------------------------------------------------------------------------------------------------------
 Index Scan using telemetry_pkey on telemetry  (cost=0.42..2.64 rows=1 width=5)
   Index Cond: ((point_id = 'AHU-2.SAT'::text) AND (ts = '2024-01-09 08:00:00'::timestamp without time zone))
(2 rows)
```

</details>

[Course home](../README.md) · [← Day 31](../day031/README.md) · [Day 33 →](../day033/README.md)

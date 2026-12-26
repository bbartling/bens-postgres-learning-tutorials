# Day 33 — Indexes that match the question

**Module 7 of 12 · Performance engineering**  
**Time:** about 50 minutes

[Course home](../README.md) · [← Day 32](../day032/README.md) · [Day 34 →](../day034/README.md)

## Plain English

An index helps when the query matches the index. A general index on `(point_id, ts)` answers "this point, this time range." It is the right default for trends.

A partial index indexes only the rows that match a `WHERE`. It stays small because it ignores the boring rows. The one below keeps AHU-1 supply-air samples hotter than 65 F. A query can use it only when the query's `WHERE` implies that same condition. Ask for a different point, and PostgreSQL cannot use this index. That is the trade.

An expression index indexes a calculated value, such as `date_trunc('day', ts)`. It is used when the query repeats that exact expression. `ts::date` is not the same expression, even though a person reads them as the same day. Copy the expression from the index into the query, or index the expression you actually write.

This lesson puts both indexes on the scratch copy, then asks `pg_indexes` to list them. The plan for the hot-deck question should mention `sat_hot`.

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

CREATE INDEX sat_hot ON lab.sat_heap (ts)
WHERE point_id = 'AHU-1.SAT' AND value > 65;

CREATE INDEX sat_by_day ON lab.sat_heap (date_trunc('day', ts));

ANALYZE lab.sat_heap;

SELECT '1. Indexes on the scratch copy' AS section;

SELECT indexname, indexdef
FROM pg_indexes
WHERE schemaname = 'lab'
  AND tablename = 'sat_heap'
ORDER BY indexname;

SELECT '2. Plan for the hot AHU-1 samples on 18 January' AS section;

EXPLAIN
SELECT ts, value
FROM lab.sat_heap
WHERE point_id = 'AHU-1.SAT'
  AND value > 65
  AND ts >= TIMESTAMP '2024-01-18'
  AND ts < TIMESTAMP '2024-01-19';
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section             
--------------------------------
 1. Indexes on the scratch copy
(1 row)

 indexname  |                                                         indexdef                                                         
------------+--------------------------------------------------------------------------------------------------------------------------
 sat_by_day | CREATE INDEX sat_by_day ON lab.sat_heap USING btree (date_trunc('day'::text, ts))
 sat_hot    | CREATE INDEX sat_hot ON lab.sat_heap USING btree (ts) WHERE ((point_id = 'AHU-1.SAT'::text) AND (value > (65)::numeric))
(2 rows)

                     section                     
-------------------------------------------------
 2. Plan for the hot AHU-1 samples on 18 January
(1 row)

                                                                QUERY PLAN                                                                
------------------------------------------------------------------------------------------------------------------------------------------
 Index Scan using sat_hot on sat_heap  (cost=0.28..3.74 rows=63 width=14)
   Index Cond: ((ts >= '2024-01-18 00:00:00'::timestamp without time zone) AND (ts < '2024-01-19 00:00:00'::timestamp without time zone))
(2 rows)
```

## Exercise

How many rows would the partial index be allowed to hold? Count `lab.sat_heap` rows with `point_id = 'AHU-1.SAT'` and `value > 65`. If you have not built the scratch table, count the same filter on `hvac.telemetry` instead. The answer uses the campus table so it stands alone.

## Answer key

<details>
<summary>Answer key</summary>

Those are the hot supply-air samples from the planted fault, both days, while the fan was holding the deck near 67.5 F. A normal 55 F sample is not in this count.

```sql
SET client_min_messages TO WARNING;

SELECT count(*) AS hot_samples
FROM hvac.telemetry
WHERE point_id = 'AHU-1.SAT'
  AND value > 65;
```

```text
hot_samples 
-------------
        1360
(1 row)
```

</details>

[Course home](../README.md) · [← Day 32](../day032/README.md) · [Day 34 →](../day034/README.md)

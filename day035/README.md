# Day 35 — Compare two plans

**Module 7 of 12 · Performance engineering**  
**Time:** about 45 minutes

[Course home](../README.md) · [← Day 34](../day034/README.md) · [Day 36 →](../day036/README.md)

## Plain English

A fair comparison changes one thing. Same data, same question, and then either an index or no index. Comparing a cold cache on your laptop to a warm cache on a server is not a test of the index.

This lesson reports sizes, which are stable, and estimated plans, which are stable enough to talk about. `pg_relation_size` is the table heap. `pg_indexes_size` is the indexes. On a short history the indexes can be a large fraction of the table. That is normal. The index is a copy of the key columns plus pointers, and the key is most of a trend row.

`EXPLAIN (ANALYZE, BUFFERS)` is the tool you use on a real server when you need actual time and cache hits. It runs the query. Do not point it at an `UPDATE` you are not ready to keep. This course does not put `ANALYZE` timings in the answer grid, because those numbers change every run and are not the lesson.

Take the node names and the relative costs from the two plans. Take the byte sizes from the last grid.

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

SELECT '1. Plan before the index' AS section;

EXPLAIN
SELECT count(*)
FROM lab.sat_heap
WHERE point_id = 'AHU-2.SAT';

CREATE INDEX sat_heap_point_ts ON lab.sat_heap (point_id, ts);

ANALYZE lab.sat_heap;

SELECT '2. Plan after the index' AS section;

EXPLAIN
SELECT count(*)
FROM lab.sat_heap
WHERE point_id = 'AHU-2.SAT';

SELECT '3. Size of the real trend table' AS section;

SELECT pg_size_pretty(pg_relation_size('hvac.telemetry')) AS heap,
       pg_size_pretty(pg_indexes_size('hvac.telemetry')) AS indexes;
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section          
--------------------------
 1. Plan before the index
(1 row)

                            QUERY PLAN                             
-------------------------------------------------------------------
 Aggregate  (cost=144.34..144.35 rows=1 width=8)
   ->  Seq Scan on sat_heap  (cost=0.00..139.30 rows=2016 width=0)
         Filter: (point_id = 'AHU-2.SAT'::text)
(3 rows)

         section         
-------------------------
 2. Plan after the index
(1 row)

                                            QUERY PLAN                                            
--------------------------------------------------------------------------------------------------
 Aggregate  (cost=120.17..120.18 rows=1 width=8)
   ->  Index Only Scan using sat_heap_point_ts on sat_heap  (cost=0.28..115.13 rows=2016 width=0)
         Index Cond: (point_id = 'AHU-2.SAT'::text)
(3 rows)

             section             
---------------------------------
 3. Size of the real trend table
(1 row)

  heap   | indexes 
---------+---------
 7680 kB | 8392 kB
(1 row)
```

## Exercise

Repeat the size query. Which is larger on this campus, the heap or the indexes? The answer is the same two columns. Sizes can differ by a page on another build. The comparison is the point.

## Answer key

<details>
<summary>Answer key</summary>

Read the two pretty sizes. The heap holds every sample. The index holds the primary key. Neither number is a verdict about whether you need the index. Day 31 is that verdict.

```sql
SET client_min_messages TO WARNING;

SELECT pg_size_pretty(pg_relation_size('hvac.telemetry')) AS heap,
       pg_size_pretty(pg_indexes_size('hvac.telemetry')) AS indexes;
```

```text
heap   | indexes 
---------+---------
 7680 kB | 8392 kB
(1 row)
```

</details>

[Course home](../README.md) · [← Day 34](../day034/README.md) · [Day 36 →](../day036/README.md)

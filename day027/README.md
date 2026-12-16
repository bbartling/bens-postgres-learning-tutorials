# Day 27 — Materialized views, a saved result you refresh

**Module 6 of 12 · Database programming**  
**Time:** about 45 minutes

[Course home](../README.md) · [← Day 26](../day026/README.md) · [Day 28 →](../day028/README.md)

## Plain English

A materialized view stores the result. Reading it is cheap. It does not notice new rows until you `REFRESH`. That is a pasted snapshot with a button, not a live formula.

Use one when the query is heavy and the readers can live with data that is minutes or hours old. A daily mean of supply air is a good fit. A graphic that must show the current valve position is not. That one should stay a normal view, or a direct query.

`REFRESH MATERIALIZED VIEW` locks the view while it rebuilds, in the basic form. Later, Timescale's continuous aggregates are this same idea built for time. Today, plain PostgreSQL is enough.

The script rebuilds `hvac.mv_daily_sat` from scratch so you can re-run the day. 18 January is the day AHU-1's mean pulls away from the other two handlers.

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

DROP MATERIALIZED VIEW IF EXISTS hvac.mv_daily_sat;

CREATE MATERIALIZED VIEW hvac.mv_daily_sat AS
SELECT p.equipment_id,
       date_trunc('day', t.ts)::date AS day,
       round(avg(t.value), 2) AS mean_sat,
       count(t.value) AS samples
FROM hvac.telemetry AS t
JOIN hvac.points AS p ON p.point_id = t.point_id
WHERE p.kind = 'supply_air_temp'
GROUP BY p.equipment_id, date_trunc('day', t.ts);

SELECT '1. Daily means on 18 January' AS section;

SELECT equipment_id, day, mean_sat, samples
FROM hvac.mv_daily_sat
WHERE day = DATE '2024-01-18'
ORDER BY equipment_id;

SELECT '2. Refresh is a separate step' AS section;

REFRESH MATERIALIZED VIEW hvac.mv_daily_sat;

SELECT count(*) AS daily_rows FROM hvac.mv_daily_sat;
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section            
------------------------------
 1. Daily means on 18 January
(1 row)

 equipment_id |    day     | mean_sat | samples 
--------------+------------+----------+---------
 AHU-1        | 2024-01-18 |    65.68 |      96
 AHU-2        | 2024-01-18 |    61.51 |      96
 AHU-3        | 2024-01-18 |    61.50 |      96
(3 rows)

            section            
-------------------------------
 2. Refresh is a separate step
(1 row)

 daily_rows 
------------
         63
(1 row)
```

## Exercise

How many daily rows does the materialized view have for AHU-2? One row per day of history. The answer script recreates the view so it does not depend on the lesson having been run.

## Answer key

<details>
<summary>Answer key</summary>

21 days. AHU-2 has no supply-air gap, so every day has a full set of samples. The count of days is still 21 either way, as long as each day has at least one sample.

```sql
SET client_min_messages TO WARNING;

DROP MATERIALIZED VIEW IF EXISTS hvac.mv_daily_sat;

CREATE MATERIALIZED VIEW hvac.mv_daily_sat AS
SELECT p.equipment_id,
       date_trunc('day', t.ts)::date AS day,
       round(avg(t.value), 2) AS mean_sat,
       count(t.value) AS samples
FROM hvac.telemetry AS t
JOIN hvac.points AS p ON p.point_id = t.point_id
WHERE p.kind = 'supply_air_temp'
GROUP BY p.equipment_id, date_trunc('day', t.ts);

SELECT count(*) AS days
FROM hvac.mv_daily_sat
WHERE equipment_id = 'AHU-2';
```

```text
days 
------
   21
(1 row)
```

</details>

[Course home](../README.md) · [← Day 26](../day026/README.md) · [Day 28 →](../day028/README.md)

# Day 24 — Missing samples

**Module 5 of 12 · Time-series analytics**  
**Time:** about 50 minutes

[Course home](../README.md) · [← Day 23](../day023/README.md) · [Day 25 →](../day025/README.md)

## Plain English

A gap is a timestamp that should exist and does not. It is not a blank value. Day 8 counted blanks, which are rows with an empty `value`. A gap has no row at all, so a filter on that point never sees the missing minute. Averages quietly skip it. That is how a six-hour outage disappears from a report.

`generate_series` builds the timestamps you expected: start, stop, step. A `LEFT JOIN` from that list to the real samples keeps every expected timestamp and leaves the sample columns blank where the historian has nothing. Count the blanks. That count is the gap.

AHU-1 supply air is missing from 09:00 through 14:45 on 11 January. The outdoor-air point is not missing. The exercise checks a point that is complete, so the missing count is zero. A method that can return zero is a method you can trust.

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

SELECT '1. AHU-1 supply air, 08:00 to 16:00 on 11 January' AS section;

WITH expected AS (
    SELECT generate_series(
        TIMESTAMP '2024-01-11 08:00:00',
        TIMESTAMP '2024-01-11 16:00:00',
        INTERVAL '15 minutes'
    ) AS ts
),
actual AS (
    SELECT ts
    FROM hvac.telemetry
    WHERE point_id = 'AHU-1.SAT'
      AND ts >= TIMESTAMP '2024-01-11 08:00:00'
      AND ts <= TIMESTAMP '2024-01-11 16:00:00'
)
SELECT count(*) AS expected_samples,
       count(actual.ts) AS present_samples,
       count(*) - count(actual.ts) AS missing_samples
FROM expected
LEFT JOIN actual USING (ts);

SELECT '2. The first eight missing timestamps' AS section;

WITH expected AS (
    SELECT generate_series(
        TIMESTAMP '2024-01-11 08:00:00',
        TIMESTAMP '2024-01-11 16:00:00',
        INTERVAL '15 minutes'
    ) AS ts
),
actual AS (
    SELECT ts
    FROM hvac.telemetry
    WHERE point_id = 'AHU-1.SAT'
      AND ts >= TIMESTAMP '2024-01-11 08:00:00'
      AND ts <= TIMESTAMP '2024-01-11 16:00:00'
)
SELECT expected.ts AS missing_ts
FROM expected
LEFT JOIN actual USING (ts)
WHERE actual.ts IS NULL
ORDER BY expected.ts
LIMIT 8;
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section                      
---------------------------------------------------
 1. AHU-1 supply air, 08:00 to 16:00 on 11 January
(1 row)

 expected_samples | present_samples | missing_samples 
------------------+-----------------+-----------------
               33 |               9 |              24
(1 row)

                section                
---------------------------------------
 2. The first eight missing timestamps
(1 row)

     missing_ts      
---------------------
 2024-01-11 09:00:00
 2024-01-11 09:15:00
 2024-01-11 09:30:00
 2024-01-11 09:45:00
 2024-01-11 10:00:00
 2024-01-11 10:15:00
 2024-01-11 10:30:00
 2024-01-11 10:45:00
(8 rows)
```

## Exercise

How many `SITE.OAT` samples are missing between 8 January 00:00 and 28 January 23:45, at a 15-minute step? The column name is `missing`. A complete point returns 0.

## Answer key

<details>
<summary>Answer key</summary>

Zero. The outdoor sensor has a sample on every expected timestamp. The supply-air gap is specific to AHU-1.SAT.

```sql
SET client_min_messages TO WARNING;

WITH expected AS (
    SELECT generate_series(
        TIMESTAMP '2024-01-08 00:00:00',
        TIMESTAMP '2024-01-28 23:45:00',
        INTERVAL '15 minutes'
    ) AS ts
)
SELECT count(*) - count(t.ts) AS missing
FROM expected AS e
LEFT JOIN hvac.telemetry AS t
  ON t.ts = e.ts
 AND t.point_id = 'SITE.OAT';
```

```text
missing 
---------
       0
(1 row)
```

</details>

[Course home](../README.md) · [← Day 23](../day023/README.md) · [Day 25 →](../day025/README.md)

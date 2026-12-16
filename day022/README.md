# Day 22 — Rolling averages

**Module 5 of 12 · Time-series analytics**  
**Time:** about 45 minutes

[Course home](../README.md) · [← Day 21](../day021/README.md) · [Day 23 →](../day023/README.md)

## Plain English

A rolling average is Excel's moving average, written as a window. `OVER (ORDER BY ts ROWS BETWEEN 3 PRECEDING AND CURRENT ROW)` means "this sample and the three before it." At a 15-minute interval, four samples are one hour.

The first rows of a window are short. At 07:00 there is no 06:15 inside the filter if you started the filter at 07:00, so the average uses whatever rows are in view. That is honest. It is also why people start the window an hour early and then hide those rows.

`avg(value) OVER (...)` does not collapse the result to one row. You still get one output row per sample, with the rolling value beside the raw value. `GROUP BY` collapses. A window does not. That is the difference to keep.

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

SELECT '1. AHU-2 supply air, raw and one-hour rolling mean' AS section;

SELECT ts,
       value AS sat_f,
       round(avg(value) OVER (
           ORDER BY ts
           ROWS BETWEEN 3 PRECEDING AND CURRENT ROW
       )::numeric, 2) AS rolling_1h
FROM hvac.telemetry
WHERE point_id = 'AHU-2.SAT'
  AND ts >= TIMESTAMP '2024-01-09 07:00:00'
  AND ts < TIMESTAMP '2024-01-09 09:00:00'
ORDER BY ts;
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section                       
----------------------------------------------------
 1. AHU-2 supply air, raw and one-hour rolling mean
(1 row)

         ts          | sat_f | rolling_1h 
---------------------+-------+------------
 2024-01-09 07:00:00 | 55.23 |      55.23
 2024-01-09 07:15:00 | 54.87 |      55.05
 2024-01-09 07:30:00 | 54.77 |      54.96
 2024-01-09 07:45:00 | 54.75 |      54.91
 2024-01-09 08:00:00 | 54.84 |      54.81
 2024-01-09 08:15:00 | 54.94 |      54.83
 2024-01-09 08:30:00 | 55.16 |      54.92
 2024-01-09 08:45:00 | 55.11 |      55.01
(8 rows)
```

## Exercise

The same one-hour rolling average for `SITE.OAT`, from 08:00 to 09:00 on 9 January. Return `ts`, `oat_f`, and `rolling_1h`. Four rows.

## Answer key

<details>
<summary>Answer key</summary>

Four outdoor-air samples. The rolling value at 08:00 only sees one row, because the filter starts there. That is the short-window effect from the lesson.

```sql
SET client_min_messages TO WARNING;

SELECT ts,
       value AS oat_f,
       round(avg(value) OVER (
           ORDER BY ts
           ROWS BETWEEN 3 PRECEDING AND CURRENT ROW
       )::numeric, 2) AS rolling_1h
FROM hvac.telemetry
WHERE point_id = 'SITE.OAT'
  AND ts >= TIMESTAMP '2024-01-09 08:00:00'
  AND ts < TIMESTAMP '2024-01-09 09:00:00'
ORDER BY ts;
```

```text
ts          | oat_f | rolling_1h 
---------------------+-------+------------
 2024-01-09 08:00:00 | 30.18 |      30.18
 2024-01-09 08:15:00 | 30.07 |      30.13
 2024-01-09 08:30:00 | 31.48 |      30.58
 2024-01-09 08:45:00 | 31.81 |      30.89
(4 rows)
```

</details>

[Course home](../README.md) · [← Day 21](../day021/README.md) · [Day 23 →](../day023/README.md)

# Day 23 — The previous sample and the next one

**Module 5 of 12 · Time-series analytics**  
**Time:** about 40 minutes

[Course home](../README.md) · [← Day 22](../day022/README.md) · [Day 24 →](../day024/README.md)

## Plain English

`lag(value)` is the previous row's value once the rows are in time order. `lead(value)` is the next one. Subtracting the lag from the current value is the change since the last sample. At a 15-minute trend, that change is a rate you can explain to someone: degrees per interval, not a mystery derivative.

The first row has no previous sample, so the lag is blank. Do not treat that blank as zero. A blank means "there was no earlier row in this result," not "the temperature was zero."

The window below is AHU-1 supply air around 08:00 on 18 January. The change at 08:00 is the start of the planted hot-deck morning. The samples before it are a normal 55 F supply.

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

SELECT '1. AHU-1 supply air just before and after 08:00 on 18 January' AS section;

SELECT ts,
       value AS sat_f,
       lag(value) OVER (ORDER BY ts) AS previous_sat,
       round((value - lag(value) OVER (ORDER BY ts))::numeric, 2) AS change_f,
       lead(value) OVER (ORDER BY ts) AS next_sat
FROM hvac.telemetry
WHERE point_id = 'AHU-1.SAT'
  AND ts >= TIMESTAMP '2024-01-18 07:45:00'
  AND ts < TIMESTAMP '2024-01-18 08:30:00'
ORDER BY ts;
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section                            
---------------------------------------------------------------
 1. AHU-1 supply air just before and after 08:00 on 18 January
(1 row)

         ts          | sat_f | previous_sat | change_f | next_sat 
---------------------+-------+--------------+----------+----------
 2024-01-18 07:45:00 | 55.07 |              |          |    67.67
 2024-01-18 08:00:00 | 67.67 |        55.07 |    12.60 |    67.58
 2024-01-18 08:15:00 | 67.58 |        67.67 |    -0.09 |         
(3 rows)
```

## Exercise

Find the largest jump in that same point between 07:00 and 09:00 on 18 January. Return the timestamp of the sample *after* the jump, and the change. One row is enough: order by the absolute change descending and `LIMIT 1`.

## Answer key

<details>
<summary>Answer key</summary>

The jump lands at 08:00. That is the first sample of the hot supply-air fault.

```sql
SET client_min_messages TO WARNING;

SELECT ts, change_f
FROM (
    SELECT ts,
           round((value - lag(value) OVER (ORDER BY ts))::numeric, 2) AS change_f
    FROM hvac.telemetry
    WHERE point_id = 'AHU-1.SAT'
      AND ts >= TIMESTAMP '2024-01-18 07:00:00'
      AND ts < TIMESTAMP '2024-01-18 09:00:00'
) AS jumps
WHERE change_f IS NOT NULL
ORDER BY abs(change_f) DESC
LIMIT 1;
```

```text
ts          | change_f 
---------------------+----------
 2024-01-18 08:00:00 |    12.60
(1 row)
```

</details>

[Course home](../README.md) · [← Day 22](../day022/README.md) · [Day 24 →](../day024/README.md)

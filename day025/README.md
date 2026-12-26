# Day 25 — Resample and carry the last good value

**Module 5 of 16 · Time-series analytics**  
**Time:** about 50 minutes

[Course home](../README.md) · [← Day 24](../day024/README.md) · [Day 26 →](../day026/README.md)

## Plain English

Two different jobs get called "fix the data."

Resampling changes the interval. An hourly average of 15-minute samples is a resample. You already did that with `date_trunc`. The average only uses samples that exist. An hour that is half missing still produces a number, and that number is quieter than it should be. Always keep the sample count beside the average.

Carrying forward fills a gap with the last real value. Controls people call a cousin of this "last observation carried forward." It is a model, not a measurement. Use it when a chart must be continuous, and label it. Do not write it back over the historian and then forget. In a fault rule it also needs a limit, or a sensor that died keeps its last value forever. Day 63 adds that limit.

The trick in SQL is a running count of present values. Every missing row shares a group number with the last present row. `first_value` inside that group is the carried value. The query below does this for the 11 January gap and shows the handoff at 08:45, which is the last real sample before the hole.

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

DROP TABLE IF EXISTS lab.gap_fill;

CREATE TABLE lab.gap_fill AS
WITH expected AS (
    SELECT generate_series(
        TIMESTAMP '2024-01-11 08:00:00',
        TIMESTAMP '2024-01-11 16:00:00',
        INTERVAL '15 minutes'
    ) AS ts
),
actual AS (
    SELECT ts, value
    FROM hvac.telemetry
    WHERE point_id = 'AHU-1.SAT'
      AND ts >= TIMESTAMP '2024-01-11 08:00:00'
      AND ts <= TIMESTAMP '2024-01-11 16:00:00'
),
marked AS (
    SELECT e.ts,
           a.value AS raw_value,
           sum(CASE WHEN a.value IS NULL THEN 0 ELSE 1 END)
               OVER (ORDER BY e.ts) AS grp
    FROM expected AS e
    LEFT JOIN actual AS a ON a.ts = e.ts
)
SELECT ts,
       raw_value,
       first_value(raw_value) OVER (PARTITION BY grp ORDER BY ts) AS carried_forward
FROM marked;

SELECT '1. Counts for the window' AS section;

SELECT count(*) AS expected_samples,
       count(raw_value) AS present_samples,
       count(*) FILTER (WHERE raw_value IS NULL) AS missing_samples
FROM lab.gap_fill;

SELECT '2. Last real sample, then the carried values' AS section;

SELECT ts, raw_value, carried_forward
FROM lab.gap_fill
WHERE ts >= TIMESTAMP '2024-01-11 08:45:00'
  AND ts < TIMESTAMP '2024-01-11 10:00:00'
ORDER BY ts;
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section          
--------------------------
 1. Counts for the window
(1 row)

 expected_samples | present_samples | missing_samples 
------------------+-----------------+-----------------
               33 |               9 |              24
(1 row)

                   section                    
----------------------------------------------
 2. Last real sample, then the carried values
(1 row)

         ts          | raw_value | carried_forward 
---------------------+-----------+-----------------
 2024-01-11 08:45:00 |     55.21 |           55.21
 2024-01-11 09:00:00 |           |           55.21
 2024-01-11 09:15:00 |           |           55.21
 2024-01-11 09:30:00 |           |           55.21
 2024-01-11 09:45:00 |           |           55.21
(5 rows)
```

## Exercise

What value is carried into 09:00? Select that one timestamp from `lab.gap_fill`. If you have not run the lesson script in this session, the answer script rebuilds the table.

## Answer key

<details>
<summary>Answer key</summary>

The carried value equals the 08:45 sample. The raw value at 09:00 is blank. Anyone reading a chart of `carried_forward` should be told that 09:00 was not measured.

```sql
SET client_min_messages TO WARNING;

CREATE SCHEMA IF NOT EXISTS lab;

DROP TABLE IF EXISTS lab.gap_fill;

CREATE TABLE lab.gap_fill AS
WITH expected AS (
    SELECT generate_series(
        TIMESTAMP '2024-01-11 08:00:00',
        TIMESTAMP '2024-01-11 16:00:00',
        INTERVAL '15 minutes'
    ) AS ts
),
actual AS (
    SELECT ts, value
    FROM hvac.telemetry
    WHERE point_id = 'AHU-1.SAT'
      AND ts >= TIMESTAMP '2024-01-11 08:00:00'
      AND ts <= TIMESTAMP '2024-01-11 16:00:00'
),
marked AS (
    SELECT e.ts,
           a.value AS raw_value,
           sum(CASE WHEN a.value IS NULL THEN 0 ELSE 1 END)
               OVER (ORDER BY e.ts) AS grp
    FROM expected AS e
    LEFT JOIN actual AS a ON a.ts = e.ts
)
SELECT ts,
       raw_value,
       first_value(raw_value) OVER (PARTITION BY grp ORDER BY ts) AS carried_forward
FROM marked;

SELECT ts, raw_value, carried_forward
FROM lab.gap_fill
WHERE ts = TIMESTAMP '2024-01-11 09:00:00';
```

```text
ts          | raw_value | carried_forward 
---------------------+-----------+-----------------
 2024-01-11 09:00:00 |           |           55.21
(1 row)
```

</details>

[Course home](../README.md) · [← Day 24](../day024/README.md) · [Day 26 →](../day026/README.md)

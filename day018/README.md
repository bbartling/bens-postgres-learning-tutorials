# Day 18 — Standard deviation, a steadiness score

**Module 4 of 12 · Engineering statistics**  
**Time:** about 40 minutes

[Course home](../README.md) · [← Day 17](../day017/README.md) · [Day 19 →](../day019/README.md)

## Plain English

Standard deviation is how far the samples sit from their own mean. A zone that wanders a degree around 72 F has a small standard deviation. A sensor that reports 72.00 on every sample has a standard deviation of zero.

Zero is not "very steady control." Zero is "this number is not changing." On a real zone, even a satisfied loop twitches. Two full days of an identical value is a stuck sensor until someone proves otherwise.

`stddev_samp` divides by n-1. That is the sample standard deviation, the one Excel's `STDEV.S` uses. Use it for trends. `stddev_pop` is `STDEV.P`. For a few thousand samples you will not see the difference at two decimals. The name still matters when you are comparing a report to a spreadsheet.

The window is 22 and 23 January. One VAV is planted flat on those days. The others keep moving.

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

SELECT '1. Zone temperature steadiness, 22-23 January' AS section;

SELECT p.equipment_id,
       round(min(t.value), 2) AS min_f,
       round(max(t.value), 2) AS max_f,
       round(stddev_samp(t.value)::numeric, 3) AS stddev_f,
       count(t.value) AS samples
FROM hvac.telemetry AS t
JOIN hvac.points AS p ON p.point_id = t.point_id
WHERE p.kind = 'zone_air_temp'
  AND t.ts >= TIMESTAMP '2024-01-22'
  AND t.ts < TIMESTAMP '2024-01-24'
GROUP BY p.equipment_id
ORDER BY stddev_f, p.equipment_id;
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section                    
-----------------------------------------------
 1. Zone temperature steadiness, 22-23 January
(1 row)

 equipment_id | min_f | max_f | stddev_f | samples 
--------------+-------+-------+----------+---------
 VAV-A2       | 72.00 | 72.00 |    0.000 |     192
 VAV-A5       | 68.48 | 73.31 |    1.845 |     192
 VAV-B1       | 69.15 | 73.94 |    1.847 |     192
 VAV-A6       | 67.50 | 72.32 |    1.853 |     192
 VAV-B2       | 67.71 | 72.46 |    1.854 |     192
 VAV-A4       | 67.29 | 72.07 |    1.858 |     192
 VAV-A1       | 68.06 | 72.87 |    1.862 |     192
 VAV-A3       | 71.28 | 76.11 |    1.871 |     192
 VAV-B3       | 68.65 | 73.43 |    1.871 |     192
 VAV-B4       | 67.06 | 71.81 |    1.874 |     192
(10 rows)
```

## Exercise

Which single zone has the smallest standard deviation on 22 January alone? Return `equipment_id` and `stddev_f` rounded to three decimals. Limit the result to one row.

## Answer key

<details>
<summary>Answer key</summary>

VAV-A2, standard deviation 0. The minimum and the maximum that day are the same number, 72.00. That is the flatline.

```sql
SET client_min_messages TO WARNING;

SELECT p.equipment_id,
       round(stddev_samp(t.value)::numeric, 3) AS stddev_f
FROM hvac.telemetry AS t
JOIN hvac.points AS p ON p.point_id = t.point_id
WHERE p.kind = 'zone_air_temp'
  AND t.ts >= TIMESTAMP '2024-01-22'
  AND t.ts < TIMESTAMP '2024-01-23'
GROUP BY p.equipment_id
ORDER BY stddev_f, p.equipment_id
LIMIT 1;
```

```text
equipment_id | stddev_f 
--------------+----------
 VAV-A2       |    0.000
(1 row)
```

</details>

[Course home](../README.md) · [← Day 17](../day017/README.md) · [Day 19 →](../day019/README.md)

# Day 19 — Percentiles and a histogram

**Module 4 of 12 · Engineering statistics**  
**Time:** about 45 minutes

[Course home](../README.md) · [← Day 18](../day018/README.md) · [Day 20 →](../day020/README.md)

## Plain English

A percentile says where a sample sits in the sorted list. The 90th percentile is the value that 90 percent of the samples are at or below. It is a better "how hot does this zone get?" number than the maximum, because the maximum might be one bad sample.

`width_bucket(value, low, high, count)` builds the histogram bins. It returns 1 through `count` for values inside the range, 0 for below `low`, and `count + 1` for above `high`. That is a bar chart you can read without leaving the database.

VAV-A3 runs warm on purpose. Its 90th percentile should sit above the other zones you looked at yesterday. The histogram shows whether that warmth is the whole day or a few spikes.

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

SELECT '1. Percentiles of VAV-A3 zone temperature' AS section;

SELECT round((percentile_cont(0.10) WITHIN GROUP (ORDER BY value))::numeric, 2) AS p10,
       round((percentile_cont(0.50) WITHIN GROUP (ORDER BY value))::numeric, 2) AS p50,
       round((percentile_cont(0.90) WITHIN GROUP (ORDER BY value))::numeric, 2) AS p90
FROM hvac.telemetry
WHERE point_id = 'VAV-A3.ZT';

SELECT '2. Histogram from 68 F to 78 F, five bins' AS section;

SELECT width_bucket(value, 68, 78, 5) AS bucket,
       round(min(value), 2) AS low_f,
       round(max(value), 2) AS high_f,
       count(*) AS samples
FROM hvac.telemetry
WHERE point_id = 'VAV-A3.ZT'
GROUP BY bucket
ORDER BY bucket;
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section                  
-------------------------------------------
 1. Percentiles of VAV-A3 zone temperature
(1 row)

  p10  |  p50  |  p90  
-------+-------+-------
 71.54 | 72.36 | 75.75
(1 row)

                  section                  
-------------------------------------------
 2. Histogram from 68 F to 78 F, five bins
(1 row)

 bucket | low_f | high_f | samples 
--------+-------+--------+---------
      2 | 71.26 |  71.99 |     716
      3 | 72.00 |  73.12 |     580
      4 | 74.57 |  75.99 |     658
      5 | 76.00 |  76.14 |      62
(4 rows)
```

## Exercise

The 90th percentile of outdoor air temperature for the whole campus history. Round to two decimals and name the column `p90`.

## Answer key

<details>
<summary>Answer key</summary>

One temperature. It is the mild end of this January, not a summer design value.

```sql
SET client_min_messages TO WARNING;

SELECT round((percentile_cont(0.90) WITHIN GROUP (ORDER BY value))::numeric, 2) AS p90
FROM hvac.telemetry
WHERE point_id = 'SITE.OAT';
```

```text
p90  
-------
 40.68
(1 row)
```

</details>

[Course home](../README.md) · [← Day 18](../day018/README.md) · [Day 20 →](../day020/README.md)

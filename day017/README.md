# Day 17 — Median and the most common value

**Module 4 of 12 · Engineering statistics**  
**Time:** about 45 minutes

[Course home](../README.md) · [← Day 16](../day016/README.md) · [Day 18 →](../day018/README.md)

## Plain English

The mean is pulled around by extreme values. The median is the middle sample after you sort. In a trend that sits at zero all night and opens during the day, the mean is a number the valve almost never actually sits on. The median tells you the middle of the list.

`percentile_cont(0.5)` is the median. The "cont" means continuous: PostgreSQL will interpolate between the two middle samples if the count is even. That is the right median for a temperature.

`mode()` is the value that occurs most often. The fan status is only 0 or 1. Nights and weekends are longer than occupied hours, so the most common sample is off. A mean of 0.36 would have hidden that. This is why a fan-runtime report should count hours, not average the status bit and then stare at it.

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

SELECT '1. Heating valve, first week, mean against median' AS section;

SELECT round(avg(value), 2) AS mean_pct,
       round((percentile_cont(0.5) WITHIN GROUP (ORDER BY value))::numeric, 2) AS median_pct,
       count(value) AS samples
FROM hvac.telemetry
WHERE point_id = 'AHU-1.HTG'
  AND ts >= TIMESTAMP '2024-01-08'
  AND ts < TIMESTAMP '2024-01-15';

SELECT '2. Most common fan sample' AS section;

SELECT mode() WITHIN GROUP (ORDER BY value) AS usual_fan_status,
       count(*) FILTER (WHERE value = 0) AS off_samples,
       count(*) FILTER (WHERE value = 1) AS on_samples
FROM hvac.telemetry
WHERE point_id = 'AHU-1.FAN';
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section                      
---------------------------------------------------
 1. Heating valve, first week, mean against median
(1 row)

 mean_pct | median_pct | samples 
----------+------------+---------
    11.55 |       0.00 |     672
(1 row)

          section          
---------------------------
 2. Most common fan sample
(1 row)

 usual_fan_status | off_samples | on_samples 
------------------+-------------+------------
             0.00 |        1296 |        720
(1 row)
```

## Exercise

Median and mean of `VAV-A3.ZT` over the whole history. Round both to two decimals. This zone runs warm. The two numbers will be close to each other, which is what a steady warm zone looks like. A valve that sits at zero half the time does not look like that.

## Answer key

<details>
<summary>Answer key</summary>

Both numbers sit a few degrees above 72 F. The zone bias was built into the simulator. The sensor is not stuck. Day 18 is how you tell.

```sql
SET client_min_messages TO WARNING;

SELECT round(avg(value), 2) AS mean_f,
       round((percentile_cont(0.5) WITHIN GROUP (ORDER BY value))::numeric, 2) AS median_f
FROM hvac.telemetry
WHERE point_id = 'VAV-A3.ZT';
```

```text
mean_f | median_f 
--------+----------
  73.26 |    72.36
(1 row)
```

</details>

[Course home](../README.md) · [← Day 16](../day016/README.md) · [Day 18 →](../day018/README.md)

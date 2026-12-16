# Day 20 — A straight-line fit

**Module 4 of 12 · Engineering statistics**  
**Time:** about 50 minutes

[Course home](../README.md) · [← Day 19](../day019/README.md) · [Day 21 →](../day021/README.md)

## Plain English

`regr_slope` and `regr_intercept` fit a straight line. Here the line is heating-valve command versus outdoor air temperature, during occupied hours, before any planted fault. Colder outside, the valve opens more. The slope should be negative: percent of valve per degree Fahrenheit.

`regr_r2` is the r-squared. It is the share of the valve's up-and-down movement that the straight line explains. Close to 1 means the line is a fair summary. Close to 0 means you have a cloud, not a line. This campus was simulated with a simple outdoor reset, so the line fits tightly. A real heating valve will be noisier, and that is useful information, not a failed query.

The functions take the y value first and the x value second: `regr_slope(valve, outdoor)`. Same order as "valve depends on outdoor."

This is not a substitute for a controls diagram. It is a way to see whether the reset you think you have is the reset the trend shows.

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

SELECT '1. AHU-1 heating valve against outdoor air, weekday occupied hours' AS section;

SELECT round(regr_slope(htg.value, oat.value)::numeric, 3) AS slope_pct_per_f,
       round(regr_intercept(htg.value, oat.value)::numeric, 2) AS intercept_pct,
       round(regr_r2(htg.value, oat.value)::numeric, 3) AS r_squared,
       regr_count(htg.value, oat.value) AS samples
FROM hvac.telemetry AS htg
JOIN hvac.telemetry AS oat
  ON oat.ts = htg.ts
 AND oat.point_id = 'SITE.OAT'
WHERE htg.point_id = 'AHU-1.HTG'
  AND htg.ts >= TIMESTAMP '2024-01-08'
  AND htg.ts < TIMESTAMP '2024-01-16'
  AND extract(isodow FROM htg.ts) < 6
  AND extract(hour FROM htg.ts) BETWEEN 7 AND 17;
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section                               
--------------------------------------------------------------------
 1. AHU-1 heating valve against outdoor air, weekday occupied hours
(1 row)

 slope_pct_per_f | intercept_pct | r_squared | samples 
-----------------+---------------+-----------+---------
          -1.775 |         97.74 |     0.979 |     264
(1 row)
```

## Exercise

The same regression for `AHU-3.HTG` over the same hours. You want to see that the slope is still negative. The air handler is a different piece of equipment. The outdoor reset is the same idea.

## Answer key

<details>
<summary>Answer key</summary>

The slope stays negative and the r-squared stays high. AHU-3's later stuck damper does not sit inside this date window.

```sql
SET client_min_messages TO WARNING;

SELECT round(regr_slope(htg.value, oat.value)::numeric, 3) AS slope_pct_per_f,
       round(regr_r2(htg.value, oat.value)::numeric, 3) AS r_squared,
       regr_count(htg.value, oat.value) AS samples
FROM hvac.telemetry AS htg
JOIN hvac.telemetry AS oat
  ON oat.ts = htg.ts
 AND oat.point_id = 'SITE.OAT'
WHERE htg.point_id = 'AHU-3.HTG'
  AND htg.ts >= TIMESTAMP '2024-01-08'
  AND htg.ts < TIMESTAMP '2024-01-16'
  AND extract(isodow FROM htg.ts) < 6
  AND extract(hour FROM htg.ts) BETWEEN 7 AND 17;
```

```text
slope_pct_per_f | r_squared | samples 
-----------------+-----------+---------
          -1.773 |     0.979 |     264
(1 row)
```

</details>

[Course home](../README.md) · [← Day 19](../day019/README.md) · [Day 21 →](../day021/README.md)

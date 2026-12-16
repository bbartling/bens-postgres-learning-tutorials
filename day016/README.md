# Day 16 — Mean, minimum, and maximum

**Module 4 of 12 · Engineering statistics**  
**Time:** about 40 minutes

[Course home](../README.md) · [← Day 15](../day015/README.md) · [Day 17 →](../day017/README.md)

## Plain English

The status bar in Excel shows Average, Min, and Max for the cells you highlighted. `avg`, `min`, and `max` are that status bar, saved as a query you can run every Monday.

`count(value)` ignores blanks. `count(*)` does not. For a temperature, a blank is not a zero, so the mean uses `count(value)` and `avg(value)`, both of which skip blanks.

The query below is supply-air temperature for one day, 18 January. Two air handlers look like a normal 55 F day. One does not. You do not need a fault rule yet to see it. You need the mean and the max in the same row.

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

SELECT '1. Supply air on 18 January' AS section;

SELECT p.equipment_id,
       round(min(t.value), 2) AS min_f,
       round(avg(t.value), 2) AS mean_f,
       round(max(t.value), 2) AS max_f,
       count(t.value) AS samples
FROM hvac.telemetry AS t
JOIN hvac.points AS p ON p.point_id = t.point_id
WHERE p.kind = 'supply_air_temp'
  AND t.ts >= TIMESTAMP '2024-01-18'
  AND t.ts < TIMESTAMP '2024-01-19'
GROUP BY p.equipment_id
ORDER BY p.equipment_id;
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section           
-----------------------------
 1. Supply air on 18 January
(1 row)

 equipment_id | min_f | mean_f | max_f | samples 
--------------+-------+--------+-------+---------
 AHU-1        | 54.82 |  65.68 | 68.24 |      96
 AHU-2        | 54.76 |  61.51 | 68.24 |      96
 AHU-3        | 54.76 |  61.50 | 68.25 |      96
(3 rows)
```

## Exercise

Mean outdoor-air temperature for 15 January, one row, column name `mean_oat`, rounded to two decimals. The point is `SITE.OAT`. Use a half-open day: `ts >= '2024-01-15'` and `ts < '2024-01-16'`.

## Answer key

<details>
<summary>Answer key</summary>

One number for that calendar day. It is a cold-climate January day, not a design-day extreme.

```sql
SET client_min_messages TO WARNING;

SELECT round(avg(value), 2) AS mean_oat
FROM hvac.telemetry
WHERE point_id = 'SITE.OAT'
  AND ts >= TIMESTAMP '2024-01-15'
  AND ts < TIMESTAMP '2024-01-16';
```

```text
mean_oat 
----------
    34.61
(1 row)
```

</details>

[Course home](../README.md) · [← Day 15](../day015/README.md) · [Day 17 →](../day017/README.md)

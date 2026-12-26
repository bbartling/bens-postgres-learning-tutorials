# Day 6 — Columns and formula columns

**Module 2 of 12 · Basic SQL**  
**Time:** about 40 minutes

[Course home](../README.md) · [← Day 5](../day005/README.md) · [Day 7 →](../day007/README.md)

## Plain English

`SELECT *` is "show every column." It is fine while you are looking around. In a query you will keep, list the columns. That is the difference between unhiding every column in a sheet and building a report with the six columns someone asked for.

A formula column does not change the stored value. `deg_c` in the query below is calculated on the way out, the way an Excel column `=(A2-32)*5/9` does not change column A.

The sample is one supply-air temperature from AHU-1 at 08:00 on the first Monday, before any planted fault. The stored unit is degrees Fahrenheit.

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

SELECT '1. One sample, Fahrenheit and Celsius' AS section;

SELECT point_id,
       ts,
       value AS deg_f,
       round(((value - 32) * 5.0 / 9.0)::numeric, 2) AS deg_c
FROM hvac.telemetry
WHERE point_id = 'AHU-1.SAT'
  AND ts = TIMESTAMP '2024-01-08 08:00:00';

SELECT '2. Only the columns a tech asked for' AS section;

SELECT equipment_id, name, serves
FROM hvac.equipment
WHERE equipment_type = 'AHU'
ORDER BY equipment_id;
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section                
---------------------------------------
 1. One sample, Fahrenheit and Celsius
(1 row)

 point_id  |         ts          | deg_f | deg_c 
-----------+---------------------+-------+-------
 AHU-1.SAT | 2024-01-08 08:00:00 | 54.77 | 12.65
(1 row)

               section                
--------------------------------------
 2. Only the columns a tech asked for
(1 row)

 equipment_id |     name      |   serves   
--------------+---------------+------------
 AHU-1        | Air Handler 1 | Floors 1-2
 AHU-2        | Air Handler 2 | Floor 3
 AHU-3        | Air Handler 3 | Building B
(3 rows)
```

## Exercise

Convert the two famous points on a thermometer using the same formula, as literals rather than as rows from the table: 32 F and 212 F. Round to two decimals. You want 0.00 and 100.00.

## Answer key

<details>
<summary>Answer key</summary>

Freezing and boiling, used as a unit-conversion check.

```sql
SET client_min_messages TO WARNING;

SELECT round(((32 - 32) * 5.0 / 9.0)::numeric, 2) AS freezing_c,
       round(((212 - 32) * 5.0 / 9.0)::numeric, 2) AS boiling_c;
```

```text
freezing_c | boiling_c 
------------+-----------
       0.00 |    100.00
(1 row)
```

</details>

[Course home](../README.md) · [← Day 5](../day005/README.md) · [Day 7 →](../day007/README.md)

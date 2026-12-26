# Day 13 — Normalization, one fact in one place

**Module 3 of 12 · Relational databases**  
**Time:** about 50 minutes

[Course home](../README.md) · [← Day 12](../day012/README.md) · [Day 14 →](../day014/README.md)

## Plain English

A common BAS export is one wide sheet: one row per air handler, and a column for every point. It feels natural because it looks like the graphic. It rots the moment a second sensor is added, because the sheet needs a new column and every old file is now the wrong shape.

The normalized shape is the one in this course. Equipment facts live on `hvac.equipment`, once. Point facts live on `hvac.points`, once. Samples live on `hvac.telemetry`, many rows, three columns. You can add a point by inserting a row. You do not rebuild the workbook.

The wide shape is still useful as a *report*. The last query builds it with `FILTER`, which is a pivot: one row per AHU, one column per kind. That pivot is a view of the tall data. It is not the place the data lives.

`VAV` has the most point rows because there are ten boxes and each box has three points. Each AHU has more points than each VAV, and there are only three AHUs.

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

SELECT '1. Points per equipment type' AS section;

SELECT e.equipment_type,
       count(*) AS points
FROM hvac.points AS p
JOIN hvac.equipment AS e ON e.equipment_id = p.equipment_id
GROUP BY e.equipment_type
ORDER BY points DESC, e.equipment_type;

SELECT '2. A wide report built from the tall tables' AS section;

SELECT e.equipment_id,
       max(p.point_id) FILTER (WHERE p.kind = 'supply_air_temp') AS sat,
       max(p.point_id) FILTER (WHERE p.kind = 'fan_status') AS fan,
       count(p.point_id) AS point_count
FROM hvac.equipment AS e
LEFT JOIN hvac.points AS p ON p.equipment_id = e.equipment_id
WHERE e.equipment_type = 'AHU'
GROUP BY e.equipment_id
ORDER BY e.equipment_id;
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section            
------------------------------
 1. Points per equipment type
(1 row)

 equipment_type | points 
----------------+--------
 VAV            |     30
 AHU            |     24
 BOILER         |      3
 CHILLER        |      3
 WEATHER        |      1
(5 rows)

                   section                   
---------------------------------------------
 2. A wide report built from the tall tables
(1 row)

 equipment_id |    sat    |    fan    | point_count 
--------------+-----------+-----------+-------------
 AHU-1        | AHU-1.SAT | AHU-1.FAN |           8
 AHU-2        | AHU-2.SAT | AHU-2.FAN |           8
 AHU-3        | AHU-3.SAT | AHU-3.FAN |           8
(3 rows)
```

## Exercise

How many points does each AHU have? Return `equipment_id` and `point_count`, sorted by `equipment_id`. Each air handler should have the same count.

## Answer key

<details>
<summary>Answer key</summary>

Eight points on each AHU: temperatures, setpoint, both valves, the outdoor damper, and the fan.

```sql
SET client_min_messages TO WARNING;

SELECT e.equipment_id,
       count(p.point_id) AS point_count
FROM hvac.equipment AS e
JOIN hvac.points AS p ON p.equipment_id = e.equipment_id
WHERE e.equipment_type = 'AHU'
GROUP BY e.equipment_id
ORDER BY e.equipment_id;
```

```text
equipment_id | point_count 
--------------+-------------
 AHU-1        |           8
 AHU-2        |           8
 AHU-3        |           8
(3 rows)
```

</details>

[Course home](../README.md) · [← Day 12](../day012/README.md) · [Day 14 →](../day014/README.md)

# Day 28 — Common table expressions

**Module 6 of 12 · Database programming**  
**Time:** about 45 minutes

[Course home](../README.md) · [← Day 27](../day027/README.md) · [Day 29 →](../day029/README.md)

## Plain English

A common table expression, the `WITH` clause, is a named helper query that lives for one statement. It is the SQL version of building a helper column off to the side so the final formula stays readable.

You can nest subqueries in `FROM` and get the same answer. The `WITH` form reads top to bottom: first the supply temperatures, then the setpoints, then the fan, then the question. That order matches how you would explain the rule out loud.

The question below is the one the capstone will turn into a view: while the fan is on, how often is AHU-1's supply air more than 3 F above setpoint, on 18 and 19 January? The helper queries make the 3 F rule a single line at the bottom instead of a join you have to decode.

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

WITH sat AS (
    SELECT ts, value AS sat
    FROM hvac.telemetry
    WHERE point_id = 'AHU-1.SAT'
),
setpoint AS (
    SELECT ts, value AS sat_sp
    FROM hvac.telemetry
    WHERE point_id = 'AHU-1.SATSP'
),
fan AS (
    SELECT ts, value AS fan_on
    FROM hvac.telemetry
    WHERE point_id = 'AHU-1.FAN'
)
SELECT '1. Hot supply air on AHU-1, 18-19 January' AS section,
       count(*) AS fan_on_samples,
       count(*) FILTER (
           WHERE fan.fan_on = 1 AND sat.sat > setpoint.sat_sp + 3
       ) AS hot_samples
FROM sat
JOIN setpoint USING (ts)
JOIN fan USING (ts)
WHERE sat.ts >= TIMESTAMP '2024-01-18'
  AND sat.ts < TIMESTAMP '2024-01-20';
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section                  | fan_on_samples | hot_samples 
-------------------------------------------+----------------+-------------
 1. Hot supply air on AHU-1, 18-19 January |            192 |          64
(1 row)
```

## Exercise

A small CTE, not a fault rule. Count points by `building_id` for equipment that has a building. Name the helper `point_rows`. Return `building_id` and `points`, sorted by `building_id`. Campus-level equipment is left out because its building id is blank.

## Answer key

<details>
<summary>Answer key</summary>

Building A holds AHU-1, AHU-2, and six VAVs. Building B holds AHU-3 and four VAVs. The chiller, boiler, and weather station are not in either total.

```sql
SET client_min_messages TO WARNING;

WITH point_rows AS (
    SELECT e.building_id, p.point_id
    FROM hvac.points AS p
    JOIN hvac.equipment AS e ON e.equipment_id = p.equipment_id
    WHERE e.building_id IS NOT NULL
)
SELECT building_id, count(*) AS points
FROM point_rows
GROUP BY building_id
ORDER BY building_id;
```

```text
building_id | points 
-------------+--------
 BLDG-A      |     34
 BLDG-B      |     20
(2 rows)
```

</details>

[Course home](../README.md) · [← Day 27](../day027/README.md) · [Day 29 →](../day029/README.md)

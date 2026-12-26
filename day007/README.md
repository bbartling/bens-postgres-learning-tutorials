# Day 7 — Filter rows the way AutoFilter does

**Module 2 of 12 · Basic SQL**  
**Time:** about 45 minutes

[Course home](../README.md) · [← Day 6](../day006/README.md) · [Day 8 →](../day008/README.md)

## Plain English

`WHERE` is AutoFilter. `AND` means every condition must be true. `OR` means any one of them. `IN (...)` is a checklist. `BETWEEN` is a range, and it includes both ends, which surprises people who think of it as "up to but not including."

When you want "from this time up to but not including the next hour," write `ts >= start AND ts < stop`. That pattern does not double-count the sample that falls on the boundary.

The second query looks at AHU-1 supply temperature on the morning of 18 January 2024, and keeps only values above 60 F. On a normal morning that filter returns nothing, because the air handler is holding about 55 F. This morning it does not.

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

SELECT '1. Three points on AHU-1' AS section;

SELECT point_id, kind, unit
FROM hvac.points
WHERE equipment_id = 'AHU-1'
  AND kind IN ('supply_air_temp', 'supply_air_temp_sp', 'cooling_valve_cmd')
ORDER BY point_id;

SELECT '2. AHU-1 supply air above 60 F, 08:00 to 09:00 on 18 January' AS section;

SELECT ts, value
FROM hvac.telemetry
WHERE point_id = 'AHU-1.SAT'
  AND ts >= TIMESTAMP '2024-01-18 08:00:00'
  AND ts < TIMESTAMP '2024-01-18 09:00:00'
  AND value > 60
ORDER BY ts;
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section          
--------------------------
 1. Three points on AHU-1
(1 row)

  point_id   |        kind        | unit 
-------------+--------------------+------
 AHU-1.CLG   | cooling_valve_cmd  | %
 AHU-1.SAT   | supply_air_temp    | °F
 AHU-1.SATSP | supply_air_temp_sp | °F
(3 rows)

                           section                            
--------------------------------------------------------------
 2. AHU-1 supply air above 60 F, 08:00 to 09:00 on 18 January
(1 row)

         ts          | value 
---------------------+-------
 2024-01-18 08:00:00 | 67.67
 2024-01-18 08:15:00 | 67.58
 2024-01-18 08:30:00 | 67.68
 2024-01-18 08:45:00 | 67.62
(4 rows)
```

## Exercise

List the VAV boxes in Building B. You want `equipment_type = 'VAV'` and `building_id = 'BLDG-B'`. Return `equipment_id` and `serves`, sorted by `equipment_id`.

## Answer key

<details>
<summary>Answer key</summary>

Four zones in Building B, all fed by AHU-3. The parent link is Day 15.

```sql
SET client_min_messages TO WARNING;

SELECT equipment_id, serves
FROM hvac.equipment
WHERE equipment_type = 'VAV'
  AND building_id = 'BLDG-B'
ORDER BY equipment_id;
```

```text
equipment_id | serves  
--------------+---------
 VAV-B1       | Zone B1
 VAV-B2       | Zone B2
 VAV-B3       | Zone B3
 VAV-B4       | Zone B4
(4 rows)
```

</details>

[Course home](../README.md) · [← Day 6](../day006/README.md) · [Day 8 →](../day008/README.md)

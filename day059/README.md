# Day 59 — A stuck damper and a flat sensor

**Module 12 of 12 · Final HVAC project**  
**Time:** about 50 minutes

[Course home](../README.md) · [← Day 58](../day058/README.md) · [Day 60 →](../day060/README.md)

## Plain English

Two different faults, one habit: a value that does not move.

A stuck outside-air damper is a command that is identical for every sample of a day, and that value is not zero. Zero all night and all weekend is what a closed damper looks like on this campus. If the rule forgot `max(value) <> 0`, every weekend would page you. AHU-3's damper sits at 15 percent for three full days, 16 through 18 January, including hours when a healthy damper would have opened with the fan.

A flat zone sensor is the same test on `zone_air_temp`. VAV-A2 reads 72.00 for all of 22 and 23 January. The damper on that box can still move, because the generator froze the sensor and left the damper on the real zone. The rule watches the sensor. It does not conclude the box is dead.

Both rules require 96 samples. That is a full day at 15 minutes. A day with a gap does not get to look "flat" just because the samples you still have happen to match.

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

CREATE SCHEMA IF NOT EXISTS fdd;

CREATE OR REPLACE VIEW fdd.v_point_map AS
SELECT p.point_id,
       p.equipment_id,
       e.equipment_type,
       e.building_id,
       p.kind,
       p.unit,
       p.brick_class
FROM hvac.points AS p
JOIN hvac.equipment AS e ON e.equipment_id = p.equipment_id;

DROP VIEW IF EXISTS fdd.v_fault_report;
DROP VIEW IF EXISTS fdd.v_stuck_damper;

CREATE VIEW fdd.v_stuck_damper AS
SELECT m.equipment_id,
       t.ts::date AS day,
       count(*) AS samples,
       min(t.value) AS position_pct
FROM fdd.v_point_map AS m
JOIN hvac.telemetry AS t ON t.point_id = m.point_id
WHERE m.kind = 'oa_damper_cmd'
GROUP BY m.equipment_id, t.ts::date
HAVING count(*) = 96
   AND min(t.value) = max(t.value)
   AND max(t.value) <> 0;

CREATE OR REPLACE VIEW fdd.v_flatline_sensor AS
SELECT m.equipment_id,
       m.point_id,
       t.ts::date AS day,
       count(*) AS samples,
       min(t.value) AS stuck_value
FROM fdd.v_point_map AS m
JOIN hvac.telemetry AS t ON t.point_id = m.point_id
WHERE m.kind = 'zone_air_temp'
GROUP BY m.equipment_id, m.point_id, t.ts::date
HAVING count(*) = 96
   AND min(t.value) = max(t.value);

SELECT '1. Outside-air damper stuck open' AS section;

SELECT equipment_id, day, samples, position_pct
FROM fdd.v_stuck_damper
ORDER BY equipment_id, day;

SELECT '2. Zone sensor that never moved' AS section;

SELECT equipment_id, point_id, day, samples, stuck_value
FROM fdd.v_flatline_sensor
ORDER BY equipment_id, day;
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section              
----------------------------------
 1. Outside-air damper stuck open
(1 row)

 equipment_id |    day     | samples | position_pct 
--------------+------------+---------+--------------
 AHU-3        | 2024-01-16 |      96 |        15.00
 AHU-3        | 2024-01-17 |      96 |        15.00
 AHU-3        | 2024-01-18 |      96 |        15.00
(3 rows)

             section             
---------------------------------
 2. Zone sensor that never moved
(1 row)

 equipment_id | point_id  |    day     | samples | stuck_value 
--------------+-----------+------------+---------+-------------
 VAV-A2       | VAV-A2.ZT | 2024-01-22 |      96 |       72.00
 VAV-A2       | VAV-A2.ZT | 2024-01-23 |      96 |       72.00
(2 rows)
```

## Exercise

How many weekend days does AHU-1's outside-air damper spend at a single non-zero position? Healthy weekend dampers sit at 0, so the count should be zero.

## Answer key

<details>
<summary>Answer key</summary>

Zero. The only non-zero stuck damper in the campus is AHU-3, and those three days are Tuesday through Thursday.

```sql
SET client_min_messages TO WARNING;

CREATE SCHEMA IF NOT EXISTS fdd;

CREATE OR REPLACE VIEW fdd.v_point_map AS
SELECT p.point_id,
       p.equipment_id,
       e.equipment_type,
       e.building_id,
       p.kind,
       p.unit,
       p.brick_class
FROM hvac.points AS p
JOIN hvac.equipment AS e ON e.equipment_id = p.equipment_id;

DROP VIEW IF EXISTS fdd.v_fault_report;
DROP VIEW IF EXISTS fdd.v_stuck_damper;

CREATE VIEW fdd.v_stuck_damper AS
SELECT m.equipment_id,
       t.ts::date AS day,
       count(*) AS samples,
       min(t.value) AS position_pct
FROM fdd.v_point_map AS m
JOIN hvac.telemetry AS t ON t.point_id = m.point_id
WHERE m.kind = 'oa_damper_cmd'
GROUP BY m.equipment_id, t.ts::date
HAVING count(*) = 96
   AND min(t.value) = max(t.value)
   AND max(t.value) <> 0;

SELECT count(*) AS ahu1_stuck_days
FROM fdd.v_stuck_damper
WHERE equipment_id = 'AHU-1';
```

```text
ahu1_stuck_days 
-----------------
               0
(1 row)
```

</details>

[Course home](../README.md) · [← Day 58](../day058/README.md) · [Day 60 →](../day060/README.md)

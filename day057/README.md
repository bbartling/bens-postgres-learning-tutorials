# Day 57 — Supply air temperature out of range

**Module 12 of 12 · Final HVAC project**  
**Time:** about 50 minutes

[Course home](../README.md) · [← Day 56](../day056/README.md) · [Day 58 →](../day058/README.md)

## Plain English

The rule, said the way you would say it on a service call: the fan is running, and supply air is more than 3 F above setpoint. Nighttime drift does not count, because the fan is off and the deck is not being controlled. A blank sample does not count, because a comparison with a blank is unknown, not true.

`fdd.v_sat_out_of_range` joins three roles on the same equipment and the same timestamp: supply air, the setpoint, and the fan. The `WHERE` is the rule. The view does not mention `AHU-1.SAT`. AHU-1 shows up because that is the handler whose supply air was planted hot on 18 and 19 January, during occupied hours.

The grid is one row per day. Thirty-two samples is 8 hours at 4 samples an hour. That is 08:00 through 15:45, which is the occupied window in this dataset. If you change the band from 3 F to 20 F, this fault disappears. The deck is hot. It is not 75 F.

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

CREATE OR REPLACE VIEW fdd.v_sat_out_of_range AS
SELECT sat.ts,
       sat_map.equipment_id,
       sat.value AS supply_f,
       sp.value AS setpoint_f
FROM fdd.v_point_map AS sat_map
JOIN hvac.telemetry AS sat ON sat.point_id = sat_map.point_id
JOIN fdd.v_point_map AS sp_map
    ON sp_map.equipment_id = sat_map.equipment_id
   AND sp_map.kind = 'supply_air_temp_sp'
JOIN hvac.telemetry AS sp
    ON sp.point_id = sp_map.point_id
   AND sp.ts = sat.ts
JOIN fdd.v_point_map AS fan_map
    ON fan_map.equipment_id = sat_map.equipment_id
   AND fan_map.kind = 'fan_status'
JOIN hvac.telemetry AS fan
    ON fan.point_id = fan_map.point_id
   AND fan.ts = sat.ts
WHERE sat_map.kind = 'supply_air_temp'
  AND fan.value = 1
  AND sat.value > sp.value + 3;

SELECT '1. Days the rule fired' AS section;

SELECT equipment_id, ts::date AS day, count(*) AS samples
FROM fdd.v_sat_out_of_range
GROUP BY equipment_id, ts::date
ORDER BY equipment_id, day;

SELECT '2. The first sample of the hot morning' AS section;

SELECT ts, equipment_id, supply_f, setpoint_f
FROM fdd.v_sat_out_of_range
WHERE ts = TIMESTAMP '2024-01-18 08:00:00';
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section         
------------------------
 1. Days the rule fired
(1 row)

 equipment_id |    day     | samples 
--------------+------------+---------
 AHU-1        | 2024-01-18 |      32
 AHU-1        | 2024-01-19 |      32
(2 rows)

                section                 
----------------------------------------
 2. The first sample of the hot morning
(1 row)

         ts          | equipment_id | supply_f | setpoint_f 
---------------------+--------------+----------+------------
 2024-01-18 08:00:00 | AHU-1        |    67.67 |      55.00
(1 row)
```

## Exercise

How many hot samples does AHU-2 have under this rule? The answer should be zero. AHU-2's fault is a different one.

## Answer key

<details>
<summary>Answer key</summary>

Zero. AHU-2's planted fault is heating and cooling at the same time. Its supply air stays near setpoint, so this view does not claim it.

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

CREATE OR REPLACE VIEW fdd.v_sat_out_of_range AS
SELECT sat.ts,
       sat_map.equipment_id,
       sat.value AS supply_f,
       sp.value AS setpoint_f
FROM fdd.v_point_map AS sat_map
JOIN hvac.telemetry AS sat ON sat.point_id = sat_map.point_id
JOIN fdd.v_point_map AS sp_map
    ON sp_map.equipment_id = sat_map.equipment_id
   AND sp_map.kind = 'supply_air_temp_sp'
JOIN hvac.telemetry AS sp
    ON sp.point_id = sp_map.point_id
   AND sp.ts = sat.ts
JOIN fdd.v_point_map AS fan_map
    ON fan_map.equipment_id = sat_map.equipment_id
   AND fan_map.kind = 'fan_status'
JOIN hvac.telemetry AS fan
    ON fan.point_id = fan_map.point_id
   AND fan.ts = sat.ts
WHERE sat_map.kind = 'supply_air_temp'
  AND fan.value = 1
  AND sat.value > sp.value + 3;

SELECT count(*) AS ahu2_hot_samples
FROM fdd.v_sat_out_of_range
WHERE equipment_id = 'AHU-2';
```

```text
ahu2_hot_samples 
------------------
                0
(1 row)
```

</details>

[Course home](../README.md) · [← Day 56](../day056/README.md) · [Day 58 →](../day058/README.md)

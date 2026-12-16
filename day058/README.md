# Day 58 — Simultaneous heating and cooling

**Module 12 of 12 · Final HVAC project**  
**Time:** about 45 minutes

[Course home](../README.md) · [← Day 57](../day057/README.md) · [Day 59 →](../day059/README.md)

## Plain English

Heating and cooling at the same time wastes the plant. A little overlap at a changeover is ordinary. Both valves clearly open, with the fan on, is the thing worth a row in a report.

The view treats "clearly open" as greater than 15 percent. The planted event on AHU-2 holds heating at 45 and cooling at 40 from 10:00 to 13:45 on 17 January. Sixteen samples. A threshold of 50 would miss it, because neither valve is at 50. Thresholds are part of the rule. Write them down next to the view, which is what the `WHERE` clause already does.

The fan has to be on. A unit that is off can show leftover commands. This rule is about the unit fighting itself while it is supposed to be conditioning.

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

CREATE OR REPLACE VIEW fdd.v_simultaneous_heat_cool AS
SELECT h.ts,
       h_map.equipment_id,
       h.value AS heating_pct,
       c.value AS cooling_pct
FROM fdd.v_point_map AS h_map
JOIN hvac.telemetry AS h ON h.point_id = h_map.point_id
JOIN fdd.v_point_map AS c_map
    ON c_map.equipment_id = h_map.equipment_id
   AND c_map.kind = 'cooling_valve_cmd'
JOIN hvac.telemetry AS c
    ON c.point_id = c_map.point_id
   AND c.ts = h.ts
JOIN fdd.v_point_map AS fan_map
    ON fan_map.equipment_id = h_map.equipment_id
   AND fan_map.kind = 'fan_status'
JOIN hvac.telemetry AS fan
    ON fan.point_id = fan_map.point_id
   AND fan.ts = h.ts
WHERE h_map.kind = 'heating_valve_cmd'
  AND fan.value = 1
  AND h.value > 15
  AND c.value > 15;

SELECT '1. Where both valves were open' AS section;

SELECT equipment_id,
       ts::date AS day,
       count(*) AS samples,
       min(heating_pct) AS min_heat,
       min(cooling_pct) AS min_cool
FROM fdd.v_simultaneous_heat_cool
GROUP BY equipment_id, ts::date
ORDER BY equipment_id, day;
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section             
--------------------------------
 1. Where both valves were open
(1 row)

 equipment_id |    day     | samples | min_heat | min_cool 
--------------+------------+---------+----------+----------
 AHU-2        | 2024-01-17 |      16 |    45.00 |    40.00
(1 row)
```

## Exercise

Raise the threshold in your head to 50 percent. Would the planted event still qualify? Check the minimum heating and cooling in the grid.

## Answer key

<details>
<summary>Answer key</summary>

No. Heating bottoms at 45 and cooling at 40. Both are above 15 and both are below 50. The answer query counts rows that would survive a 50 percent test.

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

CREATE OR REPLACE VIEW fdd.v_simultaneous_heat_cool AS
SELECT h.ts,
       h_map.equipment_id,
       h.value AS heating_pct,
       c.value AS cooling_pct
FROM fdd.v_point_map AS h_map
JOIN hvac.telemetry AS h ON h.point_id = h_map.point_id
JOIN fdd.v_point_map AS c_map
    ON c_map.equipment_id = h_map.equipment_id
   AND c_map.kind = 'cooling_valve_cmd'
JOIN hvac.telemetry AS c
    ON c.point_id = c_map.point_id
   AND c.ts = h.ts
JOIN fdd.v_point_map AS fan_map
    ON fan_map.equipment_id = h_map.equipment_id
   AND fan_map.kind = 'fan_status'
JOIN hvac.telemetry AS fan
    ON fan.point_id = fan_map.point_id
   AND fan.ts = h.ts
WHERE h_map.kind = 'heating_valve_cmd'
  AND fan.value = 1
  AND h.value > 15
  AND c.value > 15;

SELECT count(*) AS samples_above_50
FROM fdd.v_simultaneous_heat_cool
WHERE heating_pct > 50
  AND cooling_pct > 50;
```

```text
samples_above_50 
------------------
                0
(1 row)
```

</details>

[Course home](../README.md) · [← Day 57](../day057/README.md) · [Day 59 →](../day059/README.md)

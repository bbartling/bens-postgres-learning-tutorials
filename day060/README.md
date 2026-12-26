# Day 60 — A one-page fault report

**Module 12 of 16 · Final HVAC project**  
**Time:** about 55 minutes

[Course home](../README.md) · [← Day 59](../day059/README.md) · [Capstone](../capstone/README.md) · [Day 61 →](../day061/README.md)

## Plain English

`fdd.v_fault_report` stacks the rules into one sheet: rule, equipment, day, and how many samples fired. A service tech can read it without opening five views. The same text is saved at `capstone/rules.sql` so the report has a home outside the day folders.

The fifth rule is the data gap from Day 24. Supply-air points are compared with the 15-minute clock from 8 January through 28 January. A missing row counts. A row with a blank value does not, because the row is there. That is why `NULL_VALUE` on AHU-2's mixed-air temperature is absent from the report. The generator planted it so you would have a blank to tell apart from a hole.

The comparison at the bottom joins the report to `hvac.injected_faults` on equipment and on overlapping days, and only on the matching rule name. Every planted fault except the blank-value exercise has a reported sample count above zero. Read that list after you have looked at the report. The answer key in the database is the last thing you open, same as on a job.

Nothing here is a substitute for [Open-FDD](https://github.com/bbartling/open-fdd). That project is a full fault library, with more rules, unit handling, and a way to run it on a real trend export. This page is the shape of the idea: SQL views, a semantic point map, and a report you can regenerate.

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

CREATE OR REPLACE VIEW fdd.v_data_gap AS
WITH expected AS (
    SELECT m.equipment_id, m.point_id, g.ts
    FROM fdd.v_point_map AS m
    CROSS JOIN generate_series(
        TIMESTAMP '2024-01-08 00:00:00',
        TIMESTAMP '2024-01-28 23:45:00',
        INTERVAL '15 minutes'
    ) AS g(ts)
    WHERE m.kind = 'supply_air_temp'
)
SELECT e.equipment_id,
       e.ts::date AS day,
       count(*) FILTER (WHERE t.point_id IS NULL) AS missing
FROM expected AS e
LEFT JOIN hvac.telemetry AS t
    ON t.point_id = e.point_id
   AND t.ts = e.ts
GROUP BY e.equipment_id, e.ts::date
HAVING count(*) FILTER (WHERE t.point_id IS NULL) > 0;

CREATE OR REPLACE VIEW fdd.v_fault_report AS
SELECT 'sat_out_of_range'::text AS rule,
       equipment_id,
       ts::date AS day,
       count(*)::integer AS samples
FROM fdd.v_sat_out_of_range
GROUP BY equipment_id, ts::date
UNION ALL
SELECT 'simultaneous_heat_cool', equipment_id, ts::date, count(*)::integer
FROM fdd.v_simultaneous_heat_cool
GROUP BY equipment_id, ts::date
UNION ALL
SELECT 'stuck_damper', equipment_id, day, samples::integer
FROM fdd.v_stuck_damper
UNION ALL
SELECT 'sensor_flatline', equipment_id, day, samples::integer
FROM fdd.v_flatline_sensor
UNION ALL
SELECT 'data_gap', equipment_id, day, missing::integer
FROM fdd.v_data_gap;

SELECT '1. The report' AS section;

SELECT rule, equipment_id, day, samples
FROM fdd.v_fault_report
ORDER BY day, rule, equipment_id;

SELECT '2. Planted faults, other than blank values' AS section;

SELECT f.fault_id,
       f.rule_family,
       f.equipment_id,
       COALESCE(sum(r.samples), 0) AS reported_samples
FROM hvac.injected_faults AS f
LEFT JOIN fdd.v_fault_report AS r
    ON r.equipment_id = f.equipment_id
   AND r.day BETWEEN f.starts_at::date AND f.ends_at::date
   AND r.rule = CASE f.rule_family
        WHEN 'SAT_OUT_OF_RANGE' THEN 'sat_out_of_range'
        WHEN 'SIMULTANEOUS_HEAT_COOL' THEN 'simultaneous_heat_cool'
        WHEN 'STUCK_DAMPER' THEN 'stuck_damper'
        WHEN 'SENSOR_FLATLINE' THEN 'sensor_flatline'
        WHEN 'DATA_GAP' THEN 'data_gap'
   END
WHERE f.rule_family <> 'NULL_VALUE'
GROUP BY f.fault_id, f.rule_family, f.equipment_id, f.starts_at
ORDER BY f.starts_at;
```

## Python

From the repository root, with the virtual environment active, run `py day060\\lesson.py`. On macOS or Linux, run `python day060/lesson.py`. Run `lesson.sql` first. The script prints the comparison against the planted faults.

```python
"""Lesson script. Run from anywhere. The path below finds the repository root."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from db import connect
from text_table import print_table


def main() -> None:
    with connect() as conn:
        with conn.cursor() as cur:
            cur.execute(
                """
                SELECT f.fault_id,
                       f.rule_family,
                       f.equipment_id,
                       COALESCE(sum(r.samples), 0) AS reported_samples
                FROM hvac.injected_faults AS f
                LEFT JOIN fdd.v_fault_report AS r
                    ON r.equipment_id = f.equipment_id
                   AND r.day BETWEEN f.starts_at::date AND f.ends_at::date
                   AND r.rule = CASE f.rule_family
                        WHEN 'SAT_OUT_OF_RANGE' THEN 'sat_out_of_range'
                        WHEN 'SIMULTANEOUS_HEAT_COOL' THEN 'simultaneous_heat_cool'
                        WHEN 'STUCK_DAMPER' THEN 'stuck_damper'
                        WHEN 'SENSOR_FLATLINE' THEN 'sensor_flatline'
                        WHEN 'DATA_GAP' THEN 'data_gap'
                   END
                WHERE f.rule_family <> 'NULL_VALUE'
                GROUP BY f.fault_id, f.rule_family, f.equipment_id, f.starts_at
                ORDER BY f.starts_at
                """
            )
            print("planted faults the report caught")
            print_table(
                ["fault_id", "rule_family", "equipment_id", "reported_samples"],
                cur.fetchall(),
            )


if __name__ == "__main__":
    main()
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section    
---------------
 1. The report
(1 row)

          rule          | equipment_id |    day     | samples 
------------------------+--------------+------------+---------
 data_gap               | AHU-1        | 2024-01-11 |      24
 stuck_damper           | AHU-3        | 2024-01-16 |      96
 simultaneous_heat_cool | AHU-2        | 2024-01-17 |      16
 stuck_damper           | AHU-3        | 2024-01-17 |      96
 sat_out_of_range       | AHU-1        | 2024-01-18 |      32
 stuck_damper           | AHU-3        | 2024-01-18 |      96
 sat_out_of_range       | AHU-1        | 2024-01-19 |      32
 sensor_flatline        | VAV-A2       | 2024-01-22 |      96
 sensor_flatline        | VAV-A2       | 2024-01-23 |      96
(9 rows)

                  section                   
--------------------------------------------
 2. Planted faults, other than blank values
(1 row)

    fault_id    |      rule_family       | equipment_id | reported_samples 
----------------+------------------------+--------------+------------------
 GAP-AHU1-SAT   | DATA_GAP               | AHU-1        |               24
 STUCK-AHU3-OAD | STUCK_DAMPER           | AHU-3        |              288
 SIMUL-AHU2     | SIMULTANEOUS_HEAT_COOL | AHU-2        |               16
 SAT-AHU1       | SAT_OUT_OF_RANGE       | AHU-1        |               64
 FLAT-VAVA2     | SENSOR_FLATLINE        | VAV-A2       |              192
(5 rows)
```

```text
planted faults the report caught
fault_id       | rule_family            | equipment_id | reported_samples
---------------+------------------------+--------------+-----------------
GAP-AHU1-SAT   | DATA_GAP               | AHU-1        | 24              
STUCK-AHU3-OAD | STUCK_DAMPER           | AHU-3        | 288             
SIMUL-AHU2     | SIMULTANEOUS_HEAT_COOL | AHU-2        | 16              
SAT-AHU1       | SAT_OUT_OF_RANGE       | AHU-1        | 64              
FLAT-VAVA2     | SENSOR_FLATLINE        | VAV-A2       | 192             
(5 rows)
```

## Exercise

Which planted fault is left out of the report, and what is its `fault_id`?

## Answer key

<details>
<summary>Answer key</summary>

NULL-AHU2-MAT. Four mixed-air samples were stored with a blank value. The row exists, so the gap rule does not see a hole, and none of the other rules look at mixed air. A blank and a missing sample are different problems.

```sql
SET client_min_messages TO WARNING;

SELECT fault_id, rule_family, point_id, description
FROM hvac.injected_faults
WHERE rule_family = 'NULL_VALUE';
```

```text
fault_id    | rule_family | point_id  |                                      description                                      
---------------+-------------+-----------+---------------------------------------------------------------------------------------
 NULL-AHU2-MAT | NULL_VALUE  | AHU-2.MAT | Four mixed-air samples stored with a blank value. The row exists; the value does not.
(1 row)
```

</details>

[Course home](../README.md) · [← Day 59](../day059/README.md) · [Capstone](../capstone/README.md) · [Day 61 →](../day061/README.md)

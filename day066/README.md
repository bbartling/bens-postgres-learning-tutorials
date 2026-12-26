# Day 66 — The tables behind Open-FDD

**Module 14 of 16 · Inside Open-FDD's database**  
**Time:** about 50 minutes

[Course home](../README.md) · [← Day 65](../day065/README.md) · [Day 67 →](../day067/README.md)

## Plain English

Module 14 uses Open-FDD's own tables. Install them once, next to the campus:

```bash
python python/setup_openfdd.py
```

It is safe to run again. It rebuilds the `fdd` tables and leaves the `hvac` tables alone.

A fault detection database answers four questions, and there is one table for each.

| Question | Table | One row is |
|---|---|---|
| What is this point? | `fdd.point` | one sensor or command: its equipment, its **role**, its unit |
| What did it read? | the samples | one reading: point, time, value |
| How is the rule tuned here? | `fdd.rule_config` | one saved set of limits for a site or a unit |
| What did the rule say? | `fdd.rule_result` | one verdict: rule, equipment, time window, hours |

The **primary key** tells you what one row means. For a sample it is `(site, point, time)`: one reading per point per instant. For a result it is site, equipment, rule, sensor, window, and the version of the rule and its settings. Run the same hour twice and you replace a row. Change the rule and you add one.

The **role** is the column that makes fault detection portable. The building calls a sensor `AHU-1.SAT`, or `RTU1_DAT_2`, or `B3.F2.SupTmp`. The rule only ever says `discharge_air_temperature`.

A real site keeps its readings in the historian it already has. Open-FDD does not copy them. It reads them through a **view** called `fdd.input_sample`, which joins the reading to its point and converts it to SI units.

## SQL

The script is [`lesson.sql`](lesson.sql). Open it in pgAdmin's Query Tool on `hvac_learning`, or run `psql -d hvac_learning -f lesson.sql`.

```sql
SET client_min_messages TO WARNING;

SELECT '1. What one row means: the primary key of each table' AS section;

SELECT c.relname AS table_name,
       string_agg(a.attname, ', ' ORDER BY k.place) AS primary_key
FROM pg_index AS i
JOIN pg_class AS c ON c.oid = i.indrelid
JOIN pg_namespace AS n ON n.oid = c.relnamespace
CROSS JOIN LATERAL unnest(i.indkey) WITH ORDINALITY AS k(attnum, place)
JOIN pg_attribute AS a ON a.attrelid = c.oid AND a.attnum = k.attnum
WHERE i.indisprimary
  AND n.nspname = 'fdd'
  AND c.relname IN ('point', 'sample', 'rule_config', 'rule_result')
GROUP BY c.relname
ORDER BY c.relname;

SELECT '2. The points of one air handler: name in the building, role in the rules' AS section;

SELECT point_key, role, source_unit, unit
FROM fdd.point
WHERE equipment_id = 'AHU-1'
ORDER BY point_key;

SELECT '3. The same reading, as stored and as a rule sees it' AS section;

SELECT s.point_key, s.ts AT TIME ZONE 'America/Chicago' AS local_time,
       s.value AS stored, p.source_unit,
       round(i.value::numeric, 2) AS rule_sees, p.unit
FROM fdd.sample AS s
JOIN fdd.point AS p USING (site_id, point_key)
JOIN fdd.input_sample AS i USING (site_id, point_key, ts)
WHERE s.point_key IN ('AHU-1.SAT', 'AHU-1.HTG')
  AND s.ts = TIMESTAMPTZ '2024-01-18 09:00 America/Chicago'
ORDER BY s.point_key;
```

## Expected results

From `lesson.sql`:

```text
section                        
------------------------------------------------------
 1. What one row means: the primary key of each table
(1 row)

 table_name  |                                          primary_key                                          
-------------+-----------------------------------------------------------------------------------------------
 point       | site_id, point_key
 rule_config | site_id, rule_id, scope_key, revision
 rule_result | site_id, equipment_id, rule_id, subject_key, window_start, window_end, rule_hash, config_hash
 sample      | site_id, point_key, ts
(4 rows)

                                  section                                  
---------------------------------------------------------------------------
 2. The points of one air handler: name in the building, role in the rules
(1 row)

  point_key  |                    role                    | source_unit |  unit   
-------------+--------------------------------------------+-------------+---------
 AHU-1.CLG   | cooling_valve_position_command             | %           | PERCENT
 AHU-1.FAN   | supply_fan_operating_status                | 0/1         | bool
 AHU-1.HTG   | heating_valve_position_command             | %           | PERCENT
 AHU-1.MAT   | mixed_air_temperature                      | °F          | DEG_C
 AHU-1.OAD   | outdoor_air_intake_damper_position_command | %           | PERCENT
 AHU-1.RAT   | return_air_temperature                     | °F          | DEG_C
 AHU-1.SAT   | discharge_air_temperature                  | °F          | DEG_C
 AHU-1.SATSP | discharge_air_temperature_setpoint         | °F          | DEG_C
(8 rows)

                       section                        
------------------------------------------------------
 3. The same reading, as stored and as a rule sees it
(1 row)

 point_key |     local_time      | stored | source_unit | rule_sees |  unit   
-----------+---------------------+--------+-------------+-----------+---------
 AHU-1.HTG | 2024-01-18 09:00:00 |      0 | %           |      0.00 | PERCENT
 AHU-1.SAT | 2024-01-18 09:00:00 |  67.47 | °F          |     19.71 | DEG_C
(2 rows)
```

## In Open-FDD

The schema file is `sql/fdd/schema/core.sql`. It is short, and the comments explain every column. Every product built on Open-FDD uses the same file, byte for byte, so what you learn here is true on each of them.

## Exercise

Which roles does the campus have, and how many points fill each? Return `role` and `points` for the roles with more than 3 points, most first.

## Answer key

<details>
<summary>Answer key</summary>

The three roles of the ten VAV boxes. This is also the first query to run on a new site: it shows at a glance which rules can work there.

```sql
SET client_min_messages TO WARNING;

SELECT role, count(*) AS points
FROM fdd.point
GROUP BY role
HAVING count(*) > 3
ORDER BY points DESC, role;
```

```text
role                   | points 
-----------------------------------------+--------
 damper_position_command                 |     10
 terminal_unit_discharge_air_temperature |     10
 zone_air_temperature                    |     10
(3 rows)
```

</details>

[Course home](../README.md) · [← Day 65](../day065/README.md) · [Day 67 →](../day067/README.md)

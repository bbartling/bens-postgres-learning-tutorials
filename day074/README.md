# Day 74 — From the bindings to a verdict

**Module 15 of 16 · From RDF and SHACL to tables**  
**Time:** about 50 minutes

[Course home](../README.md) · [← Day 73](../day073/README.md) · [Day 75 →](../day075/README.md)

## Plain English

This is where the whole module arrives. Follow one fault from the sentence to the verdict:

```text
building.ttl        "AHU-1 has point AHU-1.SAT, a supply air temperature sensor"
      |             + the SHACL shape: this rule needs exactly one of those
      v
fdd.rdf_point_bindings      role discharge_air_temperature = AHU-1.SAT, scale 5/9
      |             + the readings of the historian
      v
history             one row per time, one column per role, in SI units
      |             + the rule's SQL
      v
fdd.rule_result     AHU-1, AHU-SATDEV, FAULT, 16.0 hours
```

The step from the bindings to `history` is a `JOIN` and a pivot. Both are old friends. Open-FDD writes that SQL for you: the function `history_insert_sql("AHU-SATDEV")` returns the statement, and the script prints the part that matters.

Look at its `WHERE v.conforms`. That is the inspector's stamp at work. AHU-4 has a perfectly good temperature sensor, and the rule still does not run there, because it cannot be right without a setpoint.

The hours are the same as on Day 68, where the roles came from a plain table. That is the point. **RDF changes how you find the points. It does not change the rule, the readings, or the answer.**

## Python

From the repository root, with the virtual environment active: `python day074/lesson.py`.

```python
"""Day 74. Load a rule's input from the bindings with Open-FDD's own SQL, run the rule, and report every unit."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from open_fdd.rdf_bindings.history_sql import history_insert_sql

from bind_model import bind
from db import connect
from openfdd_run import create_inputs, run_rule
from setup_openfdd import SITE, pack
from text_table import print_table


def main() -> None:
    rules = pack()
    shown = []
    with connect() as conn, conn.cursor() as cur:
        bind(cur, SITE)
        for rule_id in ("AHU-SATDEV", "AHU-SIMUL"):
            load = history_insert_sql(rule_id, samples="fdd.historian")
            if not shown:
                print("Open-FDD's loader only takes units with the stamp:")
                print("   ", next(line.strip() for line in load.splitlines() if "conforms" in line), "\n")
            create_inputs(cur, rules)
            cur.execute(load)
            hours = {row["equipment_id"]: row for row in run_rule(cur, rules, rule_id)}
            cur.execute(
                """SELECT e.equipment_id, v.assessment_status, v.missing_roles
                   FROM fdd.rdf_validation_status AS v JOIN fdd.rdf_equipment AS e USING (site_id, equipment_uri)
                   WHERE v.site_id = %s AND v.computation_id = %s ORDER BY 1""", (SITE, rule_id))
            for equipment, assessment, missing in cur.fetchall():
                row = hours.get(equipment)
                verdict = "NOT ASSESSED" if row is None else "FAULT" if row["fault_hours"] else "PASS"
                shown.append((rule_id, equipment, verdict, "" if row is None else f"{row['fault_hours']:.2f}", missing))
    print_table(["rule", "equipment", "verdict", "fault_hours", "missing"], shown)


if __name__ == "__main__":
    main()
```

## SQL

Run the Python script first: it fills the tables this one reads.

The script is [`lesson.sql`](lesson.sql). Open it in pgAdmin's Query Tool on `hvac_learning`, or run `psql -d hvac_learning -f lesson.sql`.

```sql
SET client_min_messages TO WARNING;

SELECT '1. What the bindings loader does, in one short query' AS section;

SELECT e.equipment_id,
       count(DISTINCT h.timestamp_utc) AS history_rows,
       count(DISTINCT b.role) AS roles_bound
FROM fdd.rdf_point_bindings AS b
JOIN fdd.rdf_equipment AS e USING (site_id, equipment_uri)
JOIN fdd.rdf_validation_status AS v USING (site_id, equipment_uri, computation_id, subject_id)
JOIN fdd.historian AS h USING (site_id, external_ref_id)
WHERE b.site_id = 'campus'
  AND b.computation_id = 'AHU-SATDEV'
  AND v.conforms
GROUP BY e.equipment_id
ORDER BY e.equipment_id;
```

## Expected results

From `lesson.py`:

```text
Open-FDD's loader only takes units with the stamp:
    WHERE b.computation_id = 'AHU-SATDEV' AND v.conforms 

rule       | equipment | verdict      | fault_hours | missing                                                       
-----------+-----------+--------------+-------------+---------------------------------------------------------------
AHU-SATDEV | AHU-1     | FAULT        | 16.00       |                                                               
AHU-SATDEV | AHU-2     | PASS         | 0.00        |                                                               
AHU-SATDEV | AHU-3     | PASS         | 0.00        |                                                               
AHU-SATDEV | AHU-4     | NOT ASSESSED |             | discharge_air_temperature_setpoint                            
AHU-SIMUL  | AHU-1     | PASS         | 0.00        |                                                               
AHU-SIMUL  | AHU-2     | FAULT        | 4.00        |                                                               
AHU-SIMUL  | AHU-3     | PASS         | 0.00        |                                                               
AHU-SIMUL  | AHU-4     | NOT ASSESSED |             | cooling_valve_position_command, heating_valve_position_command
(8 rows)
```

From `lesson.sql`:

```text
section                        
------------------------------------------------------
 1. What the bindings loader does, in one short query
(1 row)

 equipment_id | history_rows | roles_bound 
--------------+--------------+-------------
 AHU-1        |         2016 |           3
 AHU-2        |         2016 |           3
 AHU-3        |         2016 |           3
(3 rows)
```

## In Open-FDD

Open-FDD tests exactly this for all 92 rules: the results through the bindings must equal the results of direct loading, column by column. That is why you can choose freely. Haystack tags, a spreadsheet, or RDF: whatever fills the tables, the rules give the same answer.

## Exercise

Explain AHU-4 to a building owner with one query: its label, how many of its bound points exist for `AHU-SATDEV`, and what is missing. Return `equipment_id`, `points_found` and `missing_roles`.

## Answer key

<details>
<summary>Answer key</summary>

Two points found and one to go. The owner needs one setpoint mapped, not a new sensor.

```sql
SET client_min_messages TO WARNING;

SELECT e.equipment_id,
       count(b.external_ref_id) AS points_found,
       v.missing_roles
FROM fdd.rdf_equipment AS e
JOIN fdd.rdf_validation_status AS v USING (site_id, equipment_uri)
JOIN fdd.rdf_point_bindings AS b USING (site_id, equipment_uri, computation_id)
WHERE e.site_id = 'campus'
  AND e.equipment_id = 'AHU-4'
  AND v.computation_id = 'AHU-SATDEV'
GROUP BY e.equipment_id, v.missing_roles;
```

```text
equipment_id | points_found |           missing_roles            
--------------+--------------+------------------------------------
 AHU-4        |            2 | discharge_air_temperature_setpoint
(1 row)
```

</details>

[Course home](../README.md) · [← Day 73](../day073/README.md) · [Day 75 →](../day075/README.md)

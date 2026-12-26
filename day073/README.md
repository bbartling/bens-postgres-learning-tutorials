# Day 73 — From the building model to the tables

**Module 15 of 16 · From RDF and SHACL to tables**  
**Time:** about 50 minutes

[Course home](../README.md) · [← Day 72](../day072/README.md) · [Day 74 →](../day074/README.md)

## Plain English

Yesterday you typed the rows. Today the building model writes them.

The script reads three files:

* `semantic-models/building.ttl`: the campus, as sentences
* `semantic-models/examples/ahu_missing_setpoint.ttl`: a new unit, AHU-4, whose setpoint was forgotten
* `semantic-models/openfdd_shapes.ttl`: what each rule needs

For every rule and every air handler it counts the points that fill each role, and compares the count with the shape. Then it writes the three tables. The code is `python/bind_model.py`, about eighty lines, and worth reading once.

At the end it asks `pyshacl`, an independent SHACL validator, the same question. Both must name the same broken unit. A homemade check that agrees with the standard tool is one you can trust.

Notice what happens to AHU-4. For `AHU-SATDEV` it lacks a setpoint. For `AHU-SIMUL` it lacks both valves. It is not dropped, and nothing crashes. It is on the list with a reason. **That list is the to-do list for whoever maps the building.**

The SQL reads the tables, so run the Python script first.

## Python

From the repository root, with the virtual environment active: `python day073/lesson.py`.

```python
"""Day 73. Fill the binding tables from the building model, and check the verdict with pyshacl."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from pyshacl import validate
from rdflib import RDFS, Graph

from bind_model import MODEL, NEW_UNIT, SH, SHAPES, bind
from db import connect
from setup_openfdd import SITE


def main() -> None:
    with connect() as conn, conn.cursor() as cur:
        bind(cur, SITE)
        cur.execute("SELECT count(*) FROM fdd.rdf_equipment WHERE site_id = %s", (SITE,))
        print("air handlers in the model:", cur.fetchone()[0])
        cur.execute("SELECT count(*) FROM fdd.rdf_point_bindings WHERE site_id = %s", (SITE,))
        print("binding rows:", cur.fetchone()[0])
        cur.execute(
            """SELECT DISTINCT e.equipment_id FROM fdd.rdf_validation_status AS v
               JOIN fdd.rdf_equipment AS e USING (site_id, equipment_uri)
               WHERE v.site_id = %s AND NOT v.conforms ORDER BY 1""", (SITE,))
        ours = [row[0] for row in cur.fetchall()]

    model = Graph().parse(MODEL, format="turtle").parse(NEW_UNIT, format="turtle")
    conforms, report, _ = validate(model, shacl_graph=Graph().parse(SHAPES, format="turtle"))
    theirs = sorted({str(model.value(unit, RDFS.label)) for unit in report.objects(None, SH.focusNode)})
    print("not ready, our count:", ours)
    print("not ready, pyshacl:  ", theirs)
    print("agree:", ours == theirs and not conforms)


if __name__ == "__main__":
    main()
```

## SQL

Run the Python script first: it fills the tables this one reads.

The script is [`lesson.sql`](lesson.sql). Open it in pgAdmin's Query Tool on `hvac_learning`, or run `psql -d hvac_learning -f lesson.sql`.

```sql
SET client_min_messages TO WARNING;

SELECT '1. Ready or not, per rule' AS section;

SELECT computation_id AS rule,
       count(*) FILTER (WHERE conforms) AS ready,
       count(*) FILTER (WHERE NOT conforms) AS not_ready
FROM fdd.rdf_validation_status
WHERE site_id = 'campus'
GROUP BY computation_id
ORDER BY computation_id;

SELECT '2. The to-do list' AS section;

SELECT e.equipment_id, v.computation_id AS rule, v.reason_code, v.missing_roles
FROM fdd.rdf_validation_status AS v
JOIN fdd.rdf_equipment AS e USING (site_id, equipment_uri)
WHERE v.site_id = 'campus' AND NOT v.conforms
ORDER BY e.equipment_id, v.computation_id;

SELECT '3. The binding of one rule on one unit' AS section;

SELECT b.role, b.is_required, b.external_ref_id, b.target_si_unit, round(b.si_scale::numeric, 4) AS si_scale
FROM fdd.rdf_point_bindings AS b
JOIN fdd.rdf_equipment AS e USING (site_id, equipment_uri)
WHERE b.site_id = 'campus' AND e.equipment_id = 'AHU-1' AND b.computation_id = 'AHU-SATDEV'
ORDER BY b.role;
```

## Expected results

From `lesson.py`:

```text
air handlers in the model: 4
binding rows: 24
not ready, our count: ['AHU-4']
not ready, pyshacl:   ['AHU-4']
agree: True
```

From `lesson.sql`:

```text
section          
---------------------------
 1. Ready or not, per rule
(1 row)

    rule    | ready | not_ready 
------------+-------+-----------
 AHU-SATDEV |     3 |         1
 AHU-SIMUL  |     3 |         1
(2 rows)

      section      
-------------------
 2. The to-do list
(1 row)

 equipment_id |    rule    |      reason_code      |                         missing_roles                          
--------------+------------+-----------------------+----------------------------------------------------------------
 AHU-4        | AHU-SATDEV | MISSING_REQUIRED_ROLE | discharge_air_temperature_setpoint
 AHU-4        | AHU-SIMUL  | MISSING_REQUIRED_ROLE | cooling_valve_position_command, heating_valve_position_command
(2 rows)

                section                 
----------------------------------------
 3. The binding of one rule on one unit
(1 row)

                role                | is_required | external_ref_id | target_si_unit | si_scale 
------------------------------------+-------------+-----------------+----------------+----------
 discharge_air_temperature          | t           | AHU-1.SAT       | DEG_C          |   0.5556
 discharge_air_temperature_setpoint | t           | AHU-1.SATSP     | DEG_C          |   0.5556
 supply_fan_operating_status        | f           | AHU-1.FAN       | bool           |   1.0000
(3 rows)
```

## In Open-FDD

Open-FDD's importer is `open_fdd/rdf_bindings/ingest.py`. It uses Shifty to evaluate the shapes, and it replaces one site's rows in a single transaction. A reader sees either the old model or the new one, never half of each.

## Exercise

Which historian names does `AHU-SIMUL` read on AHU-2? Return `role` and `external_ref_id`, sorted by role. Leave out roles without a point.

## Answer key

<details>
<summary>Answer key</summary>

Three names. If a contractor renames one of them, the reading stops, and the fix is one label in the model.

```sql
SET client_min_messages TO WARNING;

SELECT b.role, b.external_ref_id
FROM fdd.rdf_point_bindings AS b
JOIN fdd.rdf_equipment AS e USING (site_id, equipment_uri)
WHERE b.site_id = 'campus'
  AND e.equipment_id = 'AHU-2'
  AND b.computation_id = 'AHU-SIMUL'
  AND b.external_ref_id IS NOT NULL
ORDER BY b.role;
```

```text
role              | external_ref_id 
--------------------------------+-----------------
 cooling_valve_position_command | AHU-2.CLG
 heating_valve_position_command | AHU-2.HTG
 supply_fan_operating_status    | AHU-2.FAN
(3 rows)
```

</details>

[Course home](../README.md) · [← Day 72](../day072/README.md) · [Day 74 →](../day074/README.md)

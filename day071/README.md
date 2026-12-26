# Day 71 — A SHACL shape is a table definition

**Module 15 of 16 · From RDF and SHACL to tables**  
**Time:** about 50 minutes

[Course home](../README.md) · [← Day 70](../day070/README.md) · [Day 72 →](../day072/README.md)

## Plain English

RDF lets you say anything. A rule needs exactly three things. Something has to stand between them and say: "for this rule, an air handler must have one supply temperature and one setpoint." That something is a **SHACL shape**.

Here is the heart of a shape, and next to it the table it describes:

| In the shape | Means | In a table |
|---|---|---|
| `sh:targetClass brick:AHU` | this is about air handlers | one **row** per air handler |
| `sh:name "discharge_air_temperature"` | the role | the **column** name |
| `sh:class brick:Supply_Air_Temperature_Sensor` | which points may fill it | what goes in the cell |
| `sh:qualifiedMinCount 1` | must be there | `NOT NULL` |
| `sh:qualifiedMinCount 0` | nice to have | the cell may be empty |
| `sh:qualifiedMaxCount 1` | never two | one cell, one value |

Once you see that, SHACL stops being strange. **A shape is a `CREATE TABLE` for facts that are not in a table yet.** Read it, and you know which columns the rule wants and which ones may be blank.

There is one difference in how they fail. A table refuses a bad row at the door. SHACL lets you keep the incomplete model and hands you a report: this unit, this rule, this role is missing. For a real building that is much better. A new air handler is always incomplete at first, and you want it on the list, not rejected.

The Python script reads the shape file and prints the table each rule asks for. The SQL creates one of them by hand and lets a bad row knock on the door.

## SQL

The script is [`lesson.sql`](lesson.sql). Open it in pgAdmin's Query Tool on `hvac_learning`, or run `psql -d hvac_learning -f lesson.sql`.

```sql
SET client_min_messages TO WARNING;

DROP TABLE IF EXISTS lab.ahu_satdev_needs;

-- Written from ex:RuleAhuSatdev in semantic-models/openfdd_shapes.ttl.
CREATE TABLE lab.ahu_satdev_needs (
    equipment                         text PRIMARY KEY,
    discharge_air_temperature          text NOT NULL,   -- qualifiedMinCount 1
    discharge_air_temperature_setpoint text NOT NULL,   -- qualifiedMinCount 1
    supply_fan_operating_status        text             -- qualifiedMinCount 0
);

INSERT INTO lab.ahu_satdev_needs VALUES ('AHU-1', 'AHU-1.SAT', 'AHU-1.SATSP', 'AHU-1.FAN');

DROP TABLE IF EXISTS lab.refused;
CREATE TABLE lab.refused (what text, because text);

DO $$
DECLARE why text;
BEGIN
    INSERT INTO lab.ahu_satdev_needs VALUES ('AHU-4', 'AHU-4.SAT', NULL, 'AHU-4.FAN');
EXCEPTION WHEN not_null_violation THEN
    GET STACKED DIAGNOSTICS why = COLUMN_NAME;
    INSERT INTO lab.refused VALUES ('AHU-4', why || ' is required');
END $$;

SELECT '1. The unit that has everything' AS section;

SELECT * FROM lab.ahu_satdev_needs;

SELECT '2. The unit the table refused' AS section;

SELECT * FROM lab.refused;
```

## Python

From the repository root, with the virtual environment active: `python day071/lesson.py`.

```python
"""Day 71. Read the SHACL shapes and print the table that each rule asks for."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from bind_model import read_shapes


def main() -> None:
    for rule, slots in read_shapes().items():
        table = "needs_" + rule.lower().replace("-", "_")
        print(f"-- {rule}")
        print(f"CREATE TABLE {table} (")
        print("    equipment text PRIMARY KEY,")
        lines = [f"    {slot.role} text{' NOT NULL' if slot.at_least else ''}" for slot in slots]
        print(",\n".join(lines))
        print(");\n")


if __name__ == "__main__":
    main()
```

## Expected results

From `lesson.sql`:

```text
section             
---------------------------------
 1. The unit that has everything
(1 row)

 equipment | discharge_air_temperature | discharge_air_temperature_setpoint | supply_fan_operating_status 
-----------+---------------------------+------------------------------------+-----------------------------
 AHU-1     | AHU-1.SAT                 | AHU-1.SATSP                        | AHU-1.FAN
(1 row)

            section            
-------------------------------
 2. The unit the table refused
(1 row)

 what  |                    because                     
-------+------------------------------------------------
 AHU-4 | discharge_air_temperature_setpoint is required
(1 row)
```

From `lesson.py`:

```text
-- AHU-SATDEV
CREATE TABLE needs_ahu_satdev (
    equipment text PRIMARY KEY,
    discharge_air_temperature text NOT NULL,
    discharge_air_temperature_setpoint text NOT NULL,
    supply_fan_operating_status text
);

-- AHU-SIMUL
CREATE TABLE needs_ahu_simul (
    equipment text PRIMARY KEY,
    cooling_valve_position_command text NOT NULL,
    heating_valve_position_command text NOT NULL,
    supply_fan_operating_status text
);
```

## In Open-FDD

Open-FDD ships a shape for each of its 92 rules. They are generated from the rule catalog, so a rule and its shape cannot drift apart. The lesson's shapes are cut down and use this course's Brick classes. The shipped ones look for roles on Haystack-style equipment.

## Exercise

Which roles must an air handler have for `AHU-SIMUL`? Answer from `semantic-models/openfdd_shapes.ttl`. Then write it as a one-row query: list the required roles in one text column named `required_roles`, separated by commas, in alphabetical order.

## Answer key

<details>
<summary>Answer key</summary>

Two required roles. The fan status has `qualifiedMinCount 0`, so it is optional in the shape, although the rule itself is INCONCLUSIVE without any proof that the unit runs.

```sql
SET client_min_messages TO WARNING;

SELECT string_agg(role, ', ' ORDER BY role) AS required_roles
FROM (VALUES ('heating_valve_position_command', 1),
             ('cooling_valve_position_command', 1),
             ('supply_fan_operating_status', 0)) AS shape(role, min_count)
WHERE min_count >= 1;
```

```text
required_roles                         
----------------------------------------------------------------
 cooling_valve_position_command, heating_valve_position_command
(1 row)
```

</details>

[Course home](../README.md) · [← Day 70](../day070/README.md) · [Day 72 →](../day072/README.md)

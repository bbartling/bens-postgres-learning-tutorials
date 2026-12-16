# Day 45 — Check the model with SHACL

**Module 9 of 12 · Semantic building models**  
**Time:** about 50 minutes

[Course home](../README.md) · [← Day 44](../day044/README.md) · [Day 46 →](../day046/README.md)

## Plain English

SHACL is a set of rules about a graph. "Every AHU has at least one supply-air temperature sensor" is a shape. A validator walks the graph and reports which individuals break the rule. It is a spell-check for the model, run before you trust a mapping table built from that model.

`semantic-models/shapes.ttl` has two shapes. Air handlers need a supply sensor. VAV boxes need a zone sensor. `pyshacl` runs them. The campus file conforms. `examples/ahu_missing_sat.ttl` is an air handler with only a return sensor, and it does not conform. The message is the one written on the shape.

`sh:qualifiedMinCount` is what makes the rule say "at least one of the points is a supply sensor" rather than "every point is a supply sensor." An AHU has many points. A naive `sh:class` on `brick:hasPoint` would reject the return sensor. The qualification is the difference.

The SQL below asks the same question of the tables: AHUs with no supply-air point. The campus has none. The broken AHU is not in the database. It lives only in the example file, which is where a bad model should be caught.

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

SELECT '1. AHUs in the database with no supply-air point' AS section;

SELECT e.equipment_id
FROM hvac.equipment AS e
WHERE e.equipment_type = 'AHU'
  AND NOT EXISTS (
      SELECT 1
      FROM hvac.points AS p
      WHERE p.equipment_id = e.equipment_id
        AND p.kind = 'supply_air_temp'
  )
ORDER BY e.equipment_id;
```

## Python

From the repository root, with the virtual environment active, run `py day045\\lesson.py`. On macOS or Linux, run `python day045/lesson.py`.

```python
"""Lesson script. Run from anywhere. The path below finds the repository root."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from pyshacl import validate


def messages(report: str) -> None:
    for line in report.splitlines():
        stripped = line.strip()
        if stripped.startswith("Conforms:") or stripped.startswith("Message:"):
            print(stripped)


def main() -> None:
    shapes = str(ROOT / "semantic-models" / "shapes.ttl")
    campus_ok, _, campus_text = validate(
        str(ROOT / "semantic-models" / "building.ttl"),
        shacl_graph=shapes,
        inference="none",
    )
    broken_ok, _, broken_text = validate(
        str(ROOT / "semantic-models" / "examples" / "ahu_missing_sat.ttl"),
        shacl_graph=shapes,
        inference="none",
    )
    print(f"campus_conforms {campus_ok}")
    messages(campus_text)
    print(f"broken_conforms {broken_ok}")
    messages(broken_text)


if __name__ == "__main__":
    main()
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section                      
--------------------------------------------------
 1. AHUs in the database with no supply-air point
(1 row)

 equipment_id 
--------------
(0 rows)
```

```text
campus_conforms True
Conforms: True
broken_conforms False
Conforms: False
Message: Each AHU needs at least one supply air temperature sensor.
```

## Exercise

Add a supply-air sensor to the broken example in memory and validate again. Do not edit the file. The answer script adds the triples and prints whether the repaired graph conforms.

## Answer key

<details>
<summary>Answer key</summary>

The repaired graph conforms. The file on disk is still broken, which is what you want. The example should keep failing until someone fixes the model on purpose.

```sql
SET client_min_messages TO WARNING;

SELECT count(*) AS ahus_missing_supply_in_the_database
FROM hvac.equipment AS e
WHERE e.equipment_type = 'AHU'
  AND NOT EXISTS (
      SELECT 1
      FROM hvac.points AS p
      WHERE p.equipment_id = e.equipment_id
        AND p.kind = 'supply_air_temp'
  );
```

```text
ahus_missing_supply_in_the_database 
-------------------------------------
                                   0
(1 row)
```

```python
"""Lesson script. Run from anywhere. The path below finds the repository root."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from rdflib import Graph, URIRef
from rdflib.namespace import RDF
from pyshacl import validate

BRICK_AHU = URIRef("https://brickschema.org/schema/Brick#AHU")
BRICK_SAT = URIRef("https://brickschema.org/schema/Brick#Supply_Air_Temperature_Sensor")
EX = "https://example.org/training-campus#"


def main() -> None:
    graph = Graph()
    graph.parse(ROOT / "semantic-models" / "examples" / "ahu_missing_sat.ttl")
    graph.add((URIRef(EX + "AHU9_SAT"), RDF.type, BRICK_SAT))
    graph.add((URIRef(EX + "AHU9"), URIRef("https://brickschema.org/schema/Brick#hasPoint"), URIRef(EX + "AHU9_SAT")))
    ok, _, _ = validate(graph, shacl_graph=str(ROOT / "semantic-models" / "shapes.ttl"), inference="none")
    print(f"repaired_conforms {ok}")
    # Silence unused constant if a reader wonders why AHU is imported.
    assert BRICK_AHU


if __name__ == "__main__":
    main()
```

```text
repaired_conforms True
```

</details>

[Course home](../README.md) · [← Day 44](../day044/README.md) · [Day 46 →](../day046/README.md)

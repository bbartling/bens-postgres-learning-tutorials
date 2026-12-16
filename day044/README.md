# Day 44 — Ask the model with SPARQL

**Module 9 of 12 · Semantic building models**  
**Time:** about 45 minutes

[Course home](../README.md) · [← Day 43](../day043/README.md) · [Day 45 →](../day045/README.md)

## Plain English

SPARQL is the query language for a graph. `SELECT` still means "give me a table." `WHERE` is a sentence with blanks. A variable starts with `?`. Each way the blanks can be filled becomes a row.

The query in `semantic-models/queries/ahu_supply_sensors.rq` says: an air handler has a point, that point is a supply-air temperature sensor, and both have labels. The labels are the historian names. The result is already shaped like a mapping table: `ahu`, `sensor`.

Prefixes in the query are required. `brick:` means nothing until the query says what it expands to. The script loads the query file so the file in the repository is the query you run, not a paraphrase.

This result is not in PostgreSQL yet. Day 46 puts it there. Today, read it as a table that came from sentences.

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

SELECT '1. The same mapping, asked of the tables' AS section;

SELECT e.equipment_id AS ahu,
       p.point_id AS sensor
FROM hvac.equipment AS e
JOIN hvac.points AS p ON p.equipment_id = e.equipment_id
WHERE e.equipment_type = 'AHU'
  AND p.kind = 'supply_air_temp'
ORDER BY ahu;
```

## Python

From the repository root, with the virtual environment active, run `py day044\\lesson.py`. On macOS or Linux, run `python day044/lesson.py`.

```python
"""Lesson script. Run from anywhere. The path below finds the repository root."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from rdflib import Graph

from text_table import print_table


def main() -> None:
    graph = Graph()
    graph.parse(ROOT / "semantic-models" / "building.ttl")
    query = (ROOT / "semantic-models" / "queries" / "ahu_supply_sensors.rq").read_text(encoding="utf-8")
    rows = [(str(row.ahu), str(row.sensor)) for row in graph.query(query)]
    print_table(["ahu", "sensor"], rows)


if __name__ == "__main__":
    main()
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section                  
------------------------------------------
 1. The same mapping, asked of the tables
(1 row)

  ahu  |  sensor   
-------+-----------
 AHU-1 | AHU-1.SAT
 AHU-2 | AHU-2.SAT
 AHU-3 | AHU-3.SAT
(3 rows)
```

```text
ahu   | sensor   
------+----------
AHU-1 | AHU-1.SAT
AHU-2 | AHU-2.SAT
AHU-3 | AHU-3.SAT
(3 rows)
```

## Exercise

How many supply-air temperature sensors are in the graph? One per AHU.

## Answer key

<details>
<summary>Answer key</summary>

Three. AHU-1.SAT, AHU-2.SAT, and AHU-3.SAT.

```sql
SET client_min_messages TO WARNING;

SELECT count(*) AS supply_sensors
FROM hvac.points
WHERE kind = 'supply_air_temp';
```

```text
supply_sensors 
----------------
              3
(1 row)
```

```python
"""Lesson script. Run from anywhere. The path below finds the repository root."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from rdflib import Graph


def main() -> None:
    graph = Graph()
    graph.parse(ROOT / "semantic-models" / "building.ttl")
    query = """
        PREFIX brick: <https://brickschema.org/schema/Brick#>
        SELECT (count(?sensor) AS ?n) WHERE {
            ?sensor a brick:Supply_Air_Temperature_Sensor .
        }
    """
    row = list(graph.query(query))[0]
    print(f"supply_sensors {int(row.n)}")


if __name__ == "__main__":
    main()
```

```text
supply_sensors 3
```

</details>

[Course home](../README.md) · [← Day 43](../day043/README.md) · [Day 45 →](../day045/README.md)

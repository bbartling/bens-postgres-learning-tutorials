# Day 42 — Brick classes for this campus

**Module 9 of 12 · Semantic building models**  
**Time:** about 50 minutes

[Course home](../README.md) · [← Day 41](../day041/README.md) · [Day 43 →](../day043/README.md)

## Plain English

Brick Schema is a shared vocabulary for building equipment and points. This course uses class names from Brick 1.4.4. The prefix `brick:` is short for `https://brickschema.org/schema/Brick#`. Writing `brick:AHU` and writing the full address are the same sentence.

A point's class is the role, not the vendor's trend name. `AHU-1.SAT` is a local name. `brick:Supply_Air_Temperature_Sensor` is the role. Fault rules want the role. The historian stores the local name. You keep both.

Brick 1.4.4 names the valve commands `Heating_Command` and `Cooling_Command`. Older notes you may have seen say `Heating_Valve_Command`. That name is not in this release. The class list in `python/campus.py` was checked against the 1.4.4 file. If a later Brick release renames a class, the Turtle file should change in one place and be regenerated.

The script lists each piece of equipment, its Brick class, and how many points hang off it with `brick:hasPoint`.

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

SELECT '1. Point classes stored on the table' AS section;

SELECT brick_class, count(*) AS points
FROM hvac.points
GROUP BY brick_class
ORDER BY brick_class;
```

## Python

From the repository root, with the virtual environment active, run `py day042\\lesson.py`. On macOS or Linux, run `python day042/lesson.py`.

```python
"""Lesson script. Run from anywhere. The path below finds the repository root."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from rdflib import Graph

from text_table import print_table


def short_class(term: str) -> str:
    text = str(term)
    if "#" in text:
        return text.rsplit("#", 1)[1]
    return text


def main() -> None:
    graph = Graph()
    graph.parse(ROOT / "semantic-models" / "building.ttl")
    rows = graph.query(
        """
        PREFIX brick: <https://brickschema.org/schema/Brick#>
        PREFIX rdfs: <http://www.w3.org/2000/01/rdf-schema#>
        SELECT ?equip_label ?class (count(?point) AS ?points) WHERE {
            ?equip a ?class ;
                   rdfs:label ?equip_label ;
                   brick:hasPoint ?point .
            FILTER NOT EXISTS { ?equip brick:isPointOf ?owner }
            FILTER(STRSTARTS(STR(?class), STR(brick:)))
        }
        GROUP BY ?equip_label ?class
        ORDER BY ?equip_label
        """
    )
    table = [(str(row.equip_label), short_class(row["class"]), int(row.points)) for row in rows]
    print_table(["equipment", "brick_class", "points"], table)


if __name__ == "__main__":
    main()
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section                
--------------------------------------
 1. Point classes stored on the table
(1 row)

               brick_class               | points 
-----------------------------------------+--------
 Chilled_Water_Return_Temperature_Sensor |      1
 Chilled_Water_Supply_Temperature_Sensor |      1
 Cooling_Command                         |      3
 Damper_Position_Command                 |     13
 Discharge_Air_Temperature_Sensor        |     10
 Fan_On_Off_Status                       |      3
 Heating_Command                         |      3
 Hot_Water_Return_Temperature_Sensor     |      1
 Hot_Water_Supply_Temperature_Sensor     |      1
 Mixed_Air_Temperature_Sensor            |      3
 Outside_Air_Temperature_Sensor          |      1
 Return_Air_Temperature_Sensor           |      3
 Run_Status                              |      2
 Supply_Air_Temperature_Sensor           |      3
 Supply_Air_Temperature_Setpoint         |      3
 Zone_Air_Temperature_Sensor             |     10
(16 rows)
```

```text
equipment | brick_class             | points
----------+-------------------------+-------
AHU-1     | AHU                     | 8     
AHU-2     | AHU                     | 8     
AHU-3     | AHU                     | 8     
BLR-1     | Boiler                  | 3     
CH-1      | Chiller                 | 3     
SITE      | Weather_Station         | 1     
VAV-A1    | Variable_Air_Volume_Box | 3     
VAV-A2    | Variable_Air_Volume_Box | 3     
VAV-A3    | Variable_Air_Volume_Box | 3     
VAV-A4    | Variable_Air_Volume_Box | 3     
VAV-A5    | Variable_Air_Volume_Box | 3     
VAV-A6    | Variable_Air_Volume_Box | 3     
VAV-B1    | Variable_Air_Volume_Box | 3     
VAV-B2    | Variable_Air_Volume_Box | 3     
VAV-B3    | Variable_Air_Volume_Box | 3     
VAV-B4    | Variable_Air_Volume_Box | 3     
(16 rows)
```

## Exercise

How many `brick:Zone_Air_Temperature_Sensor` individuals are in the Turtle file?

## Answer key

<details>
<summary>Answer key</summary>

Ten. One zone sensor on each VAV. The air handlers do not carry a zone sensor. Their temperature point is supply air.

```sql
SET client_min_messages TO WARNING;

SELECT count(*) AS zone_sensors
FROM hvac.points
WHERE brick_class = 'Zone_Air_Temperature_Sensor';
```

```text
zone_sensors 
--------------
           10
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
    count = 0
    for row in graph.query(
        """
        PREFIX brick: <https://brickschema.org/schema/Brick#>
        SELECT ?sensor WHERE { ?sensor a brick:Zone_Air_Temperature_Sensor }
        """
    ):
        count += 1
    print(f"zone_sensors {count}")


if __name__ == "__main__":
    main()
```

```text
zone_sensors 10
```

</details>

[Course home](../README.md) · [← Day 41](../day041/README.md) · [Day 43 →](../day043/README.md)

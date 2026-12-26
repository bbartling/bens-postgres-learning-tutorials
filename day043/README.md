# Day 43 — ASHRAE 223P beside Brick

**Module 9 of 12 · Semantic building models**  
**Time:** about 45 minutes

[Course home](../README.md) · [← Day 42](../day042/README.md) · [Day 44 →](../day044/README.md)

## Plain English

ASHRAE 223P is a standard for representing building systems as a semantic model. Brick and 223P are related and they are not the same file. Brick, in the way this course uses it, hangs points on equipment with `brick:hasPoint`. 223P hangs properties on equipment with `s223:hasProperty`, and a full model also describes connections, the medium in the duct or pipe, and the quantity being observed.

`semantic-models/223p-sketch.ttl` is a teaching sketch of that idea for AHU-1. It uses classes that are in the public namespace `http://data.ashrae.org/standard223#`: `Equipment`, `QuantifiableObservableProperty`, `ActuatableProperty`, and the relation `hasProperty`. It is not a validated 223P model. It has no connections and no quantity kinds. The public documentation is at [docs.open223.info](https://docs.open223.info/).

Read the sketch next to the Brick sentences for the same air handler. The equipment is still AHU-1. The supply temperature is still a property of that equipment. The predicate changed. Day 46 will show why the predicate matters less than having a table at the end.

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

SELECT '1. Brick roles for the same air handler' AS section;

SELECT point_id, brick_class
FROM hvac.points
WHERE equipment_id = 'AHU-1'
  AND point_id IN ('AHU-1.SAT', 'AHU-1.CLG')
ORDER BY point_id;
```

## Python

From the repository root, with the virtual environment active, run `py day043\\lesson.py`. On macOS or Linux, run `python day043/lesson.py`.

```python
"""Lesson script. Run from anywhere. The path below finds the repository root."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from rdflib import Graph
from rdflib.namespace import RDF, RDFS

from text_table import print_table

S223 = "http://data.ashrae.org/standard223#"


def local(term: str) -> str:
    text = str(term)
    if "#" in text:
        return text.rsplit("#", 1)[1]
    return text


def main() -> None:
    graph = Graph()
    graph.parse(ROOT / "semantic-models" / "223p-sketch.ttl")
    print(f"triples {len(graph)}")
    rows = []
    for subject in sorted(graph.subjects(RDF.type, None), key=str):
        for kind in graph.objects(subject, RDF.type):
            label = graph.value(subject, RDFS.label)
            rows.append((str(label) if label else "", local(kind)))
    rows.sort()
    print_table(["label", "s223_class"], rows)


if __name__ == "__main__":
    main()
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section                 
-----------------------------------------
 1. Brick roles for the same air handler
(1 row)

 point_id  |          brick_class          
-----------+-------------------------------
 AHU-1.CLG | Cooling_Command
 AHU-1.SAT | Supply_Air_Temperature_Sensor
(2 rows)
```

```text
triples 10
label     | s223_class                    
----------+-------------------------------
AHU-1     | Equipment                     
AHU-1.CLG | ActuatableProperty            
AHU-1.SAT | QuantifiableObservableProperty
(3 rows)
```

## Exercise

How many individuals in the sketch have type `s223:Equipment`? The sketch is intentionally small.

## Answer key

<details>
<summary>Answer key</summary>

One. The sketch only types AHU-1 as equipment. The two properties are not equipment.

```sql
SET client_min_messages TO WARNING;

SELECT count(*) AS ahu1_points_in_the_sql_question
FROM hvac.points
WHERE point_id IN ('AHU-1.SAT', 'AHU-1.CLG');
```

```text
ahu1_points_in_the_sql_question 
---------------------------------
                               2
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

S223_EQUIPMENT = URIRef("http://data.ashrae.org/standard223#Equipment")


def main() -> None:
    graph = Graph()
    graph.parse(ROOT / "semantic-models" / "223p-sketch.ttl")
    count = len(list(graph.subjects(RDF.type, S223_EQUIPMENT)))
    print(f"equipment {count}")


if __name__ == "__main__":
    main()
```

```text
equipment 1
```

</details>

[Course home](../README.md) · [← Day 42](../day042/README.md) · [Day 44 →](../day044/README.md)

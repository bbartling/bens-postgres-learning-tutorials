# Day 41 — Sentences about equipment

**Module 9 of 12 · Semantic building models**  
**Time:** about 45 minutes

[Course home](../README.md) · [← Day 40](../day040/README.md) · [Day 42 →](../day042/README.md)

## Plain English

RDF is a pile of short sentences. Each sentence has a subject, a predicate, and an object. "AHU-1 is an air handler" is one sentence. "AHU-1 has point AHU-1.SAT" is another. Turtle is a text format for those sentences. It is readable enough to put in a repository and diff when a point is added.

The file `semantic-models/building.ttl` was generated from the same Python description as the CSVs. The labels on the equipment match `equipment_id`. The labels on the points match `point_id`. That match is the whole bridge. A graph that uses a different name than the historian is a graph you cannot join.

`rdflib` reads the file into a graph. The script counts the sentences and lists the air handlers. You are not approving a philosophy. You are checking that the file and the table name the same three AHUs.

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

SELECT '1. The same air handlers, from the table' AS section;

SELECT equipment_id
FROM hvac.equipment
WHERE equipment_type = 'AHU'
ORDER BY equipment_id;
```

## Python

From the repository root, with the virtual environment active, run `py day041\\lesson.py`. On macOS or Linux, run `python day041/lesson.py`.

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
    print(f"triples {len(graph)}")
    rows = graph.query(
        """
        PREFIX brick: <https://brickschema.org/schema/Brick#>
        PREFIX rdfs: <http://www.w3.org/2000/01/rdf-schema#>
        SELECT ?label WHERE {
            ?equip a brick:AHU ;
                   rdfs:label ?label .
        }
        ORDER BY ?label
        """
    )
    print_table(["ahu"], [(str(row.label),) for row in rows])


if __name__ == "__main__":
    main()
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section                  
------------------------------------------
 1. The same air handlers, from the table
(1 row)

 equipment_id 
--------------
 AHU-1
 AHU-2
 AHU-3
(3 rows)
```

```text
triples 379
ahu  
-----
AHU-1
AHU-2
AHU-3
(3 rows)
```

## Exercise

Count individuals in the Turtle file whose type is `brick:Variable_Air_Volume_Box`.

## Answer key

<details>
<summary>Answer key</summary>

Ten VAV boxes, the same ten rows as `equipment_type = 'VAV'`.

```sql
SET client_min_messages TO WARNING;

SELECT count(*) AS vavs
FROM hvac.equipment
WHERE equipment_type = 'VAV';
```

```text
vavs 
------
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
    count = len(list(graph.query(
        """
        PREFIX brick: <https://brickschema.org/schema/Brick#>
        SELECT ?vav WHERE { ?vav a brick:Variable_Air_Volume_Box }
        """
    )))
    print(f"vavs {count}")


if __name__ == "__main__":
    main()
```

```text
vavs 10
```

</details>

[Course home](../README.md) · [← Day 40](../day040/README.md) · [Day 42 →](../day042/README.md)

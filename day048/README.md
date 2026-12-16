# Day 48 — SPARQL results as SQLite tables

**Module 10 of 12 · Graph-to-table engineering**  
**Time:** about 50 minutes

[Course home](../README.md) · [← Day 47](../day047/README.md) · [Day 49 →](../day049/README.md)

## Plain English

Some questions are not a shape. "What is the label of each AHU's supply sensor?" is a SPARQL `SELECT`. Shifty's `add_query_table` turns that `SELECT` into a SQLite table. Each selected variable becomes a column. Each solution becomes a row. A variable with no value becomes NULL. The [advanced result-database page](https://shifty.gtf.fyi/experimental/result-database/advanced.html) documents this, and it is marked experimental there.

`graph_mode="data"` means the query sees the data file you pass to `refresh`, not the shapes. Declare prefixes inside the query. Shifty does not inherit them from the Turtle file.

Values are stored as N-Triples text. A label comes back as `"AHU-1"`, quotes included. An IRI comes back as `<https://...>`. `python/rdf_terms.py` strips a plain literal. You have to do that before the text will equal `point_id`. The script prints the raw cells and the stripped cells so the quotes are not a surprise at midnight.

`refresh` replaces the rows. It does not append. Call it again when the file changes. Day 50 does that on purpose.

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

SELECT '1. What the extract is for, asked in SQL' AS section;

SELECT e.equipment_id AS ahu,
       p.point_id AS sensor
FROM hvac.equipment AS e
JOIN hvac.points AS p ON p.equipment_id = e.equipment_id
WHERE e.equipment_type = 'AHU'
  AND p.kind = 'supply_air_temp'
ORDER BY ahu;
```

## Python

From the repository root, with the virtual environment active, run `py day048\\lesson.py`. On macOS or Linux, run `python day048/lesson.py`. The same script is saved at `shifty-labs/lab48_query_table.py`.

```python
"""Lesson script. Run from anywhere. The path below finds the repository root."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from shifty.experimental.result_database import ResultDatabase

from rdf_terms import literal_text
from text_table import print_table

QUERY = """
PREFIX brick: <https://brickschema.org/schema/Brick#>
PREFIX rdfs: <http://www.w3.org/2000/01/rdf-schema#>
SELECT ?ahu ?sensor WHERE {
    ?ahu_iri a brick:AHU ;
             rdfs:label ?ahu ;
             brick:hasPoint ?sensor_iri .
    ?sensor_iri a brick:Supply_Air_Temperature_Sensor ;
                rdfs:label ?sensor .
}
ORDER BY ?ahu
"""


def main() -> None:
    folder = ROOT / "build" / "shifty"
    folder.mkdir(parents=True, exist_ok=True)
    database_path = folder / "day48.sqlite"
    database_path.unlink(missing_ok=True)
    database = ResultDatabase(database_path)
    database.add_query_table("ahu_supply", QUERY, graph_mode="data")
    database.refresh(str(ROOT / "semantic-models" / "building.ttl"))
    raw = database.connection.execute(
        "SELECT ahu, sensor FROM ahu_supply ORDER BY ahu"
    ).fetchall()
    print("stored N-Triples text")
    print_table(["ahu", "sensor"], raw)
    print("literals stripped")
    print_table(
        ["ahu", "sensor"],
        [(literal_text(ahu), literal_text(sensor)) for ahu, sensor in raw],
    )
    database.close()


if __name__ == "__main__":
    main()
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section                  
------------------------------------------
 1. What the extract is for, asked in SQL
(1 row)

  ahu  |  sensor   
-------+-----------
 AHU-1 | AHU-1.SAT
 AHU-2 | AHU-2.SAT
 AHU-3 | AHU-3.SAT
(3 rows)
```

```text
stored N-Triples text
ahu     | sensor     
--------+------------
"AHU-1" | "AHU-1.SAT"
"AHU-2" | "AHU-2.SAT"
"AHU-3" | "AHU-3.SAT"
(3 rows)
literals stripped
ahu   | sensor   
------+----------
AHU-1 | AHU-1.SAT
AHU-2 | AHU-2.SAT
AHU-3 | AHU-3.SAT
(3 rows)
```

## Exercise

After the Python script runs, the SQLite table `ahu_supply` has one row per AHU. How many rows is that? Answer from the graph, which has one supply sensor on each of three air handlers.

## Answer key

<details>
<summary>Answer key</summary>

Three rows. AHU-3's two-sensor case is in the shape lab, not in the campus query. This query only returns sensors that exist and are labeled.

```sql
SET client_min_messages TO WARNING;

SELECT count(*) AS supply_rows
FROM hvac.points AS p
JOIN hvac.equipment AS e ON e.equipment_id = p.equipment_id
WHERE e.equipment_type = 'AHU'
  AND p.kind = 'supply_air_temp';
```

```text
supply_rows 
-------------
           3
(1 row)
```

</details>

[Course home](../README.md) · [← Day 47](../day047/README.md) · [Day 49 →](../day049/README.md)

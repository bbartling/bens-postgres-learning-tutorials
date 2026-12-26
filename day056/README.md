# Day 56 — A point map for fault rules

**Module 12 of 12 · Final HVAC project**  
**Time:** about 50 minutes

[Course home](../README.md) · [← Day 55](../day055/README.md) · [Day 57 →](../day057/README.md)

## Plain English

A fault rule should name a role. "Supply air temperature" is a role. `AHU-1.SAT` is a name a controls contractor picked. If the rule says `point_id = 'AHU-1.SAT'`, the rule breaks the day someone renames the trend. If the rule says `kind = 'supply_air_temp'`, the rule survives.

`fdd.v_point_map` is that translation, built from the tables you already trust: `hvac.points` joined to `hvac.equipment`. `kind` is the role. `brick_class` is the Brick name for the same role. The rest of this module joins telemetry through this view.

The Python script asks the Turtle file the same question and lands the labels in `fdd.rdf_point_map`. The labels were generated from the same description as the CSV, so the counts match and the classes match. That match is the check. A graph you cannot join to the historian is a diagram, not a mapping.

This is the idea behind a database-native fault tool such as [Open-FDD](https://github.com/bbartling/open-fdd): rules over telemetry, aimed at points by their role. The views in this module are a miniature of that idea for one synthetic campus. They are not an Open-FDD release.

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

CREATE SCHEMA IF NOT EXISTS fdd;

CREATE OR REPLACE VIEW fdd.v_point_map AS
SELECT p.point_id,
       p.equipment_id,
       e.equipment_type,
       e.building_id,
       p.kind,
       p.unit,
       p.brick_class
FROM hvac.points AS p
JOIN hvac.equipment AS e ON e.equipment_id = p.equipment_id;

SELECT '1. How many points the map knows' AS section;

SELECT count(*) AS points
FROM fdd.v_point_map;

SELECT '2. Supply air, by the role, not by a pasted point name' AS section;

SELECT equipment_id, point_id, kind, brick_class
FROM fdd.v_point_map
WHERE kind = 'supply_air_temp'
ORDER BY equipment_id;
```

## Python

From the repository root, with the virtual environment active, run `py day056\\lesson.py`. On macOS or Linux, run `python day056/lesson.py`. Run `lesson.sql` first so `fdd.v_point_map` exists. The script then fills `fdd.rdf_point_map` from the Turtle file.

```python
"""Lesson script. Run from anywhere. The path below finds the repository root."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from rdflib import Graph

from db import connect
from text_table import print_table

QUERY = """
PREFIX brick: <https://brickschema.org/schema/Brick#>
PREFIX rdfs: <http://www.w3.org/2000/01/rdf-schema#>
SELECT ?equipment ?point ?klass WHERE {
    ?equip rdfs:label ?equipment ;
           brick:hasPoint ?point_iri .
    ?point_iri rdfs:label ?point ;
               a ?klass .
    FILTER (STRSTARTS(STR(?klass), STR(brick:)))
}
ORDER BY ?point
"""


def local_name(term) -> str:
    text = str(term)
    if "#" in text:
        return text.rsplit("#", 1)[1]
    return text


def main() -> None:
    graph = Graph()
    graph.parse(ROOT / "semantic-models" / "building.ttl")
    rows = [
        (str(row.equipment), str(row.point), local_name(row.klass))
        for row in graph.query(QUERY)
    ]
    with connect() as conn:
        with conn.cursor() as cur:
            cur.execute("CREATE SCHEMA IF NOT EXISTS fdd")
            cur.execute("DROP TABLE IF EXISTS fdd.rdf_point_map")
            cur.execute(
                """
                CREATE TABLE fdd.rdf_point_map (
                    equipment_id TEXT NOT NULL,
                    point_id TEXT PRIMARY KEY,
                    brick_class TEXT NOT NULL
                )
                """
            )
            cur.executemany(
                """
                INSERT INTO fdd.rdf_point_map (equipment_id, point_id, brick_class)
                VALUES (%s, %s, %s)
                """,
                rows,
            )
            cur.execute(
                """
                SELECT
                    (SELECT count(*) FROM fdd.rdf_point_map) AS graph_points,
                    (SELECT count(*) FROM hvac.points) AS table_points,
                    (
                        SELECT count(*)
                        FROM fdd.rdf_point_map AS g
                        JOIN hvac.points AS p ON p.point_id = g.point_id
                        WHERE p.equipment_id = g.equipment_id
                          AND p.brick_class = g.brick_class
                    ) AS matching_points
                """
            )
            print_table(
                ["graph_points", "table_points", "matching_points"],
                cur.fetchall(),
            )
        conn.commit()


if __name__ == "__main__":
    main()
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section              
----------------------------------
 1. How many points the map knows
(1 row)

 points 
--------
     61
(1 row)

                        section                         
--------------------------------------------------------
 2. Supply air, by the role, not by a pasted point name
(1 row)

 equipment_id | point_id  |      kind       |          brick_class          
--------------+-----------+-----------------+-------------------------------
 AHU-1        | AHU-1.SAT | supply_air_temp | Supply_Air_Temperature_Sensor
 AHU-2        | AHU-2.SAT | supply_air_temp | Supply_Air_Temperature_Sensor
 AHU-3        | AHU-3.SAT | supply_air_temp | Supply_Air_Temperature_Sensor
(3 rows)
```

```text
graph_points | table_points | matching_points
-------------+--------------+----------------
61           | 61           | 61             
(1 row)
```

## Exercise

How many points in the map have `brick_class = 'Zone_Air_Temperature_Sensor'`?

## Answer key

<details>
<summary>Answer key</summary>

Ten. One zone sensor on each VAV. The air handlers are not in this count.

```sql
SET client_min_messages TO WARNING;

CREATE SCHEMA IF NOT EXISTS fdd;

CREATE OR REPLACE VIEW fdd.v_point_map AS
SELECT p.point_id,
       p.equipment_id,
       e.equipment_type,
       e.building_id,
       p.kind,
       p.unit,
       p.brick_class
FROM hvac.points AS p
JOIN hvac.equipment AS e ON e.equipment_id = p.equipment_id;

SELECT count(*) AS zone_sensors
FROM fdd.v_point_map
WHERE brick_class = 'Zone_Air_Temperature_Sensor';
```

```text
zone_sensors 
--------------
           10
(1 row)
```

</details>

[Course home](../README.md) · [← Day 55](../day055/README.md) · [Day 57 →](../day057/README.md)

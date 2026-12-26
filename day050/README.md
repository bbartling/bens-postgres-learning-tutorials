# Day 50 — Refresh the extract and join it to telemetry

**Module 10 of 12 · Graph-to-table engineering**  
**Time:** about 55 minutes

[Course home](../README.md) · [← Day 49](../day049/README.md) · [Day 51 →](../day051/README.md)

## Plain English

Models change. A point gets added. A label gets fixed. The SQLite file does not notice until you `refresh`. Shifty 0.7 replaces the managed rows on each refresh. Edits you typed into SQLite are discarded. The Turtle file is the source. The table is a projection.

The script loads `ahu_cases.ttl`, prints the shape column, then adds a supply sensor to AHU2 in a copy of the graph under `build/` and refreshes. AHU2's column fills in. The copy is not committed. The example file stays broken so Day 49 still has something to show.

The second half runs `add_query_table` on the real campus model, strips the N-Triples quotes, and inserts the rows into `lab.ahu_from_shifty`. The average supply temperature by AHU is then an ordinary join. Semantic metadata in one table, telemetry in the other. The vendor point name appears only as `point_id`, which is what the label already was.

The SQL script builds that same join by hand so you can see the grid in pgAdmin without Python. The Python script is the one that refreshes.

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

CREATE SCHEMA IF NOT EXISTS lab;

DROP TABLE IF EXISTS lab.ahu_from_shifty;

CREATE TABLE lab.ahu_from_shifty (
    ahu TEXT PRIMARY KEY,
    sensor TEXT NOT NULL
);

INSERT INTO lab.ahu_from_shifty (ahu, sensor)
VALUES
    ('AHU-1', 'AHU-1.SAT'),
    ('AHU-2', 'AHU-2.SAT'),
    ('AHU-3', 'AHU-3.SAT');

SELECT '1. Average supply air through the extracted mapping' AS section;

SELECT m.ahu,
       round(avg(t.value), 2) AS avg_supply_f
FROM lab.ahu_from_shifty AS m
JOIN hvac.telemetry AS t ON t.point_id = m.sensor
GROUP BY m.ahu
ORDER BY m.ahu;
```

## Python

From the repository root, with the virtual environment active, run `py day050\\lesson.py`. On macOS or Linux, run `python day050/lesson.py`. The same script is saved at `shifty-labs/lab50_refresh_and_load.py`.

```python
"""Lesson script. Run from anywhere. The path below finds the repository root."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from rdflib import Graph, Literal, URIRef
from rdflib.namespace import RDF, RDFS
from shifty.experimental.result_database import ResultDatabase

from db import connect
from rdf_terms import literal_text
from text_table import print_table

EX = "https://example.org/training-campus#"
BRICK = "https://brickschema.org/schema/Brick#"
HAS_POINT = URIRef(BRICK + "hasPoint")
SAT_CLASS = URIRef(BRICK + "Supply_Air_Temperature_Sensor")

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


def short(term):
    if term is None:
        return None
    text = str(term)
    if text.startswith("<") and "#" in text:
        return "ex:" + text.split("#", 1)[1].rstrip(">")
    return text


def shape_column(database):
    rows = database.connection.execute(
        'SELECT focus, supply_air_temperature FROM "ex:AhuShape" ORDER BY focus'
    ).fetchall()
    return [(short(focus), short(sensor)) for focus, sensor in rows]


def main() -> None:
    folder = ROOT / "build" / "shifty"
    folder.mkdir(parents=True, exist_ok=True)
    original = Graph()
    original.parse(ROOT / "shifty-labs" / "ahu_cases.ttl")
    fixed = Graph()
    fixed += original
    sat2 = URIRef(EX + "SAT2")
    fixed.add((URIRef(EX + "AHU2"), HAS_POINT, sat2))
    fixed.add((sat2, RDF.type, SAT_CLASS))
    fixed.add((sat2, RDFS.label, Literal("AHU-2.SAT")))
    fixed_path = folder / "ahu_cases_fixed.ttl"
    fixed.serialize(destination=fixed_path, format="turtle")

    database_path = folder / "day50.sqlite"
    database_path.unlink(missing_ok=True)
    database = ResultDatabase(database_path)
    database.add_shape_tables(str(ROOT / "shifty-labs" / "ahu_shape.ttl"))
    database.refresh(str(ROOT / "shifty-labs" / "ahu_cases.ttl"))
    print("before")
    print_table(["focus", "supply_air_temperature"], shape_column(database))
    database.refresh(str(fixed_path))
    print("after")
    print_table(["focus", "supply_air_temperature"], shape_column(database))
    database.close()

    extract_path = folder / "day50_campus.sqlite"
    extract_path.unlink(missing_ok=True)
    extract = ResultDatabase(extract_path)
    extract.add_query_table("ahu_supply", QUERY, graph_mode="data")
    extract.refresh(str(ROOT / "semantic-models" / "building.ttl"))
    labeled = [
        (literal_text(ahu), literal_text(sensor))
        for ahu, sensor in extract.connection.execute(
            "SELECT ahu, sensor FROM ahu_supply ORDER BY ahu"
        )
    ]
    extract.close()

    with connect() as conn:
        with conn.cursor() as cur:
            cur.execute("CREATE SCHEMA IF NOT EXISTS lab")
            cur.execute("DROP TABLE IF EXISTS lab.ahu_from_shifty")
            cur.execute(
                """
                CREATE TABLE lab.ahu_from_shifty (
                    ahu TEXT PRIMARY KEY,
                    sensor TEXT NOT NULL
                )
                """
            )
            cur.executemany(
                "INSERT INTO lab.ahu_from_shifty (ahu, sensor) VALUES (%s, %s)",
                labeled,
            )
            cur.execute(
                """
                SELECT m.ahu, round(avg(t.value), 2) AS avg_supply_f
                FROM lab.ahu_from_shifty AS m
                JOIN hvac.telemetry AS t ON t.point_id = m.sensor
                GROUP BY m.ahu
                ORDER BY m.ahu
                """
            )
            print("postgres join")
            print_table(["ahu", "avg_supply_f"], cur.fetchall())
        conn.commit()


if __name__ == "__main__":
    main()
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section                       
-----------------------------------------------------
 1. Average supply air through the extracted mapping
(1 row)

  ahu  | avg_supply_f 
-------+--------------
 AHU-1 |        63.86
 AHU-2 |        63.36
 AHU-3 |        63.37
(3 rows)
```

```text
before
focus   | supply_air_temperature
--------+-----------------------
ex:AHU1 | ex:SAT1               
ex:AHU2 |                       
ex:AHU3 |                       
(3 rows)
after
focus   | supply_air_temperature
--------+-----------------------
ex:AHU1 | ex:SAT1               
ex:AHU2 | ex:SAT2               
ex:AHU3 |                       
(3 rows)
postgres join
ahu   | avg_supply_f
------+-------------
AHU-1 | 63.86       
AHU-2 | 63.36       
AHU-3 | 63.37       
(3 rows)
```

## Exercise

What is AHU-2's average supply temperature in that join, rounded to two decimals? One row.

## Answer key

<details>
<summary>Answer key</summary>

AHU-2 did not get the hot-deck fault. The average in the grid includes nights, when the fan is off and the deck warms up, so it sits above the 55 F occupied setpoint. The number to match is the one in the grid.

```sql
SET client_min_messages TO WARNING;

CREATE SCHEMA IF NOT EXISTS lab;

DROP TABLE IF EXISTS lab.ahu_from_shifty;

CREATE TABLE lab.ahu_from_shifty (
    ahu TEXT PRIMARY KEY,
    sensor TEXT NOT NULL
);

INSERT INTO lab.ahu_from_shifty (ahu, sensor)
VALUES ('AHU-2', 'AHU-2.SAT');

SELECT m.ahu, round(avg(t.value), 2) AS avg_supply_f
FROM lab.ahu_from_shifty AS m
JOIN hvac.telemetry AS t ON t.point_id = m.sensor
GROUP BY m.ahu;
```

```text
ahu  | avg_supply_f 
-------+--------------
 AHU-2 |        63.36
(1 row)
```

</details>

[Course home](../README.md) · [← Day 49](../day049/README.md) · [Day 51 →](../day051/README.md)

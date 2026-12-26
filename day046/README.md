# Day 46 — From a SPARQL result to a SQL join

**Module 10 of 12 · Graph-to-table engineering**  
**Time:** about 55 minutes

[Course home](../README.md) · [← Day 45](../day045/README.md) · [Day 47 →](../day047/README.md)

## Plain English

Here is the small model this day starts from.

```turtle
ex:AHU1 a brick:AHU ;
    brick:hasPoint ex:SAT1 .
ex:SAT1 a brick:Supply_Air_Temperature_Sensor .

ex:AHU2 a brick:AHU ;
    brick:hasPoint ex:SAT2 .
ex:SAT2 a brick:Supply_Air_Temperature_Sensor .
```

The file is `semantic-models/examples/two_ahus.ttl`. The SPARQL query is:

```sparql
SELECT ?ahu ?sensor WHERE {
    ?ahu a brick:AHU ;
         brick:hasPoint ?sensor .
    ?sensor a brick:Supply_Air_Temperature_Sensor .
}
```

The result is a table with two columns, `ahu` and `sensor`. That is already a relation. It does not know that the historian calls the first sensor `AHU-1.SAT`. A person does, the first time. You type the translation into `ahu_mapping`. After that, every average, fault rule, and export joins to the mapping instead of pasting a vendor point name into the query.

The SQL script builds the mapping by hand for AHU-1 and AHU-2 and joins it to `hvac.telemetry`. The Python script runs the IRI query, then runs the labeled query against the full campus model, inserts all three air handlers, and joins. The analytics no longer need the vendor's point name anywhere except in that mapping. When a controls contractor renames a trend, you change a row. You do not edit twenty reports.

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

DROP TABLE IF EXISTS lab.ahu_mapping;

CREATE TABLE lab.ahu_mapping (
    ahu TEXT PRIMARY KEY,
    sensor TEXT NOT NULL
);

INSERT INTO lab.ahu_mapping (ahu, sensor)
VALUES
    ('AHU-1', 'AHU-1.SAT'),
    ('AHU-2', 'AHU-2.SAT');

SELECT '1. The mapping' AS section;

SELECT ahu, sensor
FROM lab.ahu_mapping
ORDER BY ahu;

SELECT '2. Average supply air, by air handler, through the mapping' AS section;

SELECT m.ahu,
       round(avg(t.value), 2) AS avg_value
FROM lab.ahu_mapping AS m
JOIN hvac.telemetry AS t ON m.sensor = t.point_id
GROUP BY m.ahu
ORDER BY m.ahu;
```

## Python

From the repository root, with the virtual environment active, run `py day046\\lesson.py`. On macOS or Linux, run `python day046/lesson.py`.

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


TINY = """
PREFIX brick: <https://brickschema.org/schema/Brick#>
SELECT ?ahu ?sensor WHERE {
    ?ahu a brick:AHU ;
         brick:hasPoint ?sensor .
    ?sensor a brick:Supply_Air_Temperature_Sensor .
}
ORDER BY ?ahu
"""

LABELED = """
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


def short(term: str) -> str:
    text = str(term)
    if "#" in text:
        return "ex:" + text.rsplit("#", 1)[1]
    return text


def main() -> None:
    tiny = Graph()
    tiny.parse(ROOT / "semantic-models" / "examples" / "two_ahus.ttl")
    print("iri query")
    print_table(
        ["ahu", "sensor"],
        [(short(row.ahu), short(row.sensor)) for row in tiny.query(TINY)],
    )

    campus = Graph()
    campus.parse(ROOT / "semantic-models" / "building.ttl")
    labeled = [(str(row.ahu), str(row.sensor)) for row in campus.query(LABELED)]
    print("label query")
    print_table(["ahu", "sensor"], labeled)

    with connect() as conn:
        with conn.cursor() as cur:
            cur.execute("CREATE SCHEMA IF NOT EXISTS lab")
            cur.execute("DROP TABLE IF EXISTS lab.ahu_mapping_auto")
            cur.execute(
                """
                CREATE TABLE lab.ahu_mapping_auto (
                    ahu TEXT PRIMARY KEY,
                    sensor TEXT NOT NULL
                )
                """
            )
            cur.executemany(
                "INSERT INTO lab.ahu_mapping_auto (ahu, sensor) VALUES (%s, %s)",
                labeled,
            )
            cur.execute(
                """
                SELECT m.ahu, round(avg(t.value), 2) AS avg_value
                FROM lab.ahu_mapping_auto AS m
                JOIN hvac.telemetry AS t ON t.point_id = m.sensor
                GROUP BY m.ahu
                ORDER BY m.ahu
                """
            )
            print("join")
            print_table(["ahu", "avg_value"], cur.fetchall())
        conn.commit()


if __name__ == "__main__":
    main()
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section     
----------------
 1. The mapping
(1 row)

  ahu  |  sensor   
-------+-----------
 AHU-1 | AHU-1.SAT
 AHU-2 | AHU-2.SAT
(2 rows)

                          section                           
------------------------------------------------------------
 2. Average supply air, by air handler, through the mapping
(1 row)

  ahu  | avg_value 
-------+-----------
 AHU-1 |     63.86
 AHU-2 |     63.36
(2 rows)
```

```text
iri query
ahu     | sensor 
--------+--------
ex:AHU1 | ex:SAT1
ex:AHU2 | ex:SAT2
(2 rows)
label query
ahu   | sensor   
------+----------
AHU-1 | AHU-1.SAT
AHU-2 | AHU-2.SAT
AHU-3 | AHU-3.SAT
(3 rows)
join
ahu   | avg_value
------+----------
AHU-1 | 63.86    
AHU-2 | 63.36    
AHU-3 | 63.37    
(3 rows)
```

## Exercise

Add AHU-3 by hand. The sensor label is `AHU-3.SAT`. Return only that air handler's average supply temperature. The answer script rebuilds the mapping with all three rows and filters to AHU-3.

## Answer key

<details>
<summary>Answer key</summary>

AHU-3 was left out of the hand-typed map on purpose, so the exercise is the row a person would add when the third handler shows up in the model.

```sql
SET client_min_messages TO WARNING;

CREATE SCHEMA IF NOT EXISTS lab;

DROP TABLE IF EXISTS lab.ahu_mapping;

CREATE TABLE lab.ahu_mapping (
    ahu TEXT PRIMARY KEY,
    sensor TEXT NOT NULL
);

INSERT INTO lab.ahu_mapping (ahu, sensor)
VALUES
    ('AHU-1', 'AHU-1.SAT'),
    ('AHU-2', 'AHU-2.SAT'),
    ('AHU-3', 'AHU-3.SAT');

SELECT m.ahu, round(avg(t.value), 2) AS avg_value
FROM lab.ahu_mapping AS m
JOIN hvac.telemetry AS t ON m.sensor = t.point_id
WHERE m.ahu = 'AHU-3'
GROUP BY m.ahu;
```

```text
ahu  | avg_value 
-------+-----------
 AHU-3 |     63.37
(1 row)
```

</details>

[Course home](../README.md) · [← Day 45](../day045/README.md) · [Day 47 →](../day047/README.md)

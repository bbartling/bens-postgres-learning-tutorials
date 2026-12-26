# Day 47 — Shape results as tables

**Module 10 of 12 · Graph-to-table engineering**  
**Time:** about 55 minutes

[Course home](../README.md) · [← Day 46](../day046/README.md) · [Day 48 →](../day048/README.md)

## Plain English

A shape says which fields an air handler must have. A shape table is one row per air handler and one column per field. You can build that table in SQL today, with a pivot. You can also ask Shifty to build it from the SHACL file.

The SQL half pivots `hvac.points` so each AHU is one row and the supply sensor is a column. That is the idea, with no extra library. The Python half uses [Shifty](https://shifty.gtf.fyi), Gabe Fierro's library for turning shapes and SPARQL into tables. This course was run with `pyshifty` 0.7.0. You install the package and `import shifty`.

Shifty's result database is experimental. The module is `shifty.experimental.result_database.ResultDatabase`. It writes SQLite, not PostgreSQL. In 0.7.0 a shape becomes a table with one row per focus. The property column holds the value when there is exactly one. Zero values or several values leave that column blank, and the individual values go to `_shifty_result_values`. A later release can change that. The SQL pivot in this lesson does not depend on Shifty.

The small file `shifty-labs/ahu_cases.ttl` is not the campus. AHU1 has one supply sensor. AHU2 has none. AHU3 has two. The campus model would pass the shape. This file is here so you can see a failure.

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

SELECT '1. One row per AHU, supply sensor as a column' AS section;

SELECT e.equipment_id AS ahu,
       max(p.point_id) FILTER (WHERE p.kind = 'supply_air_temp') AS supply_air_temperature,
       max(p.point_id) FILTER (WHERE p.kind = 'fan_status') AS fan_status
FROM hvac.equipment AS e
LEFT JOIN hvac.points AS p ON p.equipment_id = e.equipment_id
WHERE e.equipment_type = 'AHU'
GROUP BY e.equipment_id
ORDER BY e.equipment_id;
```

## Python

From the repository root, with the virtual environment active, run `py day047\\lesson.py`. On macOS or Linux, run `python day047/lesson.py`. The same script is saved at `shifty-labs/lab47_shape_table.py`.

```python
"""Lesson script. Run from anywhere. The path below finds the repository root."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from shifty.experimental.result_database import ResultDatabase

from text_table import print_table


def short(term):
    if term is None:
        return None
    text = str(term)
    if text.startswith("<") and "#" in text:
        return "ex:" + text.split("#", 1)[1].rstrip(">")
    return text


def main() -> None:
    folder = ROOT / "build" / "shifty"
    folder.mkdir(parents=True, exist_ok=True)
    database_path = folder / "day47.sqlite"
    database_path.unlink(missing_ok=True)
    database = ResultDatabase(database_path)
    database.add_shape_tables(str(ROOT / "shifty-labs" / "ahu_shape.ttl"))
    database.refresh(str(ROOT / "shifty-labs" / "ahu_cases.ttl"))
    connection = database.connection
    shape_rows = connection.execute(
        'SELECT focus, supply_air_temperature FROM "ex:AhuShape" ORDER BY focus'
    ).fetchall()
    print("ex:AhuShape")
    print_table(
        ["focus", "supply_air_temperature"],
        [(short(focus), short(sensor)) for focus, sensor in shape_rows],
    )
    validation = connection.execute(
        "SELECT focus, conforms FROM _shifty_result_validation ORDER BY focus"
    ).fetchall()
    print("validation")
    print_table(["focus", "conforms"], [(short(focus), conforms) for focus, conforms in validation])
    database.close()
    print("shifty 0.7 experimental result database")


if __name__ == "__main__":
    main()
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section                    
-----------------------------------------------
 1. One row per AHU, supply sensor as a column
(1 row)

  ahu  | supply_air_temperature | fan_status 
-------+------------------------+------------
 AHU-1 | AHU-1.SAT              | AHU-1.FAN
 AHU-2 | AHU-2.SAT              | AHU-2.FAN
 AHU-3 | AHU-3.SAT              | AHU-3.FAN
(3 rows)
```

```text
ex:AhuShape
focus   | supply_air_temperature
--------+-----------------------
ex:AHU1 | ex:SAT1               
ex:AHU2 |                       
ex:AHU3 |                       
(3 rows)
validation
focus   | conforms
--------+---------
ex:AHU1 | 1       
ex:AHU2 | 0       
ex:AHU3 | 0       
(3 rows)
shifty 0.7 experimental result database
```

## Exercise

Which AHUs in the campus table have a supply sensor and a fan status, using the same pivot? All three should. Count the rows where both columns are filled.

## Answer key

<details>
<summary>Answer key</summary>

Three. The campus model was built with both points on every AHU. The Shifty demo file is the one with a hole in it.

```sql
SET client_min_messages TO WARNING;

SELECT count(*) AS ahus_with_both
FROM (
    SELECT e.equipment_id
    FROM hvac.equipment AS e
    LEFT JOIN hvac.points AS p ON p.equipment_id = e.equipment_id
    WHERE e.equipment_type = 'AHU'
    GROUP BY e.equipment_id
    HAVING count(*) FILTER (WHERE p.kind = 'supply_air_temp') = 1
       AND count(*) FILTER (WHERE p.kind = 'fan_status') = 1
) AS ready;
```

```text
ahus_with_both 
----------------
              3
(1 row)
```

</details>

[Course home](../README.md) · [← Day 46](../day046/README.md) · [Day 48 →](../day048/README.md)

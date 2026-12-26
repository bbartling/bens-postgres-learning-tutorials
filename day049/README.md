# Day 49 — Missing sensors and multiple matches

**Module 10 of 12 · Graph-to-table engineering**  
**Time:** about 50 minutes

[Course home](../README.md) · [← Day 48](../day048/README.md) · [Day 50 →](../day050/README.md)

## Plain English

A mapping fails in two directions. The sensor is missing, or there are two and the column can only hold one.

In Shifty 0.7.0 the shape table keeps one row per air handler either way, so the air handler does not vanish. The property column is NULL when the count is not exactly one. `_shifty_result_values` holds every value that qualified. `_shifty_result_binding_status` says `pass` or `fail`, how many values there were, and how many were missing. AHU2 fails with `missing = 1`. AHU3 fails with `value_count = 2` and a NULL column. Both sensors are still in the values table.

That NULL is the same idea as a left join. An inner join would have dropped AHU2, and you would not know to go look for the sensor. A report that drops equipment with no match looks clean and is wrong.

If you only did `max(point_id)` in SQL, two sensors would silently become one. The values table is how you refuse to be silent. Count the values before you publish a single column.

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

SELECT '1. A value list with a missing sensor and a double sensor' AS section;

WITH matches AS (
    SELECT *
    FROM (
        VALUES
            ('AHU-1', 'AHU-1.SAT'),
            ('AHU-3', 'AHU-3.SAT.A'),
            ('AHU-3', 'AHU-3.SAT.B')
    ) AS m(ahu, sensor)
),
ahus AS (
    SELECT *
    FROM (VALUES ('AHU-1'), ('AHU-2'), ('AHU-3')) AS a(ahu)
)
SELECT a.ahu,
       count(m.sensor) AS sensors,
       max(m.sensor) AS singleton_if_you_are_careless
FROM ahus AS a
LEFT JOIN matches AS m ON m.ahu = a.ahu
GROUP BY a.ahu
ORDER BY a.ahu;
```

## Python

From the repository root, with the virtual environment active, run `py day049\\lesson.py`. On macOS or Linux, run `python day049/lesson.py`. The same script is saved at `shifty-labs/lab49_missing_and_multiple.py`.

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
    database_path = folder / "day49.sqlite"
    database_path.unlink(missing_ok=True)
    database = ResultDatabase(database_path)
    database.add_shape_tables(str(ROOT / "shifty-labs" / "ahu_shape.ttl"))
    database.refresh(str(ROOT / "shifty-labs" / "ahu_cases.ttl"))
    connection = database.connection
    print("singleton column")
    rows = connection.execute(
        'SELECT focus, supply_air_temperature FROM "ex:AhuShape" ORDER BY focus'
    ).fetchall()
    print_table(
        ["focus", "supply_air_temperature"],
        [(short(focus), short(sensor)) for focus, sensor in rows],
    )
    print("every qualifying value")
    values = connection.execute(
        """
        SELECT v.focus, s.value
        FROM _shifty_result_values AS s
        JOIN _shifty_result_validation AS v ON v.result_id = s.result_id
        ORDER BY v.focus, s.value
        """
    ).fetchall()
    print_table(["focus", "value"], [(short(focus), short(value)) for focus, value in values])
    print("binding status")
    status = connection.execute(
        """
        SELECT focus, status, value_count, missing
        FROM _shifty_result_binding_status
        ORDER BY focus
        """
    ).fetchall()
    print_table(
        ["focus", "status", "value_count", "missing"],
        [(short(focus), state, count, missing) for focus, state, count, missing in status],
    )
    database.close()


if __name__ == "__main__":
    main()
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section                          
-----------------------------------------------------------
 1. A value list with a missing sensor and a double sensor
(1 row)

  ahu  | sensors | singleton_if_you_are_careless 
-------+---------+-------------------------------
 AHU-1 |       1 | AHU-1.SAT
 AHU-2 |       0 | 
 AHU-3 |       2 | AHU-3.SAT.B
(3 rows)
```

```text
singleton column
focus   | supply_air_temperature
--------+-----------------------
ex:AHU1 | ex:SAT1               
ex:AHU2 |                       
ex:AHU3 |                       
(3 rows)
every qualifying value
focus   | value   
--------+---------
ex:AHU1 | ex:SAT1 
ex:AHU3 | ex:SAT3a
ex:AHU3 | ex:SAT3b
(3 rows)
binding status
focus   | status | value_count | missing
--------+--------+-------------+--------
ex:AHU1 | pass   | 1           | 0      
ex:AHU2 | fail   | 0           | 1      
ex:AHU3 | fail   | 2           | 0      
(3 rows)
```

## Exercise

In that value list, how many sensors does AHU-2 have? The left join is what keeps the row.

## Answer key

<details>
<summary>Answer key</summary>

Zero. The careless `max` is also blank. The row is still there, which is the point of the left join.

```sql
SET client_min_messages TO WARNING;

WITH matches AS (
    SELECT *
    FROM (
        VALUES
            ('AHU-1', 'AHU-1.SAT'),
            ('AHU-3', 'AHU-3.SAT.A'),
            ('AHU-3', 'AHU-3.SAT.B')
    ) AS m(ahu, sensor)
)
SELECT count(m.sensor) AS sensors
FROM (VALUES ('AHU-2')) AS a(ahu)
LEFT JOIN matches AS m ON m.ahu = a.ahu;
```

```text
sensors 
---------
       0
(1 row)
```

</details>

[Course home](../README.md) · [← Day 48](../day048/README.md) · [Day 50 →](../day050/README.md)

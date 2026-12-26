# Day 37 — A DataFrame is a sheet

**Module 8 of 12 · Python integration**  
**Time:** about 45 minutes

[Course home](../README.md) · [← Day 36](../day036/README.md) · [Day 38 →](../day038/README.md)

## Plain English

A pandas DataFrame is a sheet in memory: columns with names, rows with a position. `read_sql_query` runs SQL and builds that sheet. pandas wants a SQLAlchemy engine for that call. `python/db.py` builds one with the same teaching login. You still write the SQL. pandas does not replace the WHERE clause.

The script pulls one day of mean zone temperature, one row per VAV. That is a small sheet on purpose. Pulling every trend sample into memory is how a laptop fans up and a report becomes unreproducible. Aggregate in PostgreSQL. Bring the summary across.

The printed table formats each mean with two decimals so it matches the SQL grid.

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

SELECT '1. Mean zone temperature on 9 January' AS section;

SELECT p.equipment_id,
       round(avg(t.value), 2) AS mean_f
FROM hvac.telemetry AS t
JOIN hvac.points AS p ON p.point_id = t.point_id
WHERE p.kind = 'zone_air_temp'
  AND t.ts >= TIMESTAMP '2024-01-09'
  AND t.ts < TIMESTAMP '2024-01-10'
GROUP BY p.equipment_id
ORDER BY p.equipment_id;
```

## Python

From the repository root, with the virtual environment active, run `py day037\\lesson.py`. On macOS or Linux, run `python day037/lesson.py`.

```python
"""Lesson script. Run from anywhere. The path below finds the repository root."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

import pandas as pd

from db import engine
from text_table import print_table


def main() -> None:
    query = """
        SELECT p.equipment_id,
               round(avg(t.value), 2) AS mean_f
        FROM hvac.telemetry AS t
        JOIN hvac.points AS p ON p.point_id = t.point_id
        WHERE p.kind = 'zone_air_temp'
          AND t.ts >= TIMESTAMP '2024-01-09'
          AND t.ts < TIMESTAMP '2024-01-10'
        GROUP BY p.equipment_id
        ORDER BY p.equipment_id
    """
    frame = pd.read_sql_query(query, engine())
    rows = [(row.equipment_id, f"{row.mean_f:.2f}") for row in frame.itertuples(index=False)]
    print_table(["equipment_id", "mean_f"], rows)
    print(f"rows {len(frame)}")


if __name__ == "__main__":
    main()
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section                
---------------------------------------
 1. Mean zone temperature on 9 January
(1 row)

 equipment_id | mean_f 
--------------+--------
 VAV-A1       |  70.49
 VAV-A2       |  70.75
 VAV-A3       |  73.67
 VAV-A4       |  69.68
 VAV-A5       |  70.85
 VAV-A6       |  69.92
 VAV-B1       |  71.48
 VAV-B2       |  70.08
 VAV-B3       |  71.07
 VAV-B4       |  69.34
(10 rows)
```

```text
equipment_id | mean_f
-------------+-------
VAV-A1       | 70.49 
VAV-A2       | 70.75 
VAV-A3       | 73.67 
VAV-A4       | 69.68 
VAV-A5       | 70.85 
VAV-A6       | 69.92 
VAV-B1       | 71.48 
VAV-B2       | 70.08 
VAV-B3       | 71.07 
VAV-B4       | 69.34 
(10 rows)
rows 10
```

## Exercise

In Python, print the sample count and the median of `VAV-A1.ZT` for the whole history. Median is a DataFrame method. The samples are the rows you chose to download.

## Answer key

<details>
<summary>Answer key</summary>

2016 samples, one every 15 minutes for 21 days. The median is the middle of that zone's history, not the fault on VAV-A2.

```sql
SET client_min_messages TO WARNING;

SELECT count(*) AS samples,
       round((percentile_cont(0.5) WITHIN GROUP (ORDER BY value))::numeric, 2) AS median_f
FROM hvac.telemetry
WHERE point_id = 'VAV-A1.ZT';
```

```text
samples | median_f 
---------+----------
    2016 |    69.19
(1 row)
```

```python
"""Lesson script. Run from anywhere. The path below finds the repository root."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

import pandas as pd

from db import engine


def main() -> None:
    frame = pd.read_sql_query(
        """
        SELECT value
        FROM hvac.telemetry
        WHERE point_id = 'VAV-A1.ZT'
        """,
        engine(),
    )
    print(f"samples {len(frame)}")
    print(f"median_f {frame['value'].median():.2f}")


if __name__ == "__main__":
    main()
```

```text
samples 2016
median_f 69.19
```

</details>

[Course home](../README.md) · [← Day 36](../day036/README.md) · [Day 38 →](../day038/README.md)

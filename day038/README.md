# Day 38 — CSV in and out

**Module 8 of 12 · Python integration**  
**Time:** about 40 minutes

[Course home](../README.md) · [← Day 37](../day037/README.md) · [Day 39 →](../day039/README.md)

## Plain English

The campus arrived as CSV. `equipment.csv` is the equipment tab before it was loaded. pandas `read_csv` is Excel's Open, for a file a script can find again tomorrow.

The script counts rows in the file and rows in `hvac.equipment`. Those counts match. If they ever do not, someone loaded a different file than the one in the repository, or the loader was interrupted.

It then writes the three AHUs to `datasets/exports/ahu_list.csv`. That folder is scratch output. It is listed in `.gitignore` so a regenerated export does not show up as a change to the course. The historian stays in PostgreSQL. CSV is how you hand a summary to someone who asked for a file.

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

SELECT '1. Row counts that should match the CSVs' AS section;

SELECT
    (SELECT count(*) FROM hvac.equipment) AS equipment_rows,
    (SELECT count(*) FROM hvac.points) AS point_rows,
    (SELECT count(*) FROM hvac.buildings) AS building_rows;
```

## Python

From the repository root, with the virtual environment active, run `py day038\\lesson.py`. On macOS or Linux, run `python day038/lesson.py`.

```python
"""Lesson script. Run from anywhere. The path below finds the repository root."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from pathlib import Path

import pandas as pd

from db import connect


def main() -> None:
    csv_path = ROOT / "datasets" / "equipment.csv"
    frame = pd.read_csv(csv_path)
    print(f"csv_rows {len(frame)}")
    print("csv_columns " + ",".join(frame.columns))
    with connect() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT count(*) FROM hvac.equipment")
            print(f"sql_rows {cur.fetchone()[0]}")
    export_dir = ROOT / "datasets" / "exports"
    export_dir.mkdir(parents=True, exist_ok=True)
    ahu = frame.loc[frame["equipment_type"] == "AHU", ["equipment_id", "serves"]]
    ahu = ahu.sort_values("equipment_id")
    out = export_dir / "ahu_list.csv"
    ahu.to_csv(out, index=False)
    print(f"wrote {out.relative_to(ROOT).as_posix()} rows {len(ahu)}")


if __name__ == "__main__":
    main()
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section                  
------------------------------------------
 1. Row counts that should match the CSVs
(1 row)

 equipment_rows | point_rows | building_rows 
----------------+------------+---------------
             16 |         61 |             2
(1 row)
```

```text
csv_rows 16
csv_columns equipment_id,building_id,name,equipment_type,parent_equipment_id,serves
sql_rows 16
wrote datasets/exports/ahu_list.csv rows 3
```

## Exercise

Read `datasets/points.csv` with pandas and print the row count, plus how many rows have the point id `AHU-1.SAT`. There is one such row. The point id is unique.

## Answer key

<details>
<summary>Answer key</summary>

61 point rows in the file, and one of them is AHU-1.SAT.

```sql
SET client_min_messages TO WARNING;

SELECT count(*) AS point_rows
FROM hvac.points;
```

```text
point_rows 
------------
         61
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


def main() -> None:
    points = pd.read_csv(ROOT / "datasets" / "points.csv")
    print(f"point_rows {len(points)}")
    print(f"ahu_sat {(points['point_id'] == 'AHU-1.SAT').sum()}")


if __name__ == "__main__":
    main()
```

```text
point_rows 61
ahu_sat 1
```

</details>

[Course home](../README.md) · [← Day 37](../day037/README.md) · [Day 39 →](../day039/README.md)

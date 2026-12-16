# Day 36 — Python connects with psycopg

**Module 8 of 12 · Python integration**  
**Time:** about 45 minutes

[Course home](../README.md) · [← Day 35](../day035/README.md) · [Day 37 →](../day037/README.md)

## Plain English

psycopg is the library Python uses to talk to PostgreSQL. You open a connection, run a query, and fetch rows. The rows are tuples. Nothing about them is magical, and nothing about them is a spreadsheet until you decide to make one.

The connection settings live in environment variables, with the teaching defaults from the setup guide: localhost, database `hvac_learning`, user `postgres`. `python/db.py` reads those variables. The lesson script adds the `python` folder to its path so `import db` works when you run the file from the day folder or from the repository root.

Print the version and the three air handlers. If this script fails on the password, fix the environment variable before you change the script. The database is fine.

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

SELECT '1. Same question, from SQL' AS section;

SELECT version();

SELECT '2. Air handlers' AS section;

SELECT equipment_id, name, serves
FROM hvac.equipment
WHERE equipment_type = 'AHU'
ORDER BY equipment_id;
```

## Python

From the repository root, with the virtual environment active, run `py day036\\lesson.py`. On macOS or Linux, run `python day036/lesson.py`.

```python
"""Lesson script. Run from anywhere. The path below finds the repository root."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from db import connect
from text_table import print_table


def main() -> None:
    with connect() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT version()")
            print(cur.fetchone()[0])
            cur.execute(
                """
                SELECT equipment_id, name, serves
                FROM hvac.equipment
                WHERE equipment_type = 'AHU'
                ORDER BY equipment_id
                """
            )
            print_table(["equipment_id", "name", "serves"], cur.fetchall())


if __name__ == "__main__":
    main()
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section           
----------------------------
 1. Same question, from SQL
(1 row)

                                                                 version                                                                  
------------------------------------------------------------------------------------------------------------------------------------------
 PostgreSQL 16.16 (Ubuntu 16.16-0ubuntu0.24.04.1) on x86_64-pc-linux-gnu, compiled by gcc (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0, 64-bit
(1 row)

     section     
-----------------
 2. Air handlers
(1 row)

 equipment_id |     name      |   serves   
--------------+---------------+------------
 AHU-1        | Air Handler 1 | Floors 1-2
 AHU-2        | Air Handler 2 | Floor 3
 AHU-3        | Air Handler 3 | Building B
(3 rows)
```

```text
PostgreSQL 16.16 (Ubuntu 16.16-0ubuntu0.24.04.1) on x86_64-pc-linux-gnu, compiled by gcc (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0, 64-bit
equipment_id | name          | serves    
-------------+---------------+-----------
AHU-1        | Air Handler 1 | Floors 1-2
AHU-2        | Air Handler 2 | Floor 3   
AHU-3        | Air Handler 3 | Building B
(3 rows)
```

## Exercise

Count the VAV boxes from Python. The answer script prints `vavs 10`.

## Answer key

<details>
<summary>Answer key</summary>

Ten boxes. The SQL for the same count is `SELECT count(*) FROM hvac.equipment WHERE equipment_type = 'VAV'`.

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

from db import connect


def main() -> None:
    with connect() as conn:
        with conn.cursor() as cur:
            cur.execute(
                "SELECT count(*) FROM hvac.equipment WHERE equipment_type = 'VAV'"
            )
            print(f"vavs {cur.fetchone()[0]}")


if __name__ == "__main__":
    main()
```

```text
vavs 10
```

</details>

[Course home](../README.md) · [← Day 35](../day035/README.md) · [Day 37 →](../day037/README.md)

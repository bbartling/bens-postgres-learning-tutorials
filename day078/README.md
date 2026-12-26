# Day 78 — Dead rows and VACUUM

**Module 16 of 16 · Looking after the database**  
**Time:** about 45 minutes

[Course home](../README.md) · [← Day 77](../day077/README.md) · [Day 79 →](../day079/README.md)

## Plain English

PostgreSQL never changes a row in place. An `UPDATE` writes a new version and leaves the old one for transactions that still need it. A `DELETE` only marks the row. The leftovers are **dead rows**, and `VACUUM` is the cleaning crew.

A robot called autovacuum does this in the background. On most days you do not think about it. You should know four things:

* **`VACUUM` makes the space reusable. It does not give it back to the disk.** After a large delete the file stays large, and new rows fill the holes.
* **`VACUUM FULL` gives it back, and locks the table while it works.** Nobody can read. Do it at night, or not at all.
* **`ANALYZE` is a different job.** It samples the table so the planner can guess well. After a bulk load, run it yourself. A plan based on "this table is empty" can be a thousand times slower.
* **A transaction left open stops the cleaning.** The crew cannot remove what somebody might still look at. That is the second reason to fear `idle in transaction`.

For a trend table, deleting old rows one by one makes dead rows by the million. Dropping a whole chunk or partition makes none. That is why retention works on chunks (Day 55).

The script measures the file of a small table while it is updated and cleaned. It is Python because `VACUUM` refuses to run inside a transaction, and pgAdmin sends a script as one.

## SQL

The script is [`lesson.sql`](lesson.sql). Open it in pgAdmin's Query Tool on `hvac_learning`, or run `psql -d hvac_learning -f lesson.sql`.

```sql
SET client_min_messages TO WARNING;

SELECT '1. Who had ANALYZE by hand? The setup script did it for the big table' AS section;

SELECT relname, last_analyze IS NOT NULL AS analyzed_by_hand
FROM pg_stat_user_tables
WHERE schemaname = 'fdd' AND relname IN ('sample', 'point')
ORDER BY relname;

SELECT '2. The robot starts when this share of a table is dead' AS section;

SELECT name, setting
FROM pg_settings
WHERE name IN ('autovacuum', 'autovacuum_vacuum_scale_factor')
ORDER BY name;
```

## Python

From the repository root, with the virtual environment active: `python day078/lesson.py`.

```python
"""Day 78. Watch a table grow by updating it, and see what each kind of VACUUM does to the file."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from db import connect


def main() -> None:
    with connect() as conn:
        conn.autocommit = True    # VACUUM cannot run inside a transaction
        conn.execute("DROP TABLE IF EXISTS lab.busy")
        conn.execute("CREATE TABLE lab.busy (id int, value numeric) WITH (autovacuum_enabled = off)")
        conn.execute("INSERT INTO lab.busy SELECT n, n FROM generate_series(1, 50000) AS n")
        start = conn.execute("SELECT pg_relation_size('lab.busy')").fetchone()[0]

        def show(what: str) -> None:
            size = conn.execute("SELECT pg_relation_size('lab.busy')").fetchone()[0]
            print(f"{what:<34} {size / start:.1f} x the first size")

        show("50,000 rows")
        conn.execute("UPDATE lab.busy SET value = value + 1")
        show("after updating every row once")
        conn.execute("VACUUM lab.busy")
        show("after VACUUM")
        conn.execute("UPDATE lab.busy SET value = value + 1")
        show("after a second update")
        conn.execute("VACUUM FULL lab.busy")
        show("after VACUUM FULL")
        conn.execute("DROP TABLE lab.busy")


if __name__ == "__main__":
    main()
```

## Expected results

From `lesson.sql`:

```text
section                                
-----------------------------------------------------------------------
 1. Who had ANALYZE by hand? The setup script did it for the big table
(1 row)

 relname | analyzed_by_hand 
---------+------------------
 point   | f
 sample  | t
(2 rows)

                        section                         
--------------------------------------------------------
 2. The robot starts when this share of a table is dead
(1 row)

              name              | setting 
--------------------------------+---------
 autovacuum                     | on
 autovacuum_vacuum_scale_factor | 0.2
(2 rows)
```

From `lesson.py`:

```text
50,000 rows                        1.0 x the first size
after updating every row once      2.0 x the first size
after VACUUM                       2.0 x the first size
after a second update              2.0 x the first size
after VACUUM FULL                  1.0 x the first size
```

## In Open-FDD

Results are written once and rarely updated, so `fdd.rule_result` stays clean. The table to watch is one that is rewritten every hour, such as a table of latest values. If a small table is strangely large, this lesson is why.

## Exercise

How many dead rows does the robot wait for on a table with 100 million rows? The rule is `autovacuum_vacuum_threshold + autovacuum_vacuum_scale_factor * rows`. Read both settings with `current_setting` and compute it. Name the column `dead_rows_allowed`.

## Answer key

<details>
<summary>Answer key</summary>

Twenty million. That is why large tables get their own setting: `ALTER TABLE ... SET (autovacuum_vacuum_scale_factor = 0.02)`.

```sql
SET client_min_messages TO WARNING;

SELECT round(current_setting('autovacuum_vacuum_threshold')::numeric
             + current_setting('autovacuum_vacuum_scale_factor')::numeric * 100000000) AS dead_rows_allowed;
```

```text
dead_rows_allowed 
-------------------
          20000050
(1 row)
```

</details>

[Course home](../README.md) · [← Day 77](../day077/README.md) · [Day 79 →](../day079/README.md)

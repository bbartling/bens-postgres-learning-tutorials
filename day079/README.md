# Day 79 — Find out why a query is slow

**Module 16 of 16 · Looking after the database**  
**Time:** about 50 minutes

[Course home](../README.md) · [← Day 78](../day078/README.md) · [Day 80 →](../day080/README.md)

## Plain English

Do not guess, and do not add an index first. Ask PostgreSQL what it did: `EXPLAIN (ANALYZE, BUFFERS)` runs the query and reports. Read three things:

1. **`Seq Scan` on a large table** when you wanted a few rows. The index was not used.
2. **Rows estimated against rows actual.** If it expected 10 and got 100,000, its plan was made for another problem. Run `ANALYZE`.
3. **`Rows Removed by Filter`.** The work that was thrown away.

The most common cause in trend data is not a missing index. It is a **function around the indexed column**. The index on `(point_id, ts)` is sorted by `ts`. It is not sorted by `ts::date` or by `date_trunc('day', ts)`. Write the condition on the bare column, with a range, and the index works again:

| Slow | Fast |
|---|---|
| `WHERE ts::date = '2024-01-18'` | `WHERE ts >= '2024-01-18' AND ts < '2024-01-19'` |
| `WHERE extract(hour FROM ts) = 8` | a range per day, or accept the scan |
| `WHERE lower(point_id) = 'ahu-1.sat'` | store it in one spelling |

To find *which* query to look at, turn on the extension `pg_stat_statements`. It counts time per query over days. The one to fix is the one with the most **total** time. A query of 20 ms that runs a million times matters more than a report of 30 seconds.

## SQL

The script is [`lesson.sql`](lesson.sql). Open it in pgAdmin's Query Tool on `hvac_learning`, or run `psql -d hvac_learning -f lesson.sql`.

```sql
SET client_min_messages TO WARNING;

SELECT '1. Is the query statistics extension available on this server?' AS section;

SELECT name, installed_version IS NOT NULL AS installed
FROM pg_available_extensions
WHERE name = 'pg_stat_statements';
```

## Python

From the repository root, with the virtual environment active: `python day079/lesson.py`.

```python
"""Day 79. The same question asked in two ways. Compare how many rows PostgreSQL had to read."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from db import connect
from text_table import print_table

SLOW = "SELECT avg(value) FROM hvac.telemetry WHERE point_id = 'AHU-1.SAT' AND ts::date = DATE '2024-01-18'"
FAST = """SELECT avg(value) FROM hvac.telemetry
          WHERE point_id = 'AHU-1.SAT' AND ts >= TIMESTAMP '2024-01-18' AND ts < TIMESTAMP '2024-01-19'"""


def rows_thrown_away(node: dict) -> int:
    """Rows the plan read and did not need, over all its steps."""
    own = node.get("Rows Removed by Filter", 0) + node.get("Rows Removed by Index Recheck", 0)
    return own + sum(rows_thrown_away(child) for child in node.get("Plans", []))


def main() -> None:
    rows = []
    with connect() as conn:
        conn.execute("ANALYZE hvac.telemetry")
        conn.execute("SET max_parallel_workers_per_gather = 0")    # one worker, so the counts are easy to read
        answers = []
        for name, query in (("function on the column", SLOW), ("range on the bare column", FAST)):
            plan = conn.execute("EXPLAIN (ANALYZE, FORMAT JSON) " + query).fetchone()[0][0]["Plan"]
            answers.append(conn.execute(query).fetchone()[0])
            rows.append((name, rows_thrown_away(plan)))
    print_table(["how you ask", "rows read for nothing"], rows)
    print("same answer:", answers[0] == answers[1])


if __name__ == "__main__":
    main()
```

## Expected results

From `lesson.sql`:

```text
section                             
----------------------------------------------------------------
 1. Is the query statistics extension available on this server?
(1 row)

        name        | installed 
--------------------+-----------
 pg_stat_statements | f
(1 row)
```

From `lesson.py`:

```text
how you ask              | rows read for nothing
-------------------------+----------------------
function on the column   | 1896                 
range on the bare column | 0                    
(2 rows)
same answer: True
```

## In Open-FDD

Every Open-FDD query on samples filters on the site, the exact points and a time range, on bare columns. Before you add a chart or a report of your own, run it once with `EXPLAIN (ANALYZE, BUFFERS)` on a site with a year of data. On a small test set everything is fast.

## Exercise

Rewrite this so it can use the index, and return the count: `SELECT count(*) FROM hvac.telemetry WHERE point_id = 'SITE.OAT' AND to_char(ts, 'YYYY-MM-DD') = '2024-01-10'`. Name the column `samples`.

## Answer key

<details>
<summary>Answer key</summary>

96 samples, from a range on the bare column.

```sql
SET client_min_messages TO WARNING;

SELECT count(*) AS samples
FROM hvac.telemetry
WHERE point_id = 'SITE.OAT'
  AND ts >= TIMESTAMP '2024-01-10'
  AND ts < TIMESTAMP '2024-01-11';
```

```text
samples 
---------
      96
(1 row)
```

</details>

[Course home](../README.md) · [← Day 78](../day078/README.md) · [Day 80 →](../day080/README.md)

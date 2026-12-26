# Day 61 — A pandas to SQL phrasebook

**Module 13 of 16 · Pandas to SQL for fault detection**  
**Time:** about 45 minutes

[Course home](../README.md) · [← Day 60](../day060/README.md) · [Day 62 →](../day062/README.md)

## Plain English

You already know the operations. Only the spelling changes. This page is the one to keep open while you read an Open-FDD rule.

| You write in pandas | You write in SQL |
|---|---|
| `df[["ts", "value"]]` | `SELECT ts, value` |
| `df[df.value > 65]` | `WHERE value > 65` |
| `df.assign(err=df.sat - df.sp)` | `SELECT *, sat - sp AS err` |
| `df.groupby("equip").value.mean()` | `SELECT equip, avg(value) ... GROUP BY equip` |
| `g[g > 60]` after a groupby | `HAVING avg(value) > 60` |
| `a.merge(b, on="ts")` | `a JOIN b USING (ts)` |
| `a.merge(b, on="ts", how="left")` | `a LEFT JOIN b USING (ts)` |
| `df.pivot(index="ts", columns="role")` | `max(value) FILTER (WHERE role = 'sat') AS sat ... GROUP BY ts` |
| `s.shift(1)` | `lag(value) OVER (ORDER BY ts)` |
| `df.groupby("equip").value.shift(1)` | `lag(value) OVER (PARTITION BY equip ORDER BY ts)` |
| `s.rolling("1h").mean()` | `avg(value) OVER (ORDER BY ts RANGE BETWEEN INTERVAL '1 hour' PRECEDING AND CURRENT ROW)` |
| `s.cumsum()` | `sum(value) OVER (ORDER BY ts)` |
| `np.where(cond, 1, 0)` | `CASE WHEN cond THEN 1 ELSE 0 END` |
| `s.fillna(0)` | `coalesce(value, 0)` |
| `df.sort_values("ts").head(5)` | `ORDER BY ts LIMIT 5` |

Two differences matter more than the spelling.

**A table has no order.** A DataFrame remembers the order of its rows. A table does not. Any answer that depends on order needs its own `ORDER BY`, and `lag`, `cumsum` and `rolling` need it inside the `OVER (...)`.

**`PARTITION BY` is the groupby inside a window.** Forget it, and the last sample of AHU-1 becomes the "previous sample" of AHU-2. It is the most common bug in a fault rule, and it gives an answer that looks fine.

One small trap: pandas' `rolling("1h")` leaves out the sample exactly one hour back, and SQL's `RANGE ... 1 hour PRECEDING` includes it.

## SQL

The script is [`lesson.sql`](lesson.sql). Open it in pgAdmin's Query Tool on `hvac_learning`, or run `psql -d hvac_learning -f lesson.sql`.

```sql
SET client_min_messages TO WARNING;

SELECT '1. Pivot: tall samples to one column per role' AS section;

SELECT t.ts,
       max(t.value) FILTER (WHERE p.kind = 'supply_air_temp') AS sat,
       max(t.value) FILTER (WHERE p.kind = 'supply_air_temp_sp') AS sp,
       max(t.value) FILTER (WHERE p.kind = 'fan_status') AS fan
FROM hvac.telemetry AS t
JOIN hvac.points AS p USING (point_id)
WHERE p.equipment_id = 'AHU-1'
  AND t.ts >= TIMESTAMP '2024-01-18 07:30'
  AND t.ts < TIMESTAMP '2024-01-18 08:30'
GROUP BY t.ts
ORDER BY t.ts;

SELECT '2. groupby, mean, and a filter on the group' AS section;

SELECT p.equipment_id, round(avg(t.value), 2) AS mean_f
FROM hvac.telemetry AS t
JOIN hvac.points AS p USING (point_id)
WHERE p.kind = 'zone_air_temp'
GROUP BY p.equipment_id
HAVING avg(t.value) > 73
ORDER BY mean_f DESC;

SELECT '3. shift(1) per equipment: the first row of each unit has no previous sample' AS section;

SELECT p.equipment_id, t.ts, t.value,
       lag(t.value) OVER (PARTITION BY p.equipment_id ORDER BY t.ts) AS previous
FROM hvac.telemetry AS t
JOIN hvac.points AS p USING (point_id)
WHERE p.kind = 'supply_air_temp'
  AND t.ts >= TIMESTAMP '2024-01-09 08:00'
  AND t.ts < TIMESTAMP '2024-01-09 08:30'
ORDER BY p.equipment_id, t.ts;
```

## Python

From the repository root, with the virtual environment active: `python day061/lesson.py`.

```python
"""Day 61. The same three questions in pandas and in SQL, and a check that the answers are equal."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

import pandas as pd

from db import engine


def main() -> None:
    db = engine()
    tall = pd.read_sql_query(
        """SELECT p.equipment_id, p.kind, t.ts, t.value::float AS value
           FROM hvac.telemetry AS t JOIN hvac.points AS p USING (point_id)""", db)

    # pivot
    one = tall[tall.equipment_id == "AHU-1"].pivot(index="ts", columns="kind", values="value")
    wide = pd.read_sql_query(
        """SELECT t.ts, (max(t.value) FILTER (WHERE p.kind = 'supply_air_temp'))::float AS sat
           FROM hvac.telemetry AS t JOIN hvac.points AS p USING (point_id)
           WHERE p.equipment_id = 'AHU-1' GROUP BY t.ts ORDER BY t.ts""", db, index_col="ts")
    print("pivot equal:", wide.sat.equals(one.supply_air_temp.rename("sat")))

    # groupby
    zones = tall[tall.kind == "zone_air_temp"]
    means = zones.groupby("equipment_id").value.mean().round(2)
    sql = pd.read_sql_query(
        """SELECT p.equipment_id, round(avg(t.value), 2)::float AS mean_f
           FROM hvac.telemetry AS t JOIN hvac.points AS p USING (point_id)
           WHERE p.kind = 'zone_air_temp' GROUP BY 1""", db, index_col="equipment_id").mean_f
    print("groupby equal:", (sql - means).abs().max() < 0.011)

    # shift: with and without the group
    sat = tall[tall.kind == "supply_air_temp"].sort_values(["equipment_id", "ts"])
    right = sat.groupby("equipment_id").value.shift(1)
    wrong = sat.value.shift(1)
    print("rows without a previous sample, grouped:", int(right.isna().sum()))
    print("rows without a previous sample, not grouped:", int(wrong.isna().sum()))


if __name__ == "__main__":
    main()
```

## Expected results

From `lesson.sql`:

```text
section                    
-----------------------------------------------
 1. Pivot: tall samples to one column per role
(1 row)

         ts          |  sat  |  sp   | fan  
---------------------+-------+-------+------
 2024-01-18 07:30:00 | 55.02 | 55.00 | 1.00
 2024-01-18 07:45:00 | 55.07 | 55.00 | 1.00
 2024-01-18 08:00:00 | 67.67 | 55.00 | 1.00
 2024-01-18 08:15:00 | 67.58 | 55.00 | 1.00
(4 rows)

                   section                   
---------------------------------------------
 2. groupby, mean, and a filter on the group
(1 row)

 equipment_id | mean_f 
--------------+--------
 VAV-A3       |  73.26
(1 row)

                                   section                                    
------------------------------------------------------------------------------
 3. shift(1) per equipment: the first row of each unit has no previous sample
(1 row)

 equipment_id |         ts          | value | previous 
--------------+---------------------+-------+----------
 AHU-1        | 2024-01-09 08:00:00 | 54.94 |         
 AHU-1        | 2024-01-09 08:15:00 | 54.77 |    54.94
 AHU-2        | 2024-01-09 08:00:00 | 54.84 |         
 AHU-2        | 2024-01-09 08:15:00 | 54.94 |    54.84
 AHU-3        | 2024-01-09 08:00:00 | 54.83 |         
 AHU-3        | 2024-01-09 08:15:00 | 54.96 |    54.83
(6 rows)
```

From `lesson.py`:

```text
pivot equal: True
groupby equal: True
rows without a previous sample, grouped: 3
rows without a previous sample, not grouped: 1
```

## In Open-FDD

Open any rule in Open-FDD's `sql/fdd/postgres/rules/`. You will meet `CASE WHEN`, `LAG(...) OVER (PARTITION BY equipment_id ORDER BY timestamp_utc)` and `MAX(CASE WHEN ...)`. That is most of the language those rules use.

## Exercise

In pandas you would write `df.groupby(df.ts.dt.hour).value.mean()`. Write it in SQL for `SITE.OAT`: the mean outdoor temperature per hour of the day, for hours 6, 12 and 18 only. Return `hour` and `mean_oat`, rounded to one decimal.

## Answer key

<details>
<summary>Answer key</summary>

`extract(hour FROM ts)` is `.dt.hour`. The filter on hours goes in `WHERE`, before the grouping.

```sql
SET client_min_messages TO WARNING;

SELECT extract(hour FROM ts)::int AS hour,
       round(avg(value), 1) AS mean_oat
FROM hvac.telemetry
WHERE point_id = 'SITE.OAT'
  AND extract(hour FROM ts) IN (6, 12, 18)
GROUP BY 1
ORDER BY 1;
```

```text
hour | mean_oat 
------+----------
    6 |     25.4
   12 |     38.0
   18 |     36.7
(3 rows)
```

</details>

[Course home](../README.md) · [← Day 60](../day060/README.md) · [Day 62 →](../day062/README.md)

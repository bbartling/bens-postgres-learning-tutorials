# Day 65 — One whole fault rule, in SQL and in pandas

**Module 13 of 16 · Pandas to SQL for fault detection**  
**Time:** about 60 minutes

[Course home](../README.md) · [← Day 64](../day064/README.md) · [Day 66 →](../day066/README.md)

## Plain English

Now put the pieces together: pivot, unknown, streak, hours. The rule is "supply air more than 3 °F from setpoint while the fan runs, for at least half an hour".

Read the query from top to bottom. Each `WITH` block is one step you would do in pandas, and it has a name:

| Block | In pandas |
|---|---|
| `wide` | `pivot` |
| `base` | `np.select`, the only block with HVAC in it |
| `held` | time to the next row |
| `lagged`, `grp` | `(raw != raw.shift()).cumsum()` |
| `ranked` | `groupby(streak).cumsum()` |
| last `SELECT` | `groupby(equipment).sum()` |

All the engineering is in `base`: five lines. The rest is the same for every rule. That is why Open-FDD keeps the engineering in a short file per rule and the rest in shared pieces.

Look at AHU-1's covered hours. They are 6 hours short of the others. That is the morning of 11 January, when its supply sensor was missing while the fan ran. The rule says so instead of calling that time healthy. With the fan off, nothing else has to be known: off is a complete answer.

The Python script does the same in pandas and checks that both agree.

## SQL

The script is [`lesson.sql`](lesson.sql). Open it in pgAdmin's Query Tool on `hvac_learning`, or run `psql -d hvac_learning -f lesson.sql`.

```sql
SET client_min_messages TO WARNING;

SELECT 'Supply air away from setpoint, all air handlers, 21 days' AS section;

WITH wide AS (                                       -- one row per time, one column per role
    SELECT p.equipment_id, t.ts,
           max(t.value) FILTER (WHERE p.kind = 'supply_air_temp') AS sat,
           max(t.value) FILTER (WHERE p.kind = 'supply_air_temp_sp') AS sp,
           max(t.value) FILTER (WHERE p.kind = 'fan_status') AS fan
    FROM hvac.telemetry AS t
    JOIN hvac.points AS p USING (point_id)
    WHERE p.equipment_id LIKE 'AHU-%'
    GROUP BY p.equipment_id, t.ts
),
base AS (                                            -- the engineering: 1 fault, 0 fine, NULL unknown
    SELECT equipment_id, ts,
           CASE WHEN fan = 0 THEN 0
                WHEN sat IS NULL OR sp IS NULL OR fan IS NULL THEN NULL
                WHEN abs(sat - sp) > 3 THEN 1
                ELSE 0 END AS raw_fault
    FROM wide
),
held AS (                                            -- the time each row stands for
    SELECT *, extract(epoch FROM lead(ts) OVER (PARTITION BY equipment_id ORDER BY ts) - ts) / 3600 AS hours
    FROM base
),
lagged AS (
    SELECT *, CASE WHEN raw_fault = lag(raw_fault) OVER (PARTITION BY equipment_id ORDER BY ts) THEN 0 ELSE 1 END AS is_new
    FROM held
),
grp AS (
    SELECT *, sum(is_new) OVER (PARTITION BY equipment_id ORDER BY ts) AS streak FROM lagged
),
ranked AS (
    SELECT *, sum(hours) OVER (PARTITION BY equipment_id, streak ORDER BY ts) AS streak_hours FROM grp
)
SELECT equipment_id,
       round(coalesce(sum(hours) FILTER (WHERE raw_fault = 1 AND streak_hours >= 0.5), 0), 2) AS fault_hours,
       round(sum(hours) FILTER (WHERE raw_fault IS NOT NULL), 2) AS covered_hours
FROM ranked
GROUP BY equipment_id
ORDER BY equipment_id;
```

## Python

From the repository root, with the virtual environment active: `python day065/lesson.py`.

```python
"""Day 65. The rule of lesson.sql written in pandas, and a check that both give the same hours."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

import numpy as np
import pandas as pd

from db import connect, engine
from text_table import print_table


def rule(wide: pd.DataFrame) -> tuple[float, float]:
    """Fault hours and covered hours of one air handler. Columns: sat, sp, fan. Index: time."""
    unknown = wide[["sat", "sp", "fan"]].isna().any(axis=1)
    raw = pd.Series(np.select([wide.fan == 0, unknown, (wide.sat - wide.sp).abs() > 3], [0, np.nan, 1], 0), index=wide.index)
    hours = -wide.index.to_series().diff(-1).dt.total_seconds() / 3600
    same = raw.eq(raw.shift())                      # NaN never equals NaN, as in SQL
    streak = (~same).cumsum()
    streak_hours = hours.groupby(streak).cumsum()
    return hours[(raw == 1) & (streak_hours >= 0.5)].sum(), hours[raw.notna()].sum()


def main() -> None:
    tall = pd.read_sql_query(
        """SELECT p.equipment_id, p.kind, t.ts, t.value::float AS value
           FROM hvac.telemetry AS t JOIN hvac.points AS p USING (point_id)
           WHERE p.kind IN ('supply_air_temp', 'supply_air_temp_sp', 'fan_status')""", engine())
    names = {"supply_air_temp": "sat", "supply_air_temp_sp": "sp", "fan_status": "fan"}
    pandas_rows = []
    for equipment, rows in tall.groupby("equipment_id"):
        wide = rows.pivot(index="ts", columns="kind", values="value").rename(columns=names)
        fault, covered = rule(wide)
        pandas_rows.append((equipment, f"{fault:.2f}", f"{covered:.2f}"))
    print_table(["equipment_id", "fault_hours", "covered_hours"], pandas_rows)

    query = (Path(__file__).parent / "lesson.sql").read_text(encoding="utf-8")
    query = query[query.index("WITH wide"):]
    with connect() as conn:
        sql_rows = [tuple(str(cell) for cell in row) for row in conn.execute(query)]
    print("SQL and pandas agree:", sql_rows == pandas_rows)


if __name__ == "__main__":
    main()
```

## Expected results

From `lesson.sql`:

```text
section                          
----------------------------------------------------------
 Supply air away from setpoint, all air handlers, 21 days
(1 row)

 equipment_id | fault_hours | covered_hours 
--------------+-------------+---------------
 AHU-1        |       15.50 |        497.75
 AHU-2        |        0.00 |        503.75
 AHU-3        |        0.00 |        503.75
(3 rows)
```

From `lesson.py`:

```text
equipment_id | fault_hours | covered_hours
-------------+-------------+--------------
AHU-1        | 15.50       | 497.75       
AHU-2        | 0.00        | 503.75       
AHU-3        | 0.00        | 503.75       
(3 rows)
SQL and pandas agree: True
```

## In Open-FDD

This is how Open-FDD is tested. Every one of its 92 SQL rules has a pandas twin. Both run on the same data, and the build fails when they differ by more than rounding. The SQL is the product. The pandas is the proof.

## Exercise

Change one number in `base`: a band of 15 °F instead of 3 °F. How many fault hours are left on AHU-1? Think first: the deck runs near 67.5 °F against 55 °F.

## Answer key

<details>
<summary>Answer key</summary>

None. 12.5 °F is inside a 15 °F band. Only the `base` block changed, and nothing else had to be understood to change it.

```sql
SET client_min_messages TO WARNING;

WITH wide AS (                                       -- one row per time, one column per role
    SELECT p.equipment_id, t.ts,
           max(t.value) FILTER (WHERE p.kind = 'supply_air_temp') AS sat,
           max(t.value) FILTER (WHERE p.kind = 'supply_air_temp_sp') AS sp,
           max(t.value) FILTER (WHERE p.kind = 'fan_status') AS fan
    FROM hvac.telemetry AS t
    JOIN hvac.points AS p USING (point_id)
    WHERE p.equipment_id = 'AHU-1'
    GROUP BY p.equipment_id, t.ts
),
base AS (                                            -- the engineering: 1 fault, 0 fine, NULL unknown
    SELECT equipment_id, ts,
           CASE WHEN fan = 0 THEN 0
                WHEN sat IS NULL OR sp IS NULL OR fan IS NULL THEN NULL
                WHEN abs(sat - sp) > 15 THEN 1
                ELSE 0 END AS raw_fault
    FROM wide
),
held AS (                                            -- the time each row stands for
    SELECT *, extract(epoch FROM lead(ts) OVER (PARTITION BY equipment_id ORDER BY ts) - ts) / 3600 AS hours
    FROM base
),
lagged AS (
    SELECT *, CASE WHEN raw_fault = lag(raw_fault) OVER (PARTITION BY equipment_id ORDER BY ts) THEN 0 ELSE 1 END AS is_new
    FROM held
),
grp AS (
    SELECT *, sum(is_new) OVER (PARTITION BY equipment_id ORDER BY ts) AS streak FROM lagged
),
ranked AS (
    SELECT *, sum(hours) OVER (PARTITION BY equipment_id, streak ORDER BY ts) AS streak_hours FROM grp
)
SELECT equipment_id,
       round(coalesce(sum(hours) FILTER (WHERE raw_fault = 1 AND streak_hours >= 0.5), 0), 2) AS fault_hours,
       round(sum(hours) FILTER (WHERE raw_fault IS NOT NULL), 2) AS covered_hours
FROM ranked
GROUP BY equipment_id
ORDER BY equipment_id;
```

```text
equipment_id | fault_hours | covered_hours 
--------------+-------------+---------------
 AHU-1        |        0.00 |        497.75
(1 row)
```

</details>

[Course home](../README.md) · [← Day 64](../day064/README.md) · [Day 66 →](../day066/README.md)

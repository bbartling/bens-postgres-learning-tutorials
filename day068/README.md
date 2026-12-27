# Day 68 — Run a real Open-FDD rule

**Module 14 of 16 · Inside Open-FDD's database**  
**Time:** about 50 minutes

[Course home](../README.md) · [← Day 67](../day067/README.md) · [Day 69 →](../day069/README.md)

## Plain English

Today nothing is a teaching version. The script takes rules out of the published `open-fdd` package and runs them on the campus.

A run has four steps, and they are the same for every rule:

1. **Create the input tables.** Every rule reads a table called `history`: one row per time, one column per role. It is a `TEMP` table. It belongs to one connection and vanishes with it, so two runs cannot disturb each other.
2. **Fill it.** Pivot the samples of one air handler from tall to wide, in SI units.
3. **Run the rule's SQL.** It is one `SELECT`. It never writes.
4. **Store the answer** in `fdd.rule_result`.

The two planted faults come out to the hour. AHU-1's hot deck is 16.0 hours: two days, 08:00 to 16:00. AHU-2 heats and cools at once for 4.0 hours.

Your own rule on Day 65 said 15.5 hours. Nobody is wrong. You confirm after 30 minutes, so the first quarter of an hour of each day did not count. Open-FDD confirms this rule after 10 minutes. The confirm time is part of the rule. Write it next to every number you report.

`covered_hours` is the time the rule could judge. `active_hours` is the part when the fan really ran. `fault_pct` is measured against the active hours, because a unit that is off cannot be out of range.

The SQL half builds one `history` row by hand, so you can see that there is no magic in it.

## SQL

The script is [`lesson.sql`](lesson.sql). Open it in pgAdmin's Query Tool on `hvac_learning`, or run `psql -d hvac_learning -f lesson.sql`.

```sql
SET client_min_messages TO WARNING;

SELECT '1. A piece of the history table a rule reads' AS section;

SELECT ts AT TIME ZONE 'America/Chicago' AS local_time,
       round(max(value) FILTER (WHERE role = 'discharge_air_temperature')::numeric, 2) AS discharge_air_temperature,
       round(max(value) FILTER (WHERE role = 'discharge_air_temperature_setpoint')::numeric, 2) AS setpoint,
       max(value) FILTER (WHERE role = 'supply_fan_operating_status') AS fan_status
FROM fdd.input_sample
JOIN fdd.point USING (site_id, point_key)
WHERE equipment_id = 'AHU-1'
  AND ts >= TIMESTAMPTZ '2024-01-18 07:45 America/Chicago'
  AND ts < TIMESTAMPTZ '2024-01-18 08:30 America/Chicago'
GROUP BY ts
ORDER BY ts;
```

## Python

From the repository root, with the virtual environment active: `python day068/lesson.py`.

```python
"""Day 68. Take three rules from the published open-fdd package, run them on every air handler, and store the results."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from db import connect
from openfdd_run import create_inputs, fill_history, run_rule
from setup_openfdd import SITE, pack
from text_table import print_table

RULES = ("AHU-SATDEV", "AHU-SIMUL", "AHU-OA-DMP-POS")


def status(row: dict) -> str:
    """The three answers a rule can give. No covered time is never a pass."""
    if row["fault_hours"] is None or not row["covered_hours"]:
        return "INCONCLUSIVE"
    return "FAULT" if row["fault_hours"] > 0 else "PASS"


def main() -> None:
    rules = pack()
    shown = []
    with connect() as conn, conn.cursor() as cur:
        cur.execute("DELETE FROM fdd.rule_result WHERE site_id = %s", (SITE,))
        cur.execute("SELECT min(ts), max(ts) FROM fdd.sample WHERE site_id = %s", (SITE,))
        start, end = cur.fetchone()
        for equipment in ("AHU-1", "AHU-2", "AHU-3"):
            create_inputs(cur, rules)
            fill_history(cur, SITE, equipment)
            for rule_id in RULES:
                row = run_rule(cur, rules, rule_id)[0]
                verdict = status(row)
                cur.execute(
                    """INSERT INTO fdd.rule_result
                           (site_id, equipment_id, rule_id, window_start, window_end, status, fault_hours, covered_hours, fault_pct, engine)
                       VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, 'course')""",
                    (SITE, equipment, rule_id, start, end, verdict, row["fault_hours"], row["covered_hours"], row["fault_pct"]))
                hours = "" if row["fault_hours"] is None else f"{row['fault_hours']:.2f}"
                shown.append((equipment, rule_id, verdict, hours, f"{row['covered_hours']:.2f}"))
    print_table(["equipment", "rule", "status", "fault_hours", "covered_hours"], shown)


if __name__ == "__main__":
    main()
```

## Expected results

From `lesson.sql`:

```text
section                    
----------------------------------------------
 1. A piece of the history table a rule reads
(1 row)

     local_time      | discharge_air_temperature | setpoint | fan_status 
---------------------+---------------------------+----------+------------
 2024-01-18 07:45:00 |                     12.82 |    12.78 |          1
 2024-01-18 08:00:00 |                     19.82 |    12.78 |          1
 2024-01-18 08:15:00 |                     19.77 |    12.78 |          1
(3 rows)
```

From `lesson.py`:

```text
equipment | rule           | status       | fault_hours | covered_hours
----------+----------------+--------------+-------------+--------------
AHU-1     | AHU-SATDEV     | FAULT        | 16.00       | 498.75       
AHU-1     | AHU-SIMUL      | PASS         | 0.00        | 503.75       
AHU-1     | AHU-OA-DMP-POS | INCONCLUSIVE |             | 0.00         
AHU-2     | AHU-SATDEV     | PASS         | 0.00        | 503.75       
AHU-2     | AHU-SIMUL      | FAULT        | 4.00        | 503.75       
AHU-2     | AHU-OA-DMP-POS | INCONCLUSIVE |             | 0.00         
AHU-3     | AHU-SATDEV     | PASS         | 0.00        | 503.75       
AHU-3     | AHU-SIMUL      | PASS         | 0.00        | 503.75       
AHU-3     | AHU-OA-DMP-POS | INCONCLUSIVE |             | 0.00         
(9 rows)
```

## In Open-FDD

`AHU-OA-DMP-POS` compares a damper's command with its position feedback. The campus has no feedback point, so the rule answers INCONCLUSIVE, not PASS. On a real site that list of INCONCLUSIVE rules is your shopping list for points to map.

Look at AHU-1's covered hours for `AHU-SATDEV`: 498.75, five less than the others. Its supply air sensor was missing for six hours on 11 January. Open-FDD carries the last reading for one hour (Day 63), then stops judging. Your own rule on Day 65 did the same without the hour. `AHU-SIMUL` does not read that sensor, so it keeps all its hours. The course uses rules 5.2.2; releases up to 5.2.1 showed 503.75 here.

## Exercise

Without Python: how many rows does `history` get for one air handler? It is one row per distinct time. Count them for AHU-3 from `fdd.sample`. Name the column `history_rows`.

## Answer key

<details>
<summary>Answer key</summary>

21 days of 96 samples. If a real site gives you two or three times as many rows as you expect, its points do not report at the same instants. Day 63 is why that matters.

```sql
SET client_min_messages TO WARNING;

SELECT count(DISTINCT s.ts) AS history_rows
FROM fdd.sample AS s
JOIN fdd.point AS p USING (site_id, point_key)
WHERE p.equipment_id = 'AHU-3';
```

```text
history_rows 
--------------
         2016
(1 row)
```

</details>

[Course home](../README.md) · [← Day 67](../day067/README.md) · [Day 69 →](../day069/README.md)

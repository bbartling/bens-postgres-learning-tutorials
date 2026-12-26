# Day 63 — Carry a value for one hour, and no longer

**Module 13 of 16 · Pandas to SQL for fault detection**  
**Time:** about 50 minutes

[Course home](../README.md) · [← Day 62](../day062/README.md) · [Day 64 →](../day064/README.md)

## Plain English

Points do not report together. A zone sensor reports every 5 minutes. Its setpoint reports when somebody changes it. The fan status comes from another controller, seven seconds later. A rule reads one row at a time, so it needs all of them **on the same row**.

pandas has a function for that: `pd.merge_asof(..., tolerance=pd.Timedelta("1h"))`. For each row it takes the latest earlier value, but only if that value is not too old. Those are the two rules to remember:

1. **Never from the future.** A value that arrives at 08:05 was not known at 08:00.
2. **Never too old.** A setpoint from last Tuesday is not evidence about today.

Day 25 carried a value forward without a limit. That is fine for a chart. In a fault rule it is dangerous: a sensor that died keeps "reading" 72.0 forever, and the rule keeps passing.

The script shows two ways to write it. The first, `LEFT JOIN LATERAL`, reads like the sentence: "for this row, the newest earlier sample". The second keeps the newest `[time, value]` pair with a running maximum. It reads the table once, so it is much faster on a year of data.

## SQL

The script is [`lesson.sql`](lesson.sql). Open it in pgAdmin's Query Tool on `hvac_learning`, or run `psql -d hvac_learning -f lesson.sql`.

```sql
SET client_min_messages TO WARNING;

DROP TABLE IF EXISTS lab.zone, lab.setpoint;

-- A zone sensor every 15 minutes, and a setpoint that reported at 08:00 and 08:30 and then went silent.
CREATE TABLE lab.zone AS
SELECT ts, 74.0 AS zone_f
FROM generate_series(TIMESTAMP '2024-01-09 08:00', TIMESTAMP '2024-01-09 10:15', INTERVAL '15 minutes') AS ts;

CREATE TABLE lab.setpoint (ts timestamp, setpoint_f numeric);
INSERT INTO lab.setpoint VALUES ('2024-01-09 08:00', 70), ('2024-01-09 08:30', 71);

SELECT '1. For each row, the newest earlier setpoint, at most one hour old' AS section;

SELECT z.ts::time AS at, z.zone_f, s.setpoint_f, s.ts::time AS reported_at
FROM lab.zone AS z
LEFT JOIN LATERAL (
    SELECT ts, setpoint_f
    FROM lab.setpoint
    WHERE ts <= z.ts AND ts >= z.ts - INTERVAL '1 hour'
    ORDER BY ts DESC
    LIMIT 1
) AS s ON true
ORDER BY z.ts;

SELECT '2. The same answer with a running maximum of [time, value]' AS section;

WITH both_on_one_clock AS (
    SELECT ts, zone_f, setpoint_f, extract(epoch FROM ts)::float8 AS epoch
    FROM lab.zone FULL JOIN lab.setpoint USING (ts)
),
seen AS (
    SELECT ts, zone_f, epoch,
           max(CASE WHEN setpoint_f IS NOT NULL THEN ARRAY[epoch, setpoint_f::float8] END)
               OVER (ORDER BY ts ROWS UNBOUNDED PRECEDING) AS latest
    FROM both_on_one_clock
)
SELECT count(*) AS rows,
       count(*) FILTER (WHERE epoch - latest[1] <= 3600) AS setpoint_known,
       count(*) FILTER (WHERE epoch - latest[1] > 3600) AS setpoint_unknown
FROM seen
WHERE zone_f IS NOT NULL;
```

## Expected results

From `lesson.sql`:

```text
section                               
--------------------------------------------------------------------
 1. For each row, the newest earlier setpoint, at most one hour old
(1 row)

    at    | zone_f | setpoint_f | reported_at 
----------+--------+------------+-------------
 08:00:00 |   74.0 |         70 | 08:00:00
 08:15:00 |   74.0 |         70 | 08:00:00
 08:30:00 |   74.0 |         71 | 08:30:00
 08:45:00 |   74.0 |         71 | 08:30:00
 09:00:00 |   74.0 |         71 | 08:30:00
 09:15:00 |   74.0 |         71 | 08:30:00
 09:30:00 |   74.0 |         71 | 08:30:00
 09:45:00 |   74.0 |            | 
 10:00:00 |   74.0 |            | 
 10:15:00 |   74.0 |            | 
(10 rows)

                          section                           
------------------------------------------------------------
 2. The same answer with a running maximum of [time, value]
(1 row)

 rows | setpoint_known | setpoint_unknown 
------+----------------+------------------
   10 |              7 |                3
(1 row)
```

## In Open-FDD

Open-FDD 5.2.2 does this once, before any rule runs, in a file called `history_align.sql`. It uses the running maximum of section 2, with one hour for equipment points and 25 minutes for weather. Without it, a VAV box and the fan of its air handler never share a row, and rules reported PASS on boxes that had a fault all day.

## Exercise

How long is a setpoint known if the limit is 30 minutes instead of an hour? Change the interval in the first query and count the rows where `setpoint_f` is not blank. Return one number named `known`.

## Answer key

<details>
<summary>Answer key</summary>

Rows 08:00 to 09:00: five. After that the setpoint is unknown, and a rule must not judge the zone.

```sql
SET client_min_messages TO WARNING;

SELECT count(s.setpoint_f) AS known
FROM generate_series(TIMESTAMP '2024-01-09 08:00', TIMESTAMP '2024-01-09 10:15', INTERVAL '15 minutes') AS z(ts)
LEFT JOIN LATERAL (
    SELECT setpoint_f
    FROM (VALUES (TIMESTAMP '2024-01-09 08:00', 70), (TIMESTAMP '2024-01-09 08:30', 71)) AS sp(ts, setpoint_f)
    WHERE sp.ts <= z.ts AND sp.ts >= z.ts - INTERVAL '30 minutes'
    ORDER BY sp.ts DESC
    LIMIT 1
) AS s ON true;
```

```text
known 
-------
     5
(1 row)
```

</details>

[Course home](../README.md) · [← Day 62](../day062/README.md) · [Day 64 →](../day064/README.md)

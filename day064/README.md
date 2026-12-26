# Day 64 — Confirm a fault: streaks

**Module 13 of 16 · Pandas to SQL for fault detection**  
**Time:** about 55 minutes

[Course home](../README.md) · [← Day 63](../day063/README.md) · [Day 65 →](../day065/README.md)

## Plain English

One hot sample is noise. Thirty minutes of hot samples is a service call. So every rule needs a confirm time, and that means finding **streaks**: runs of rows in a row with the same answer.

In pandas you know the trick:

```python
streak = (raw != raw.shift()).cumsum()
```

Every time the answer changes, the counter goes up by one. All rows of one streak share a number. SQL does the same in three steps, and Open-FDD's rules use exactly these names:

1. `lagged`: is this row different from the one before? `lag(...)`
2. `grp`: a running sum of those changes. That is the `cumsum`.
3. `ranked`: how long has this streak lasted so far?

Time is the other half. A row is not "one sample", it is the time until the next row. That is `lead(ts) - ts`. If the next row is more than an hour away, nobody knows what happened in between, so the row counts zero time and the streak ends.

The script uses ten made-up rows, so you can check every number by hand: one short blip, one real fault, and a hole in the data.

## SQL

The script is [`lesson.sql`](lesson.sql). Open it in pgAdmin's Query Tool on `hvac_learning`, or run `psql -d hvac_learning -f lesson.sql`.

```sql
SET client_min_messages TO WARNING;

DROP TABLE IF EXISTS lab.raw;

-- 1 = too hot, 0 = fine. A 15 minute blip, then a real fault, then a two hour hole in the data.
CREATE TABLE lab.raw (ts timestamp, raw_fault int);
INSERT INTO lab.raw VALUES
    ('2024-01-09 08:00', 0), ('2024-01-09 08:15', 1), ('2024-01-09 08:30', 0),
    ('2024-01-09 08:45', 1), ('2024-01-09 09:00', 1), ('2024-01-09 09:15', 1), ('2024-01-09 09:30', 1),
    ('2024-01-09 11:30', 1), ('2024-01-09 11:45', 0), ('2024-01-09 12:00', 0);

SELECT '1. Number the streaks and measure them' AS section;

WITH timed AS (
    SELECT ts, raw_fault,
           extract(epoch FROM lead(ts) OVER (ORDER BY ts) - ts) / 60 AS minutes_to_next
    FROM lab.raw
),
held AS (
    SELECT ts, raw_fault,
           CASE WHEN minutes_to_next <= 60 THEN minutes_to_next ELSE 0 END AS held_min,
           coalesce(minutes_to_next > 60, false) AS gap_after
    FROM timed
),
lagged AS (
    SELECT *, CASE WHEN raw_fault = lag(raw_fault) OVER (ORDER BY ts)
                    AND NOT lag(gap_after) OVER (ORDER BY ts) THEN 0 ELSE 1 END AS is_new
    FROM held
),
grp AS (
    SELECT *, sum(is_new) OVER (ORDER BY ts) AS streak FROM lagged
)
SELECT ts::time AS at, raw_fault, held_min::int AS held_min, streak,
       sum(held_min) OVER (PARTITION BY streak ORDER BY ts)::int AS streak_min
FROM grp
ORDER BY ts;
```

## Expected results

From `lesson.sql`:

```text
section                 
----------------------------------------
 1. Number the streaks and measure them
(1 row)

    at    | raw_fault | held_min | streak | streak_min 
----------+-----------+----------+--------+------------
 08:00:00 |         0 |       15 |      1 |         15
 08:15:00 |         1 |       15 |      2 |         15
 08:30:00 |         0 |       15 |      3 |         15
 08:45:00 |         1 |       15 |      4 |         15
 09:00:00 |         1 |       15 |      4 |         30
 09:15:00 |         1 |       15 |      4 |         45
 09:30:00 |         1 |        0 |      4 |         45
 11:30:00 |         1 |       15 |      5 |         15
 11:45:00 |         0 |       15 |      6 |         15
 12:00:00 |         0 |        0 |      6 |         15
(10 rows)
```

## In Open-FDD

Read `confirm_streak.sql` and `elapsed_hold.sql` in Open-FDD's `sql/fdd/postgres/fragments/`. They are this lesson with `PARTITION BY equipment_id` added. All rules that confirm a fault share them, so a fix there fixes every rule.

## Exercise

Using the streaks above, how many fault **minutes** are confirmed if a fault must last 30 minutes before it counts? Only rows where the streak has reached 30 minutes earn their time. Return one number named `confirmed_min`.

## Answer key

<details>
<summary>Answer key</summary>

The blip at 08:15 never reaches 30 minutes. In the long streak, 08:45 has 15 minutes, so the time counts from 09:00. The row at 09:30 is followed by a two hour hole and earns nothing.

```sql
SET client_min_messages TO WARNING;

WITH raw(ts, raw_fault) AS (
    VALUES (TIMESTAMP '2024-01-09 08:00', 0), ('2024-01-09 08:15', 1), ('2024-01-09 08:30', 0),
           ('2024-01-09 08:45', 1), ('2024-01-09 09:00', 1), ('2024-01-09 09:15', 1), ('2024-01-09 09:30', 1),
           ('2024-01-09 11:30', 1), ('2024-01-09 11:45', 0), ('2024-01-09 12:00', 0)
),
held AS (
    SELECT ts, raw_fault,
           coalesce(CASE WHEN lead(ts) OVER w - ts <= INTERVAL '1 hour'
                         THEN extract(epoch FROM lead(ts) OVER w - ts) / 60 END, 0) AS held_min,
           coalesce(lead(ts) OVER w - ts > INTERVAL '1 hour', false) AS gap_after
    FROM raw
    WINDOW w AS (ORDER BY ts)
),
lagged AS (
    SELECT *, CASE WHEN raw_fault = lag(raw_fault) OVER (ORDER BY ts)
                    AND NOT lag(gap_after) OVER (ORDER BY ts) THEN 0 ELSE 1 END AS is_new
    FROM held
),
grp AS (SELECT *, sum(is_new) OVER (ORDER BY ts) AS streak FROM lagged),
ranked AS (SELECT *, sum(held_min) OVER (PARTITION BY streak ORDER BY ts) AS streak_min FROM grp)
SELECT sum(held_min)::int AS confirmed_min
FROM ranked
WHERE raw_fault = 1 AND streak_min >= 30;
```

```text
confirmed_min 
---------------
            30
(1 row)
```

</details>

[Course home](../README.md) · [← Day 63](../day063/README.md) · [Day 65 →](../day065/README.md)

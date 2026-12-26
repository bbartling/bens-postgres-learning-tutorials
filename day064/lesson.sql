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

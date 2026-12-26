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

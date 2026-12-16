SET client_min_messages TO WARNING;

SELECT ts, change_f
FROM (
    SELECT ts,
           round((value - lag(value) OVER (ORDER BY ts))::numeric, 2) AS change_f
    FROM hvac.telemetry
    WHERE point_id = 'AHU-1.SAT'
      AND ts >= TIMESTAMP '2024-01-18 07:00:00'
      AND ts < TIMESTAMP '2024-01-18 09:00:00'
) AS jumps
WHERE change_f IS NOT NULL
ORDER BY abs(change_f) DESC
LIMIT 1;

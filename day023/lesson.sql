SET client_min_messages TO WARNING;

SELECT '1. AHU-1 supply air just before and after 08:00 on 18 January' AS section;

SELECT ts,
       value AS sat_f,
       lag(value) OVER (ORDER BY ts) AS previous_sat,
       round((value - lag(value) OVER (ORDER BY ts))::numeric, 2) AS change_f,
       lead(value) OVER (ORDER BY ts) AS next_sat
FROM hvac.telemetry
WHERE point_id = 'AHU-1.SAT'
  AND ts >= TIMESTAMP '2024-01-18 07:45:00'
  AND ts < TIMESTAMP '2024-01-18 08:30:00'
ORDER BY ts;

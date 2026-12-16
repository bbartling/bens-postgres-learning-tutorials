SET client_min_messages TO WARNING;

WITH sat AS (
    SELECT ts, value AS sat
    FROM hvac.telemetry
    WHERE point_id = 'AHU-1.SAT'
),
setpoint AS (
    SELECT ts, value AS sat_sp
    FROM hvac.telemetry
    WHERE point_id = 'AHU-1.SATSP'
),
fan AS (
    SELECT ts, value AS fan_on
    FROM hvac.telemetry
    WHERE point_id = 'AHU-1.FAN'
)
SELECT '1. Hot supply air on AHU-1, 18-19 January' AS section,
       count(*) AS fan_on_samples,
       count(*) FILTER (
           WHERE fan.fan_on = 1 AND sat.sat > setpoint.sat_sp + 3
       ) AS hot_samples
FROM sat
JOIN setpoint USING (ts)
JOIN fan USING (ts)
WHERE sat.ts >= TIMESTAMP '2024-01-18'
  AND sat.ts < TIMESTAMP '2024-01-20';

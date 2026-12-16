SET client_min_messages TO WARNING;

SELECT '1. AHU-2 supply air, raw and one-hour rolling mean' AS section;

SELECT ts,
       value AS sat_f,
       round(avg(value) OVER (
           ORDER BY ts
           ROWS BETWEEN 3 PRECEDING AND CURRENT ROW
       )::numeric, 2) AS rolling_1h
FROM hvac.telemetry
WHERE point_id = 'AHU-2.SAT'
  AND ts >= TIMESTAMP '2024-01-09 07:00:00'
  AND ts < TIMESTAMP '2024-01-09 09:00:00'
ORDER BY ts;

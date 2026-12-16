SET client_min_messages TO WARNING;

SELECT ts,
       value AS oat_f,
       round(avg(value) OVER (
           ORDER BY ts
           ROWS BETWEEN 3 PRECEDING AND CURRENT ROW
       )::numeric, 2) AS rolling_1h
FROM hvac.telemetry
WHERE point_id = 'SITE.OAT'
  AND ts >= TIMESTAMP '2024-01-09 08:00:00'
  AND ts < TIMESTAMP '2024-01-09 09:00:00'
ORDER BY ts;

SET client_min_messages TO WARNING;

SELECT round(avg(value), 2) AS mean_oat
FROM hvac.telemetry
WHERE point_id = 'SITE.OAT'
  AND ts >= TIMESTAMP '2024-01-15'
  AND ts < TIMESTAMP '2024-01-16';

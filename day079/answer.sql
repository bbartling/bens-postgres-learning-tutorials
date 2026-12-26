SET client_min_messages TO WARNING;

SELECT count(*) AS samples
FROM hvac.telemetry
WHERE point_id = 'SITE.OAT'
  AND ts >= TIMESTAMP '2024-01-10'
  AND ts < TIMESTAMP '2024-01-11';

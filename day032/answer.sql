SET client_min_messages TO WARNING;

EXPLAIN
SELECT value
FROM hvac.telemetry
WHERE point_id = 'AHU-2.SAT'
  AND ts = TIMESTAMP '2024-01-09 08:00:00';

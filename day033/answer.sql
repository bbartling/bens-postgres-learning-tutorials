SET client_min_messages TO WARNING;

SELECT count(*) AS hot_samples
FROM hvac.telemetry
WHERE point_id = 'AHU-1.SAT'
  AND value > 65;

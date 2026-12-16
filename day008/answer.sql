SET client_min_messages TO WARNING;

SELECT count(*) FILTER (WHERE value IS NULL) AS blanks
FROM hvac.telemetry
WHERE point_id = 'AHU-2.MAT';

SET client_min_messages TO WARNING;

SELECT round((percentile_cont(0.90) WITHIN GROUP (ORDER BY value))::numeric, 2) AS p90
FROM hvac.telemetry
WHERE point_id = 'SITE.OAT';

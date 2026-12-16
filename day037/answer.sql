SET client_min_messages TO WARNING;

SELECT count(*) AS samples,
       round((percentile_cont(0.5) WITHIN GROUP (ORDER BY value))::numeric, 2) AS median_f
FROM hvac.telemetry
WHERE point_id = 'VAV-A1.ZT';

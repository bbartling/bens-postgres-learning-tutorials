SET client_min_messages TO WARNING;

SELECT '1. Percentiles of VAV-A3 zone temperature' AS section;

SELECT round((percentile_cont(0.10) WITHIN GROUP (ORDER BY value))::numeric, 2) AS p10,
       round((percentile_cont(0.50) WITHIN GROUP (ORDER BY value))::numeric, 2) AS p50,
       round((percentile_cont(0.90) WITHIN GROUP (ORDER BY value))::numeric, 2) AS p90
FROM hvac.telemetry
WHERE point_id = 'VAV-A3.ZT';

SELECT '2. Histogram from 68 F to 78 F, five bins' AS section;

SELECT width_bucket(value, 68, 78, 5) AS bucket,
       round(min(value), 2) AS low_f,
       round(max(value), 2) AS high_f,
       count(*) AS samples
FROM hvac.telemetry
WHERE point_id = 'VAV-A3.ZT'
GROUP BY bucket
ORDER BY bucket;

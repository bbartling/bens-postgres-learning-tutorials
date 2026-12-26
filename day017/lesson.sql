SET client_min_messages TO WARNING;

SELECT '1. Heating valve, first week, mean against median' AS section;

SELECT round(avg(value), 2) AS mean_pct,
       round((percentile_cont(0.5) WITHIN GROUP (ORDER BY value))::numeric, 2) AS median_pct,
       count(value) AS samples
FROM hvac.telemetry
WHERE point_id = 'AHU-1.HTG'
  AND ts >= TIMESTAMP '2024-01-08'
  AND ts < TIMESTAMP '2024-01-15';

SELECT '2. Most common fan sample' AS section;

SELECT mode() WITHIN GROUP (ORDER BY value) AS usual_fan_status,
       count(*) FILTER (WHERE value = 0) AS off_samples,
       count(*) FILTER (WHERE value = 1) AS on_samples
FROM hvac.telemetry
WHERE point_id = 'AHU-1.FAN';

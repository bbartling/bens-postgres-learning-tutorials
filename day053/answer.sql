SET client_min_messages TO WARNING;

SELECT equipment_id,
       bucket,
       round(avg_f::numeric, 2) AS avg_f,
       samples
FROM ts.sat_hourly
WHERE equipment_id = 'AHU-2'
  AND bucket = TIMESTAMPTZ '2024-01-18 08:00:00+00';

SET client_min_messages TO WARNING;

SELECT extract(hour FROM ts)::int AS hour,
       round(avg(value), 1) AS mean_oat
FROM hvac.telemetry
WHERE point_id = 'SITE.OAT'
  AND extract(hour FROM ts) IN (6, 12, 18)
GROUP BY 1
ORDER BY 1;

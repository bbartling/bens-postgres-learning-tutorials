SET client_min_messages TO WARNING;

SELECT '1. Zone temperature steadiness, 22-23 January' AS section;

SELECT p.equipment_id,
       round(min(t.value), 2) AS min_f,
       round(max(t.value), 2) AS max_f,
       round(stddev_samp(t.value)::numeric, 3) AS stddev_f,
       count(t.value) AS samples
FROM hvac.telemetry AS t
JOIN hvac.points AS p ON p.point_id = t.point_id
WHERE p.kind = 'zone_air_temp'
  AND t.ts >= TIMESTAMP '2024-01-22'
  AND t.ts < TIMESTAMP '2024-01-24'
GROUP BY p.equipment_id
ORDER BY stddev_f, p.equipment_id;

SET client_min_messages TO WARNING;

SELECT p.equipment_id,
       round(stddev_samp(t.value)::numeric, 3) AS stddev_f
FROM hvac.telemetry AS t
JOIN hvac.points AS p ON p.point_id = t.point_id
WHERE p.kind = 'zone_air_temp'
  AND t.ts >= TIMESTAMP '2024-01-22'
  AND t.ts < TIMESTAMP '2024-01-23'
GROUP BY p.equipment_id
ORDER BY stddev_f, p.equipment_id
LIMIT 1;

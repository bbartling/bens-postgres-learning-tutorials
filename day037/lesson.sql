SET client_min_messages TO WARNING;

SELECT '1. Mean zone temperature on 9 January' AS section;

SELECT p.equipment_id,
       round(avg(t.value), 2) AS mean_f
FROM hvac.telemetry AS t
JOIN hvac.points AS p ON p.point_id = t.point_id
WHERE p.kind = 'zone_air_temp'
  AND t.ts >= TIMESTAMP '2024-01-09'
  AND t.ts < TIMESTAMP '2024-01-10'
GROUP BY p.equipment_id
ORDER BY p.equipment_id;

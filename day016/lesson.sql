SET client_min_messages TO WARNING;

SELECT '1. Supply air on 18 January' AS section;

SELECT p.equipment_id,
       round(min(t.value), 2) AS min_f,
       round(avg(t.value), 2) AS mean_f,
       round(max(t.value), 2) AS max_f,
       count(t.value) AS samples
FROM hvac.telemetry AS t
JOIN hvac.points AS p ON p.point_id = t.point_id
WHERE p.kind = 'supply_air_temp'
  AND t.ts >= TIMESTAMP '2024-01-18'
  AND t.ts < TIMESTAMP '2024-01-19'
GROUP BY p.equipment_id
ORDER BY p.equipment_id;

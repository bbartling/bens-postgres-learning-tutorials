SET client_min_messages TO WARNING;

SELECT '1. Points per equipment type' AS section;

SELECT e.equipment_type,
       count(*) AS points
FROM hvac.points AS p
JOIN hvac.equipment AS e ON e.equipment_id = p.equipment_id
GROUP BY e.equipment_type
ORDER BY points DESC, e.equipment_type;

SELECT '2. A wide report built from the tall tables' AS section;

SELECT e.equipment_id,
       max(p.point_id) FILTER (WHERE p.kind = 'supply_air_temp') AS sat,
       max(p.point_id) FILTER (WHERE p.kind = 'fan_status') AS fan,
       count(p.point_id) AS point_count
FROM hvac.equipment AS e
LEFT JOIN hvac.points AS p ON p.equipment_id = e.equipment_id
WHERE e.equipment_type = 'AHU'
GROUP BY e.equipment_id
ORDER BY e.equipment_id;

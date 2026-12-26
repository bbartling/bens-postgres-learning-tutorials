SET client_min_messages TO WARNING;

SELECT '1. What the extract is for, asked in SQL' AS section;

SELECT e.equipment_id AS ahu,
       p.point_id AS sensor
FROM hvac.equipment AS e
JOIN hvac.points AS p ON p.equipment_id = e.equipment_id
WHERE e.equipment_type = 'AHU'
  AND p.kind = 'supply_air_temp'
ORDER BY ahu;

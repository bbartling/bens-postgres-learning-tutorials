SET client_min_messages TO WARNING;

SELECT count(*) AS supply_rows
FROM hvac.points AS p
JOIN hvac.equipment AS e ON e.equipment_id = p.equipment_id
WHERE e.equipment_type = 'AHU'
  AND p.kind = 'supply_air_temp';

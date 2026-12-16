SET client_min_messages TO WARNING;

SELECT '1. AHUs in the database with no supply-air point' AS section;

SELECT e.equipment_id
FROM hvac.equipment AS e
WHERE e.equipment_type = 'AHU'
  AND NOT EXISTS (
      SELECT 1
      FROM hvac.points AS p
      WHERE p.equipment_id = e.equipment_id
        AND p.kind = 'supply_air_temp'
  )
ORDER BY e.equipment_id;

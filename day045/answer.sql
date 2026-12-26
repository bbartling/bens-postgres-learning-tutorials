SET client_min_messages TO WARNING;

SELECT count(*) AS ahus_missing_supply_in_the_database
FROM hvac.equipment AS e
WHERE e.equipment_type = 'AHU'
  AND NOT EXISTS (
      SELECT 1
      FROM hvac.points AS p
      WHERE p.equipment_id = e.equipment_id
        AND p.kind = 'supply_air_temp'
  );

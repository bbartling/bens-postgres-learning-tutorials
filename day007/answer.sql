SET client_min_messages TO WARNING;

SELECT equipment_id, serves
FROM hvac.equipment
WHERE equipment_type = 'VAV'
  AND building_id = 'BLDG-B'
ORDER BY equipment_id;

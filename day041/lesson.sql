SET client_min_messages TO WARNING;

SELECT '1. The same air handlers, from the table' AS section;

SELECT equipment_id
FROM hvac.equipment
WHERE equipment_type = 'AHU'
ORDER BY equipment_id;

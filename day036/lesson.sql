SET client_min_messages TO WARNING;

SELECT '1. Same question, from SQL' AS section;

SELECT version();

SELECT '2. Air handlers' AS section;

SELECT equipment_id, name, serves
FROM hvac.equipment
WHERE equipment_type = 'AHU'
ORDER BY equipment_id;

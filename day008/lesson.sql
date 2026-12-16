SET client_min_messages TO WARNING;

SELECT '1. Equipment types, one of each' AS section;

SELECT DISTINCT equipment_type
FROM hvac.equipment
ORDER BY equipment_type;

SELECT '2. Blank building ids, shown as text so you can see them' AS section;

SELECT equipment_id,
       equipment_type,
       COALESCE(building_id, '(blank)') AS building_id
FROM hvac.equipment
ORDER BY hvac.equipment.building_id NULLS LAST, equipment_id;

SELECT '3. Blank mixed-air values on AHU-2' AS section;

SELECT count(*) AS rows,
       count(value) AS values_present,
       count(*) FILTER (WHERE value IS NULL) AS blanks
FROM hvac.telemetry
WHERE point_id = 'AHU-2.MAT';

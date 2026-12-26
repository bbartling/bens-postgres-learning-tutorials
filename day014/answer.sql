SET client_min_messages TO WARNING;

SELECT e.equipment_id, e.serves
FROM hvac.equipment AS e
LEFT JOIN hvac.buildings AS b ON b.building_id = e.building_id
WHERE b.building_id IS NULL
ORDER BY e.equipment_id;

SET client_min_messages TO WARNING;

SELECT parent_equipment_id AS ahu,
       count(*) AS vavs
FROM hvac.equipment
WHERE equipment_type = 'VAV'
GROUP BY parent_equipment_id
ORDER BY ahu;

SET client_min_messages TO WARNING;

SELECT count(*) AS vavs
FROM hvac.equipment
WHERE equipment_type = 'VAV';

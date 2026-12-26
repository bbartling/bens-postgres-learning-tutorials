SET client_min_messages TO WARNING;

CREATE SCHEMA IF NOT EXISTS fdd;

CREATE OR REPLACE VIEW fdd.v_point_map AS
SELECT p.point_id,
       p.equipment_id,
       e.equipment_type,
       e.building_id,
       p.kind,
       p.unit,
       p.brick_class
FROM hvac.points AS p
JOIN hvac.equipment AS e ON e.equipment_id = p.equipment_id;

SELECT '1. How many points the map knows' AS section;

SELECT count(*) AS points
FROM fdd.v_point_map;

SELECT '2. Supply air, by the role, not by a pasted point name' AS section;

SELECT equipment_id, point_id, kind, brick_class
FROM fdd.v_point_map
WHERE kind = 'supply_air_temp'
ORDER BY equipment_id;

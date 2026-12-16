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

SELECT count(*) AS zone_sensors
FROM fdd.v_point_map
WHERE brick_class = 'Zone_Air_Temperature_Sensor';

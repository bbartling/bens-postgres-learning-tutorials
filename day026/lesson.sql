SET client_min_messages TO WARNING;

DROP VIEW IF EXISTS hvac.v_point_directory;

CREATE VIEW hvac.v_point_directory AS
SELECT p.point_id,
       p.kind,
       p.unit,
       p.brick_class,
       e.equipment_id,
       e.equipment_type,
       e.building_id
FROM hvac.points AS p
JOIN hvac.equipment AS e ON e.equipment_id = p.equipment_id;

SELECT '1. Boiler points through the view' AS section;

SELECT point_id, kind, unit, equipment_type
FROM hvac.v_point_directory
WHERE equipment_id = 'BLR-1'
ORDER BY point_id;

SELECT '2. The view is a query, listed in the catalog' AS section;

SELECT table_schema, table_name
FROM information_schema.views
WHERE table_schema = 'hvac'
  AND table_name = 'v_point_directory';

SET client_min_messages TO WARNING;

SELECT '1. Points on one VAV, with the equipment name beside them' AS section;

SELECT p.point_id,
       p.kind,
       e.name AS equipment_name
FROM hvac.points AS p
JOIN hvac.equipment AS e ON e.equipment_id = p.equipment_id
WHERE p.equipment_id = 'VAV-A1'
ORDER BY p.point_id;

SELECT '2. How many equipment rows each join keeps' AS section;

SELECT
    (SELECT count(*) FROM hvac.equipment) AS equipment_rows,
    (SELECT count(*)
     FROM hvac.equipment AS e
     JOIN hvac.buildings AS b ON b.building_id = e.building_id) AS inner_join_rows,
    (SELECT count(*)
     FROM hvac.equipment AS e
     LEFT JOIN hvac.buildings AS b ON b.building_id = e.building_id) AS left_join_rows;

SELECT '3. Equipment a left join keeps and an inner join drops' AS section;

SELECT e.equipment_id,
       e.equipment_type,
       COALESCE(b.name, '(no building)') AS building_name
FROM hvac.equipment AS e
LEFT JOIN hvac.buildings AS b ON b.building_id = e.building_id
WHERE b.building_id IS NULL
ORDER BY e.equipment_id;

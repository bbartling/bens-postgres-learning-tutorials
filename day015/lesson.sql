SET client_min_messages TO WARNING;

SELECT '1. Points by building and equipment type' AS section;

SELECT b.name AS building,
       e.equipment_type,
       count(DISTINCT e.equipment_id) AS equipment,
       count(p.point_id) AS points
FROM hvac.buildings AS b
JOIN hvac.equipment AS e ON e.building_id = b.building_id
LEFT JOIN hvac.points AS p ON p.equipment_id = e.equipment_id
GROUP BY b.name, e.equipment_type
ORDER BY b.name, e.equipment_type;

SELECT '2. Which AHU feeds which VAV' AS section;

SELECT parent.equipment_id AS ahu,
       child.equipment_id AS vav,
       child.serves
FROM hvac.equipment AS child
JOIN hvac.equipment AS parent
  ON parent.equipment_id = child.parent_equipment_id
ORDER BY parent.equipment_id, child.equipment_id;

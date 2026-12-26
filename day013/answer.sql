SET client_min_messages TO WARNING;

SELECT e.equipment_id,
       count(p.point_id) AS point_count
FROM hvac.equipment AS e
JOIN hvac.points AS p ON p.equipment_id = e.equipment_id
WHERE e.equipment_type = 'AHU'
GROUP BY e.equipment_id
ORDER BY e.equipment_id;

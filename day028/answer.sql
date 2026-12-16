SET client_min_messages TO WARNING;

WITH point_rows AS (
    SELECT e.building_id, p.point_id
    FROM hvac.points AS p
    JOIN hvac.equipment AS e ON e.equipment_id = p.equipment_id
    WHERE e.building_id IS NOT NULL
)
SELECT building_id, count(*) AS points
FROM point_rows
GROUP BY building_id
ORDER BY building_id;

SET client_min_messages TO WARNING;

SELECT '1. Brick roles for the same air handler' AS section;

SELECT point_id, brick_class
FROM hvac.points
WHERE equipment_id = 'AHU-1'
  AND point_id IN ('AHU-1.SAT', 'AHU-1.CLG')
ORDER BY point_id;

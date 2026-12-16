SET client_min_messages TO WARNING;

SELECT equipment_id, count(*) AS samples
FROM ts.sat
GROUP BY equipment_id
ORDER BY equipment_id;

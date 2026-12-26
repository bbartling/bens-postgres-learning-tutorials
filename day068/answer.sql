SET client_min_messages TO WARNING;

SELECT count(DISTINCT s.ts) AS history_rows
FROM fdd.sample AS s
JOIN fdd.point AS p USING (site_id, point_key)
WHERE p.equipment_id = 'AHU-3';

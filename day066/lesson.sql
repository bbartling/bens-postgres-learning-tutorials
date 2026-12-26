SET client_min_messages TO WARNING;

SELECT '1. What one row means: the primary key of each table' AS section;

SELECT c.relname AS table_name,
       string_agg(a.attname, ', ' ORDER BY k.place) AS primary_key
FROM pg_index AS i
JOIN pg_class AS c ON c.oid = i.indrelid
JOIN pg_namespace AS n ON n.oid = c.relnamespace
CROSS JOIN LATERAL unnest(i.indkey) WITH ORDINALITY AS k(attnum, place)
JOIN pg_attribute AS a ON a.attrelid = c.oid AND a.attnum = k.attnum
WHERE i.indisprimary
  AND n.nspname = 'fdd'
  AND c.relname IN ('point', 'sample', 'rule_config', 'rule_result')
GROUP BY c.relname
ORDER BY c.relname;

SELECT '2. The points of one air handler: name in the building, role in the rules' AS section;

SELECT point_key, role, source_unit, unit
FROM fdd.point
WHERE equipment_id = 'AHU-1'
ORDER BY point_key;

SELECT '3. The same reading, as stored and as a rule sees it' AS section;

SELECT s.point_key, s.ts AT TIME ZONE 'America/Chicago' AS local_time,
       s.value AS stored, p.source_unit,
       round(i.value::numeric, 2) AS rule_sees, p.unit
FROM fdd.sample AS s
JOIN fdd.point AS p USING (site_id, point_key)
JOIN fdd.input_sample AS i USING (site_id, point_key, ts)
WHERE s.point_key IN ('AHU-1.SAT', 'AHU-1.HTG')
  AND s.ts = TIMESTAMPTZ '2024-01-18 09:00 America/Chicago'
ORDER BY s.point_key;

SET client_min_messages TO WARNING;

SET TIME ZONE 'UTC';
DELETE FROM fdd.rule_result WHERE site_id = 'demo';

INSERT INTO fdd.rule_result (site_id, equipment_id, rule_id, window_start, window_end, rule_hash, status, fault_hours, covered_hours, created_at)
VALUES ('demo', 'AHU-1', 'AHU-SATDEV', '2024-01-18', '2024-01-19', 'v1', 'FAULT', 8, 24, '2024-01-19 00:05'),
       ('demo', 'AHU-1', 'AHU-SATDEV', '2024-01-18', '2024-01-19', 'v2', 'FAULT', 7.5, 24, '2024-01-20 09:00'),
       ('demo', 'AHU-1', 'AHU-SIMUL',  '2024-01-18', '2024-01-19', 'v1', 'PASS', 0, 24, '2024-01-19 00:05'),
       ('demo', 'AHU-2', 'AHU-SATDEV', '2024-01-18', '2024-01-19', 'v1', 'INCONCLUSIVE', NULL, 0, '2024-01-19 00:05');

SELECT '1. Summing everything counts the re-run twice' AS section;

SELECT equipment_id, sum(fault_hours) AS wrong_hours
FROM fdd.rule_result
WHERE site_id = 'demo' AND rule_id = 'AHU-SATDEV'
GROUP BY equipment_id
ORDER BY equipment_id;

SELECT '2. The newest row per unit and rule' AS section;

SELECT DISTINCT ON (equipment_id, rule_id)
       equipment_id, rule_id, status, fault_hours, covered_hours, rule_hash
FROM fdd.rule_result
WHERE site_id = 'demo'
ORDER BY equipment_id, rule_id, created_at DESC;

SELECT '3. Run the same hour again: the row is replaced, not doubled' AS section;

INSERT INTO fdd.rule_result (site_id, equipment_id, rule_id, window_start, window_end, rule_hash, status, fault_hours, covered_hours)
VALUES ('demo', 'AHU-1', 'AHU-SIMUL', '2024-01-18', '2024-01-19', 'v1', 'FAULT', 1, 24)
ON CONFLICT (site_id, equipment_id, rule_id, subject_key, window_start, window_end, rule_hash, config_hash)
DO UPDATE SET status = excluded.status, fault_hours = excluded.fault_hours, covered_hours = excluded.covered_hours
RETURNING rule_id, status, fault_hours;

SELECT count(*) AS rows_for_that_rule
FROM fdd.rule_result
WHERE site_id = 'demo' AND rule_id = 'AHU-SIMUL';

DELETE FROM fdd.rule_result WHERE site_id = 'demo';

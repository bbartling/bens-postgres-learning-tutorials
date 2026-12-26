SET client_min_messages TO WARNING;

SELECT equipment_id, rule_id, status, round(fault_hours::numeric, 1) AS fault_hours
FROM (
    SELECT DISTINCT ON (equipment_id, rule_id) *
    FROM fdd.rule_result
    WHERE site_id = 'campus'
    ORDER BY equipment_id, rule_id, created_at DESC
) AS newest
WHERE status <> 'PASS'
ORDER BY status, equipment_id;

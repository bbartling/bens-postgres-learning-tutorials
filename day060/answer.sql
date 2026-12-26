SET client_min_messages TO WARNING;

SELECT fault_id, rule_family, point_id, description
FROM hvac.injected_faults
WHERE rule_family = 'NULL_VALUE';

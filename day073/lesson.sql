SET client_min_messages TO WARNING;

SELECT '1. Ready or not, per rule' AS section;

SELECT computation_id AS rule,
       count(*) FILTER (WHERE conforms) AS ready,
       count(*) FILTER (WHERE NOT conforms) AS not_ready
FROM fdd.rdf_validation_status
WHERE site_id = 'campus'
GROUP BY computation_id
ORDER BY computation_id;

SELECT '2. The to-do list' AS section;

SELECT e.equipment_id, v.computation_id AS rule, v.reason_code, v.missing_roles
FROM fdd.rdf_validation_status AS v
JOIN fdd.rdf_equipment AS e USING (site_id, equipment_uri)
WHERE v.site_id = 'campus' AND NOT v.conforms
ORDER BY e.equipment_id, v.computation_id;

SELECT '3. The binding of one rule on one unit' AS section;

SELECT b.role, b.is_required, b.external_ref_id, b.target_si_unit, round(b.si_scale::numeric, 4) AS si_scale
FROM fdd.rdf_point_bindings AS b
JOIN fdd.rdf_equipment AS e USING (site_id, equipment_uri)
WHERE b.site_id = 'campus' AND e.equipment_id = 'AHU-1' AND b.computation_id = 'AHU-SATDEV'
ORDER BY b.role;

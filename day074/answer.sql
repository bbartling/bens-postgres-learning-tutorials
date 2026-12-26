SET client_min_messages TO WARNING;

SELECT e.equipment_id,
       count(b.external_ref_id) AS points_found,
       v.missing_roles
FROM fdd.rdf_equipment AS e
JOIN fdd.rdf_validation_status AS v USING (site_id, equipment_uri)
JOIN fdd.rdf_point_bindings AS b USING (site_id, equipment_uri, computation_id)
WHERE e.site_id = 'campus'
  AND e.equipment_id = 'AHU-4'
  AND v.computation_id = 'AHU-SATDEV'
GROUP BY e.equipment_id, v.missing_roles;

SET client_min_messages TO WARNING;

SELECT b.role, b.external_ref_id
FROM fdd.rdf_point_bindings AS b
JOIN fdd.rdf_equipment AS e USING (site_id, equipment_uri)
WHERE b.site_id = 'campus'
  AND e.equipment_id = 'AHU-2'
  AND b.computation_id = 'AHU-SIMUL'
  AND b.external_ref_id IS NOT NULL
ORDER BY b.role;

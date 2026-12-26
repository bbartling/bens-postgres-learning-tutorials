SET client_min_messages TO WARNING;

SELECT '1. What the bindings loader does, in one short query' AS section;

SELECT e.equipment_id,
       count(DISTINCT h.timestamp_utc) AS history_rows,
       count(DISTINCT b.role) AS roles_bound
FROM fdd.rdf_point_bindings AS b
JOIN fdd.rdf_equipment AS e USING (site_id, equipment_uri)
JOIN fdd.rdf_validation_status AS v USING (site_id, equipment_uri, computation_id, subject_id)
JOIN fdd.historian AS h USING (site_id, external_ref_id)
WHERE b.site_id = 'campus'
  AND b.computation_id = 'AHU-SATDEV'
  AND v.conforms
GROUP BY e.equipment_id
ORDER BY e.equipment_id;

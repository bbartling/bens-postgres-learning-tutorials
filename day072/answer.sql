SET client_min_messages TO WARNING;

BEGIN;

UPDATE fdd.rdf_point_bindings
SET external_ref_id = 'AHU-4.SATSP', binding_scope = 'own', value_count = 1, si_scale = 5/9.0, si_offset = -32*5/9.0
WHERE site_id = 'demo'
  AND equipment_uri = 'ex:AHU_4'
  AND role = 'discharge_air_temperature_setpoint'
RETURNING role, external_ref_id, value_count;

ROLLBACK;

SET client_min_messages TO WARNING;

DELETE FROM fdd.rdf_validation_status WHERE site_id = 'demo';
DELETE FROM fdd.rdf_point_bindings WHERE site_id = 'demo';
DELETE FROM fdd.rdf_equipment WHERE site_id = 'demo';

INSERT INTO fdd.rdf_equipment VALUES
    ('demo', 'ex:AHU_1', 'AHU-1', 'AHU', 'AHU-1', 'model-1', now()),
    ('demo', 'ex:AHU_4', 'AHU-4', 'AHU', 'AHU-4', 'model-1', now());

INSERT INTO fdd.rdf_point_bindings
    (site_id, equipment_uri, computation_id, role, is_required, external_ref_id, binding_scope, target_si_unit, si_scale, si_offset, value_count)
VALUES ('demo', 'ex:AHU_1', 'AHU-SATDEV', 'discharge_air_temperature',          true, 'AHU-1.SAT',   'own',     'DEG_C', 5/9.0, -32*5/9.0, 1),
       ('demo', 'ex:AHU_1', 'AHU-SATDEV', 'discharge_air_temperature_setpoint', true, 'AHU-1.SATSP', 'own',     'DEG_C', 5/9.0, -32*5/9.0, 1),
       ('demo', 'ex:AHU_4', 'AHU-SATDEV', 'discharge_air_temperature',          true, 'AHU-4.SAT',   'own',     'DEG_C', 5/9.0, -32*5/9.0, 1),
       ('demo', 'ex:AHU_4', 'AHU-SATDEV', 'discharge_air_temperature_setpoint', true, NULL,          'unbound', 'DEG_C', 1,     0,         0);

-- The stamp follows from the bindings: every required role needs exactly one point.
INSERT INTO fdd.rdf_validation_status
    (site_id, equipment_uri, computation_id, shape_uri, shape_version, conforms, assessment_status, reason_code, missing_roles, model_hash, validated_at)
SELECT site_id, equipment_uri, computation_id, 'ex:RuleAhuSatdev', 'course-1',
       bool_and(value_count = 1),
       CASE WHEN bool_and(value_count = 1) THEN 'ELIGIBLE' ELSE 'NOT_ASSESSED' END,
       CASE WHEN bool_or(value_count = 0) THEN 'MISSING_REQUIRED_ROLE'
            WHEN bool_or(value_count > 1) THEN 'AMBIGUOUS_ROLE_BINDING' END,
       string_agg(role, ', ') FILTER (WHERE value_count = 0),
       'model-1', now()
FROM fdd.rdf_point_bindings
WHERE site_id = 'demo' AND is_required
GROUP BY site_id, equipment_uri, computation_id;

SELECT '1. The bindings: one row per role' AS section;

SELECT e.equipment_id, b.role, b.external_ref_id, b.value_count
FROM fdd.rdf_point_bindings AS b
JOIN fdd.rdf_equipment AS e USING (site_id, equipment_uri)
WHERE b.site_id = 'demo'
ORDER BY e.equipment_id, b.role;

SELECT '2. The stamp: who may run the rule, and what is missing' AS section;

SELECT e.equipment_id, v.computation_id, v.conforms, v.assessment_status, v.reason_code, v.missing_roles
FROM fdd.rdf_validation_status AS v
JOIN fdd.rdf_equipment AS e USING (site_id, equipment_uri)
WHERE v.site_id = 'demo'
ORDER BY e.equipment_id;

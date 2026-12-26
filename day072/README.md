# Day 72 — The three binding tables

**Module 15 of 16 · From RDF and SHACL to tables**  
**Time:** about 45 minutes

[Course home](../README.md) · [← Day 71](../day071/README.md) · [Day 73 →](../day073/README.md)

## Plain English

You could create one table per shape, as Day 71 did, and Shifty on Day 47 does exactly that. With 92 rules it would be 92 tables, and every new rule would change the database. Nobody wants that.

Open-FDD turns it on its side. The **columns** of all those tables become **rows** of one table. The database never changes, however many rules or roles are added. This fixed set of tables is what people mean by the *RDF contract*: whoever fills them, by whatever means, can run the rules.

Three tables do the work:

| Table | One row says | Think of it as |
|---|---|---|
| `fdd.rdf_equipment` | this unit exists in the model | the row label |
| `fdd.rdf_point_bindings` | for this rule, this role of this unit is **that point**, with this unit conversion | one cell of the Day 71 table |
| `fdd.rdf_validation_status` | this unit is ready for this rule, or what is missing | the inspector's stamp |

Four columns are worth knowing by name:

* `computation_id`: the rule. The same sensor has one row per rule that uses it.
* `external_ref_id`: the name the **historian** knows. This is the bridge from the model to the readings.
* `value_count`: how many points matched. 0 is missing. 2 is a question for a human, and then nothing is bound.
* `conforms`: true or false. Only `true` may run.

The script fills the tables by hand for one good unit and one incomplete unit, under a site called `demo`.

## SQL

The script is [`lesson.sql`](lesson.sql). Open it in pgAdmin's Query Tool on `hvac_learning`, or run `psql -d hvac_learning -f lesson.sql`.

```sql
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
```

## Expected results

From `lesson.sql`:

```text
section              
-----------------------------------
 1. The bindings: one row per role
(1 row)

 equipment_id |                role                | external_ref_id | value_count 
--------------+------------------------------------+-----------------+-------------
 AHU-1        | discharge_air_temperature          | AHU-1.SAT       |           1
 AHU-1        | discharge_air_temperature_setpoint | AHU-1.SATSP     |           1
 AHU-4        | discharge_air_temperature          | AHU-4.SAT       |           1
 AHU-4        | discharge_air_temperature_setpoint |                 |           0
(4 rows)

                         section                         
---------------------------------------------------------
 2. The stamp: who may run the rule, and what is missing
(1 row)

 equipment_id | computation_id | conforms | assessment_status |      reason_code      |           missing_roles            
--------------+----------------+----------+-------------------+-----------------------+------------------------------------
 AHU-1        | AHU-SATDEV     | t        | ELIGIBLE          |                       | 
 AHU-4        | AHU-SATDEV     | f        | NOT_ASSESSED      | MISSING_REQUIRED_ROLE | discharge_air_temperature_setpoint
(2 rows)
```

## In Open-FDD

The contract lives in `open_fdd/rdf_bindings/contract/` with a README and the `CREATE TABLE` statements. Every primary key starts with `site_id`, so two buildings that both have an AHU-1 never mix. There are three more tables, for which unit feeds which, for design values, and for stable sensor ids.

## Exercise

Somebody finds the missing setpoint of AHU-4. Its historian name is `AHU-4.SATSP`. Inside a transaction, update the binding row and show it, then roll back. Return `role`, `external_ref_id` and `value_count`. Run the lesson first.

## Answer key

<details>
<summary>Answer key</summary>

After a real change you would also refresh the stamp. In production neither is edited by hand: you fix the building model and run the import again. Otherwise the next import overwrites your fix.

```sql
SET client_min_messages TO WARNING;

BEGIN;

UPDATE fdd.rdf_point_bindings
SET external_ref_id = 'AHU-4.SATSP', binding_scope = 'own', value_count = 1, si_scale = 5/9.0, si_offset = -32*5/9.0
WHERE site_id = 'demo'
  AND equipment_uri = 'ex:AHU_4'
  AND role = 'discharge_air_temperature_setpoint'
RETURNING role, external_ref_id, value_count;

ROLLBACK;
```

```text
role                | external_ref_id | value_count 
------------------------------------+-----------------+-------------
 discharge_air_temperature_setpoint | AHU-4.SATSP     |           1
(1 row)
```

</details>

[Course home](../README.md) · [← Day 71](../day071/README.md) · [Day 73 →](../day073/README.md)

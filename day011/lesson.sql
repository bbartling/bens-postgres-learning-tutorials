SET client_min_messages TO WARNING;

CREATE SCHEMA IF NOT EXISTS lab;

DROP TABLE IF EXISTS lab.pk_demo_result;
DROP TABLE IF EXISTS lab.equipment_pk;

CREATE TABLE lab.equipment_pk (
    equipment_id TEXT PRIMARY KEY,
    equipment_type TEXT NOT NULL
);

CREATE TABLE lab.pk_demo_result (
    what TEXT NOT NULL,
    detail TEXT NOT NULL
);

INSERT INTO lab.equipment_pk (equipment_id, equipment_type)
VALUES ('AHU-1', 'AHU');

DO $$
BEGIN
    INSERT INTO lab.equipment_pk (equipment_id, equipment_type)
    VALUES ('AHU-1', 'AHU');
    INSERT INTO lab.pk_demo_result (what, detail)
    VALUES ('duplicate insert', 'unexpectedly succeeded');
EXCEPTION
    WHEN unique_violation THEN
        INSERT INTO lab.pk_demo_result (what, detail)
        VALUES ('duplicate insert', SQLERRM);
END $$;

SELECT '1. The refusal' AS section;

SELECT what, detail FROM lab.pk_demo_result;

SELECT '2. The row that was kept' AS section;

SELECT equipment_id, equipment_type FROM lab.equipment_pk;

SELECT '3. Primary key of the real trend table' AS section;

SELECT kcu.column_name, kcu.ordinal_position
FROM information_schema.table_constraints AS tc
JOIN information_schema.key_column_usage AS kcu
  ON tc.constraint_name = kcu.constraint_name
 AND tc.table_schema = kcu.table_schema
 AND tc.table_name = kcu.table_name
WHERE tc.table_schema = 'hvac'
  AND tc.table_name = 'telemetry'
  AND tc.constraint_type = 'PRIMARY KEY'
ORDER BY kcu.ordinal_position;

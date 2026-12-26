SET client_min_messages TO WARNING;

CREATE SCHEMA IF NOT EXISTS lab;

DROP TABLE IF EXISTS lab.fk_result;
DROP TABLE IF EXISTS lab.pt;
DROP TABLE IF EXISTS lab.eq;

CREATE TABLE lab.eq (
    equipment_id TEXT PRIMARY KEY
);

CREATE TABLE lab.pt (
    point_id TEXT PRIMARY KEY,
    equipment_id TEXT NOT NULL REFERENCES lab.eq (equipment_id)
);

CREATE TABLE lab.fk_result (
    what TEXT NOT NULL,
    detail TEXT NOT NULL
);

INSERT INTO lab.eq (equipment_id) VALUES ('AHU-1');

INSERT INTO lab.pt (point_id, equipment_id)
VALUES ('AHU-1.SAT', 'AHU-1');

DO $$
BEGIN
    INSERT INTO lab.pt (point_id, equipment_id)
    VALUES ('GHOST.SAT', 'AHU-9');
    INSERT INTO lab.fk_result (what, detail)
    VALUES ('bad equipment id', 'unexpectedly succeeded');
EXCEPTION
    WHEN foreign_key_violation THEN
        INSERT INTO lab.fk_result (what, detail)
        VALUES ('bad equipment id', SQLERRM);
END $$;

SELECT '1. The refusal' AS section;

SELECT what, detail FROM lab.fk_result;

SELECT '2. The point that was allowed' AS section;

SELECT point_id, equipment_id FROM lab.pt ORDER BY point_id;

SELECT '3. Foreign keys on the real points table' AS section;

SELECT tc.constraint_name, kcu.column_name
FROM information_schema.table_constraints AS tc
JOIN information_schema.key_column_usage AS kcu
  ON tc.constraint_name = kcu.constraint_name
 AND tc.table_schema = kcu.table_schema
WHERE tc.table_schema = 'hvac'
  AND tc.table_name = 'points'
  AND tc.constraint_type = 'FOREIGN KEY'
ORDER BY kcu.column_name;

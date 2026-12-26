SET client_min_messages TO WARNING;

CREATE SCHEMA IF NOT EXISTS lab;

DROP TABLE IF EXISTS lab.schema_demo;

CREATE TABLE lab.schema_demo (
    note TEXT NOT NULL
);

INSERT INTO lab.schema_demo (note)
VALUES ('This table lives in the lab schema, not in public.');

SELECT '1. Where schema_demo actually landed' AS section;

SELECT table_schema, table_name
FROM information_schema.tables
WHERE table_name = 'schema_demo'
ORDER BY table_schema;

SELECT '2. The search path for this session' AS section;

SHOW search_path;

SELECT '3. The note' AS section;

SELECT note FROM lab.schema_demo;

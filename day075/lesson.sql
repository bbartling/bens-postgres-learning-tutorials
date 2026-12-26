SET client_min_messages TO WARNING;

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'course_reader') THEN DROP OWNED BY course_reader; DROP ROLE course_reader; END IF;
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'course_app') THEN DROP OWNED BY course_app; DROP ROLE course_app; END IF;
END $$;

-- NOLOGIN: practice roles. A real one has LOGIN PASSWORD '...', and the password never goes into a script.
CREATE ROLE course_reader NOLOGIN;
CREATE ROLE course_app NOLOGIN;

GRANT USAGE ON SCHEMA fdd TO course_reader, course_app;
GRANT SELECT ON ALL TABLES IN SCHEMA fdd TO course_reader, course_app;
GRANT INSERT, UPDATE ON fdd.rule_result TO course_app;
ALTER DEFAULT PRIVILEGES IN SCHEMA fdd GRANT SELECT ON TABLES TO course_reader;

SELECT '1. Who may do what' AS section;

SELECT r.role,
       has_table_privilege(r.role, 'fdd.sample', 'SELECT') AS read_samples,
       has_table_privilege(r.role, 'fdd.rule_result', 'INSERT') AS write_results,
       has_table_privilege(r.role, 'fdd.sample', 'DELETE') AS delete_samples,
       has_schema_privilege(r.role, 'hvac', 'USAGE') AS enter_hvac
FROM (VALUES ('course_app'), ('course_reader')) AS r(role)
ORDER BY r.role;

SELECT '2. Try it: read as the reader' AS section;

SET ROLE course_reader;
SELECT current_user AS i_am, count(*) AS points FROM fdd.point;

SELECT '3. Try it: delete as the reader' AS section;

DO $$
BEGIN
    DELETE FROM fdd.point;
    RAISE EXCEPTION 'the reader could delete';
EXCEPTION WHEN insufficient_privilege THEN
    NULL;   -- the answer we want
END $$;
SELECT count(*) AS points_still_there FROM fdd.point;
RESET ROLE;

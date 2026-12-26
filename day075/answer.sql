SET client_min_messages TO WARNING;

CREATE TABLE fdd.course_new (id int);

SELECT has_table_privilege('course_reader', 'fdd.course_new', 'SELECT') AS reader_can_see,
       has_table_privilege('course_app', 'fdd.course_new', 'SELECT') AS app_can_see;

DROP TABLE fdd.course_new;
ALTER DEFAULT PRIVILEGES IN SCHEMA fdd REVOKE SELECT ON TABLES FROM course_reader;
DROP OWNED BY course_reader, course_app;
DROP ROLE course_reader, course_app;

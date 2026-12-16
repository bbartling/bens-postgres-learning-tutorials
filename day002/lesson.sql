SET client_min_messages TO WARNING;

SELECT '1. Databases on this server' AS section;

SELECT datname AS database_name,
       pg_catalog.pg_get_userbyid(datdba) AS owner,
       pg_encoding_to_char(encoding) AS encoding
FROM pg_database
WHERE datname IN ('postgres', 'hvac_learning')
ORDER BY datname;

SELECT '2. Schemas in hvac_learning' AS section;

SELECT nspname AS schema_name
FROM pg_namespace
WHERE nspname IN ('public', 'hvac', 'lab', 'fdd', 'ts')
ORDER BY nspname;

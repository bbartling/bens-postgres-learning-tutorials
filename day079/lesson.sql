SET client_min_messages TO WARNING;

SELECT '1. Is the query statistics extension available on this server?' AS section;

SELECT name, installed_version IS NOT NULL AS installed
FROM pg_available_extensions
WHERE name = 'pg_stat_statements';

SET client_min_messages TO WARNING;

SELECT count(DISTINCT grantee) AS others
FROM information_schema.role_table_grants
WHERE table_schema = 'hvac'
  AND table_name = 'telemetry'
  AND grantee <> 'postgres';

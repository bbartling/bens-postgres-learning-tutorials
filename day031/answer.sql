SET client_min_messages TO WARNING;

SELECT indexname
FROM pg_indexes
WHERE schemaname = 'hvac'
  AND tablename = 'telemetry'
ORDER BY indexname;

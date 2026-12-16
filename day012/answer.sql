SET client_min_messages TO WARNING;

SELECT count(*) AS foreign_keys
FROM information_schema.table_constraints
WHERE table_schema = 'hvac'
  AND table_name = 'telemetry'
  AND constraint_type = 'FOREIGN KEY';

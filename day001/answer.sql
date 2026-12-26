SET client_min_messages TO WARNING;

SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'hvac'
  AND table_type = 'BASE TABLE'
ORDER BY table_name;

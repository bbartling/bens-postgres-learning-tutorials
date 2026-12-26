SET client_min_messages TO WARNING;

SELECT schema_name
FROM information_schema.schemata
WHERE schema_name IN ('public', 'hvac', 'lab', 'fdd', 'ts')
ORDER BY schema_name;

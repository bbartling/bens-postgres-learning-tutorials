SET client_min_messages TO WARNING;

SELECT '1. Who had ANALYZE by hand? The setup script did it for the big table' AS section;

SELECT relname, last_analyze IS NOT NULL AS analyzed_by_hand
FROM pg_stat_user_tables
WHERE schemaname = 'fdd' AND relname IN ('sample', 'point')
ORDER BY relname;

SELECT '2. The robot starts when this share of a table is dead' AS section;

SELECT name, setting
FROM pg_settings
WHERE name IN ('autovacuum', 'autovacuum_vacuum_scale_factor')
ORDER BY name;

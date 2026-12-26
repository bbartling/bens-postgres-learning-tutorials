SET client_min_messages TO WARNING;

SELECT '1. Your own connection, the way an administrator sees it' AS section;

SELECT state, count(*) AS connections
FROM pg_stat_activity
WHERE datname = current_database() AND pid = pg_backend_pid()
GROUP BY state;

SELECT '2. The two timeouts that save a night' AS section;

SELECT name, setting AS now_ms, short_desc
FROM pg_settings
WHERE name IN ('idle_in_transaction_session_timeout', 'lock_timeout')
ORDER BY name;

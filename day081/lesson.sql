SET client_min_messages TO WARNING;

SELECT '1. What each one needs to take effect' AS section;

SELECT name, context, unit
FROM pg_settings
WHERE name IN ('shared_buffers', 'effective_cache_size', 'work_mem', 'maintenance_work_mem',
               'max_connections', 'random_page_cost', 'log_min_duration_statement')
ORDER BY context, name;

SELECT '2. Give one session more memory for a heavy report' AS section;

SET work_mem = '64MB';
SELECT current_setting('work_mem') AS in_this_session;
RESET work_mem;

SELECT '3. Is something waiting for a restart?' AS section;

SELECT count(*) AS waiting_for_restart
FROM pg_settings
WHERE pending_restart;

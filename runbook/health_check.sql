-- Weekly health check of a fault detection database. It only reads.
-- Run it as a role that may see all activity: a superuser, or a member of pg_monitor.
-- Limits: change the numbers in the CASE lines to what is normal on your site.

SET client_min_messages TO WARNING;

WITH checks(place, check_name, is_ok, detail) AS (
    SELECT 1, 'newest reading', max(ts) > now() - INTERVAL '2 hours',
           'a reading in the last 2 hours? (Day 68)'
    FROM fdd.sample
    UNION ALL
    SELECT 2, 'readings from the future', coalesce(max(ts) <= now() + INTERVAL '10 minutes', true),
           'a clock or a time zone is wrong (Day 67)'
    FROM fdd.sample
    UNION ALL
    SELECT 3, 'connections in use', count(*) < 0.8 * current_setting('max_connections')::int,
           'less than 80 percent of max_connections (Day 81)'
    FROM pg_stat_activity
    UNION ALL
    SELECT 4, 'forgotten transactions', count(*) = 0,
           'idle in transaction for over 5 minutes (Day 76)'
    FROM pg_stat_activity
    WHERE state LIKE 'idle in transaction%' AND state_change < now() - INTERVAL '5 minutes'
    UNION ALL
    SELECT 5, 'waiting for a lock', count(*) = 0,
           'somebody is in the way (Day 76)'
    FROM pg_stat_activity
    WHERE wait_event_type = 'Lock'
    UNION ALL
    SELECT 6, 'dead rows', count(*) = 0,
           'a large table with over 20 percent dead rows (Day 78)'
    FROM pg_stat_user_tables
    WHERE n_dead_tup > 100000 AND n_dead_tup > 0.2 * n_live_tup
    UNION ALL
    SELECT 7, 'broken indexes', count(*) = 0,
           'an index build failed: drop it and build it again (Day 82)'
    FROM pg_index
    WHERE NOT indisvalid
    UNION ALL
    SELECT 8, 'transaction id age', max(age(datfrozenxid)) < 1000000000,
           'over 1 billion: autovacuum cannot keep up, act this week (Day 78)'
    FROM pg_database
    UNION ALL
    SELECT 9, 'settings waiting for a restart', count(*) = 0,
           'a change that is not active yet (Day 81)'
    FROM pg_settings
    WHERE pending_restart
)
SELECT check_name,
       CASE WHEN is_ok THEN 'ok' ELSE 'LOOK' END AS status,
       detail
FROM checks
ORDER BY place;

SET client_min_messages TO WARNING;

SELECT count(*) AS waiting
FROM pg_stat_activity
WHERE datname = current_database()
  AND wait_event_type = 'Lock';

SET client_min_messages TO WARNING;

SELECT name, context = 'postmaster' AS needs_restart
FROM pg_settings
WHERE name = 'log_min_duration_statement';

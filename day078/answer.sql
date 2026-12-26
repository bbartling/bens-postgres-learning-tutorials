SET client_min_messages TO WARNING;

SELECT round(current_setting('autovacuum_vacuum_threshold')::numeric
             + current_setting('autovacuum_vacuum_scale_factor')::numeric * 100000000) AS dead_rows_allowed;

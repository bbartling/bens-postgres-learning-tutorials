SET client_min_messages TO WARNING;

SELECT pg_size_pretty(pg_relation_size('hvac.telemetry')) AS heap,
       pg_size_pretty(pg_indexes_size('hvac.telemetry')) AS indexes;

SET client_min_messages TO WARNING;

SELECT count(*) AS chunks
FROM timescaledb_information.chunks
WHERE hypertable_schema = 'ts'
  AND hypertable_name = 'sat';

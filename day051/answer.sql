SET client_min_messages TO WARNING;

SELECT primary_dimension_type::text AS primary_dimension_type
FROM timescaledb_information.hypertables
WHERE hypertable_schema = 'ts'
  AND hypertable_name = 'reading';

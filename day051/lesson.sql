SET client_min_messages TO WARNING;

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_extension WHERE extname = 'timescaledb') THEN
        RAISE EXCEPTION
            'TimescaleDB is not installed in this database. See windows-setup/README.md. Days 1-50 do not need it.';
    END IF;
END $$;

SELECT '1. Extension version' AS section;

SELECT extversion AS timescaledb_version
FROM pg_extension
WHERE extname = 'timescaledb';

SELECT '2. The campus historian is not a hypertable' AS section;

SELECT count(*) AS campus_history_is_a_hypertable
FROM timescaledb_information.hypertables
WHERE hypertable_schema = 'hvac'
  AND hypertable_name = 'telemetry';

DROP SCHEMA IF EXISTS ts CASCADE;
CREATE SCHEMA ts;

CREATE TABLE ts.reading (
    equipment_id TEXT NOT NULL,
    ts TIMESTAMPTZ NOT NULL,
    value NUMERIC(8, 2) NOT NULL
);

DO $$
BEGIN
    PERFORM create_hypertable(
        'ts.reading',
        by_range('ts', INTERVAL '7 days'),
        if_not_exists => TRUE
    );
END $$;

SELECT '3. The empty hypertable, from the catalog' AS section;

SELECT hypertable_schema,
       hypertable_name,
       num_dimensions,
       num_chunks,
       compression_enabled,
       primary_dimension,
       primary_dimension_type::text AS primary_dimension_type
FROM timescaledb_information.hypertables
WHERE hypertable_schema = 'ts'
  AND hypertable_name = 'reading';

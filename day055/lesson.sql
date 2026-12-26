SET client_min_messages TO WARNING;

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_extension WHERE extname = 'timescaledb') THEN
        RAISE EXCEPTION
            'TimescaleDB is not installed in this database. See windows-setup/README.md. Days 1-50 do not need it.';
    END IF;
END $$;

SET TIME ZONE 'UTC';

DROP SCHEMA IF EXISTS ts CASCADE;
CREATE SCHEMA ts;

CREATE TABLE ts.sat (
    equipment_id TEXT NOT NULL,
    ts TIMESTAMPTZ NOT NULL,
    value NUMERIC(8, 2) NOT NULL
);

DO $$
BEGIN
    PERFORM create_hypertable(
        'ts.sat',
        by_range('ts', INTERVAL '7 days'),
        if_not_exists => TRUE
    );
END $$;

INSERT INTO ts.sat (equipment_id, ts, value)
SELECT p.equipment_id,
       t.ts AT TIME ZONE 'UTC',
       t.value
FROM hvac.telemetry AS t
JOIN hvac.points AS p ON p.point_id = t.point_id
WHERE p.kind = 'supply_air_temp'
  AND t.value IS NOT NULL;

DO $$
BEGIN
    PERFORM add_retention_policy('ts.sat', INTERVAL '365 days', if_not_exists => TRUE);
END $$;

SELECT '1. The policy is scheduled, not finished' AS section;

SELECT proc_name,
       hypertable_name::text AS hypertable_name,
       schedule_interval::text AS schedule_interval
FROM timescaledb_information.jobs
WHERE hypertable_schema = 'ts'
  AND hypertable_name = 'sat'
  AND proc_name = 'policy_retention';

SELECT '2. Drop chunks older than 18 January' AS section;

SELECT count(*) AS rows_before FROM ts.sat;

SELECT count(*) AS chunks_dropped
FROM (
    SELECT drop_chunks('ts.sat', older_than => TIMESTAMPTZ '2024-01-18 00:00:00+00')
) AS dropped;

SELECT count(*) AS rows_after FROM ts.sat;

SELECT min(ts) AS earliest_kept
FROM ts.sat;

DO $$
BEGIN
    PERFORM remove_retention_policy('ts.sat', if_exists => TRUE);
END $$;

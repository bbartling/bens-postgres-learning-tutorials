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

CREATE MATERIALIZED VIEW ts.sat_hourly
WITH (timescaledb.continuous) AS
SELECT equipment_id,
       time_bucket(INTERVAL '1 hour', ts) AS bucket,
       avg(value) AS avg_f,
       count(*) AS samples
FROM ts.sat
GROUP BY equipment_id, bucket
WITH NO DATA;

CALL refresh_continuous_aggregate('ts.sat_hourly', NULL, NULL);

SELECT '1. AHU-1, a normal morning' AS section;

SELECT bucket, round(avg_f::numeric, 2) AS avg_f, samples
FROM ts.sat_hourly
WHERE equipment_id = 'AHU-1'
  AND bucket >= TIMESTAMPTZ '2024-01-09 08:00:00+00'
  AND bucket < TIMESTAMPTZ '2024-01-09 12:00:00+00'
ORDER BY bucket;

SELECT '2. AHU-1, the hot-deck morning' AS section;

SELECT bucket, round(avg_f::numeric, 2) AS avg_f, samples
FROM ts.sat_hourly
WHERE equipment_id = 'AHU-1'
  AND bucket >= TIMESTAMPTZ '2024-01-18 08:00:00+00'
  AND bucket < TIMESTAMPTZ '2024-01-18 12:00:00+00'
ORDER BY bucket;

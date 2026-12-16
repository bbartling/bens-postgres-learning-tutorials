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

CREATE TABLE ts.flat_temp (
    equipment_id TEXT NOT NULL,
    ts TIMESTAMPTZ NOT NULL,
    value NUMERIC(8, 2) NOT NULL
);

DO $$
BEGIN
    PERFORM create_hypertable(
        'ts.flat_temp',
        by_range('ts', INTERVAL '7 days'),
        if_not_exists => TRUE
    );
END $$;

INSERT INTO ts.flat_temp (equipment_id, ts, value)
SELECT 'AHU-1',
       TIMESTAMPTZ '2024-01-01 00:00:00+00' + (n * INTERVAL '1 minute'),
       CASE WHEN n % 2 = 0 THEN 55.00 ELSE 68.00 END
FROM generate_series(0, 40000) AS g(n);

ALTER TABLE ts.flat_temp SET (
    timescaledb.compress,
    timescaledb.compress_segmentby = 'equipment_id',
    timescaledb.compress_orderby = 'ts DESC'
);

SELECT '1. Chunks compressed' AS section;

SELECT count(*) AS chunks_compressed
FROM (
    SELECT compress_chunk(c, if_not_compressed => true)
    FROM show_chunks('ts.flat_temp') AS c
) AS compressed;

SELECT '2. Size before and after' AS section;

SELECT total_chunks,
       number_compressed_chunks,
       pg_size_pretty(before_compression_total_bytes) AS before_bytes,
       pg_size_pretty(after_compression_total_bytes) AS after_bytes
FROM hypertable_compression_stats('ts.flat_temp');

SELECT '3. The first two minutes are still there' AS section;

SELECT ts, value
FROM ts.flat_temp
WHERE ts < TIMESTAMPTZ '2024-01-01 00:02:00+00'
ORDER BY ts;

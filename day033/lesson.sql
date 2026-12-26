SET client_min_messages TO WARNING;

CREATE SCHEMA IF NOT EXISTS lab;

DROP TABLE IF EXISTS lab.sat_heap;

CREATE TABLE lab.sat_heap AS
SELECT ts, point_id, value
FROM hvac.telemetry
WHERE point_id IN ('AHU-1.SAT', 'AHU-2.SAT', 'AHU-3.SAT');

CREATE INDEX sat_hot ON lab.sat_heap (ts)
WHERE point_id = 'AHU-1.SAT' AND value > 65;

CREATE INDEX sat_by_day ON lab.sat_heap (date_trunc('day', ts));

ANALYZE lab.sat_heap;

SELECT '1. Indexes on the scratch copy' AS section;

SELECT indexname, indexdef
FROM pg_indexes
WHERE schemaname = 'lab'
  AND tablename = 'sat_heap'
ORDER BY indexname;

SELECT '2. Plan for the hot AHU-1 samples on 18 January' AS section;

EXPLAIN
SELECT ts, value
FROM lab.sat_heap
WHERE point_id = 'AHU-1.SAT'
  AND value > 65
  AND ts >= TIMESTAMP '2024-01-18'
  AND ts < TIMESTAMP '2024-01-19';

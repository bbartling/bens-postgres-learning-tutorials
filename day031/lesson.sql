SET client_min_messages TO WARNING;

CREATE SCHEMA IF NOT EXISTS lab;

DROP TABLE IF EXISTS lab.sat_heap;

CREATE TABLE lab.sat_heap AS
SELECT ts, point_id, value
FROM hvac.telemetry
WHERE point_id IN ('AHU-1.SAT', 'AHU-2.SAT', 'AHU-3.SAT');

ANALYZE lab.sat_heap;

SELECT '1. Plan with no index' AS section;

EXPLAIN
SELECT *
FROM lab.sat_heap
WHERE point_id = 'AHU-2.SAT'
  AND ts >= TIMESTAMP '2024-01-18'
  AND ts < TIMESTAMP '2024-01-19';

CREATE INDEX sat_heap_point_ts ON lab.sat_heap (point_id, ts);

ANALYZE lab.sat_heap;

SELECT '2. Plan after the index' AS section;

EXPLAIN
SELECT *
FROM lab.sat_heap
WHERE point_id = 'AHU-2.SAT'
  AND ts >= TIMESTAMP '2024-01-18'
  AND ts < TIMESTAMP '2024-01-19';

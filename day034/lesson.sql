SET client_min_messages TO WARNING;

CREATE SCHEMA IF NOT EXISTS lab;

DROP TABLE IF EXISTS lab.telemetry_p;

CREATE TABLE lab.telemetry_p (
    point_id TEXT NOT NULL,
    ts TIMESTAMP NOT NULL,
    value NUMERIC(8, 2),
    PRIMARY KEY (point_id, ts)
) PARTITION BY RANGE (ts);

CREATE TABLE lab.telemetry_p_2024_01
    PARTITION OF lab.telemetry_p
    FOR VALUES FROM ('2024-01-01') TO ('2024-02-01');

INSERT INTO lab.telemetry_p (point_id, ts, value)
SELECT point_id, ts, value
FROM hvac.telemetry
WHERE point_id = 'AHU-1.SAT';

SELECT '1. Which piece holds the rows' AS section;

SELECT tableoid::regclass AS partition_name,
       count(*) AS rows
FROM lab.telemetry_p
GROUP BY tableoid
ORDER BY partition_name;

SELECT '2. A January timestamp lands in the January piece' AS section;

SELECT tableoid::regclass AS partition_name
FROM lab.telemetry_p
WHERE ts = TIMESTAMP '2024-01-18 08:00:00'
LIMIT 1;

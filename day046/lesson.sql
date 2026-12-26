SET client_min_messages TO WARNING;

CREATE SCHEMA IF NOT EXISTS lab;

DROP TABLE IF EXISTS lab.ahu_mapping;

CREATE TABLE lab.ahu_mapping (
    ahu TEXT PRIMARY KEY,
    sensor TEXT NOT NULL
);

INSERT INTO lab.ahu_mapping (ahu, sensor)
VALUES
    ('AHU-1', 'AHU-1.SAT'),
    ('AHU-2', 'AHU-2.SAT');

SELECT '1. The mapping' AS section;

SELECT ahu, sensor
FROM lab.ahu_mapping
ORDER BY ahu;

SELECT '2. Average supply air, by air handler, through the mapping' AS section;

SELECT m.ahu,
       round(avg(t.value), 2) AS avg_value
FROM lab.ahu_mapping AS m
JOIN hvac.telemetry AS t ON m.sensor = t.point_id
GROUP BY m.ahu
ORDER BY m.ahu;

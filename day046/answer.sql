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
    ('AHU-2', 'AHU-2.SAT'),
    ('AHU-3', 'AHU-3.SAT');

SELECT m.ahu, round(avg(t.value), 2) AS avg_value
FROM lab.ahu_mapping AS m
JOIN hvac.telemetry AS t ON m.sensor = t.point_id
WHERE m.ahu = 'AHU-3'
GROUP BY m.ahu;

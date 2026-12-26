SET client_min_messages TO WARNING;

CREATE SCHEMA IF NOT EXISTS lab;

DROP TABLE IF EXISTS lab.ahu_from_shifty;

CREATE TABLE lab.ahu_from_shifty (
    ahu TEXT PRIMARY KEY,
    sensor TEXT NOT NULL
);

INSERT INTO lab.ahu_from_shifty (ahu, sensor)
VALUES
    ('AHU-1', 'AHU-1.SAT'),
    ('AHU-2', 'AHU-2.SAT'),
    ('AHU-3', 'AHU-3.SAT');

SELECT '1. Average supply air through the extracted mapping' AS section;

SELECT m.ahu,
       round(avg(t.value), 2) AS avg_supply_f
FROM lab.ahu_from_shifty AS m
JOIN hvac.telemetry AS t ON t.point_id = m.sensor
GROUP BY m.ahu
ORDER BY m.ahu;

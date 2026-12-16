SET client_min_messages TO WARNING;

CREATE SCHEMA IF NOT EXISTS lab;

DROP TABLE IF EXISTS lab.ahu_from_shifty;

CREATE TABLE lab.ahu_from_shifty (
    ahu TEXT PRIMARY KEY,
    sensor TEXT NOT NULL
);

INSERT INTO lab.ahu_from_shifty (ahu, sensor)
VALUES ('AHU-2', 'AHU-2.SAT');

SELECT m.ahu, round(avg(t.value), 2) AS avg_supply_f
FROM lab.ahu_from_shifty AS m
JOIN hvac.telemetry AS t ON t.point_id = m.sensor
GROUP BY m.ahu;

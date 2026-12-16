SET client_min_messages TO WARNING;

CREATE SCHEMA IF NOT EXISTS lab;

DROP TABLE IF EXISTS lab.equipment_tab;

CREATE TABLE lab.equipment_tab (
    equipment_id TEXT,
    equipment_type TEXT,
    serves TEXT
);

INSERT INTO lab.equipment_tab (equipment_id, equipment_type, serves)
VALUES
    ('AHU-1', 'AHU', 'Floors 1-2'),
    ('AHU-2', 'AHU', 'Floor 3'),
    ('AHU-3', 'AHU', 'Building B'),
    ('CH-1', 'CHILLER', 'Campus chilled water'),
    ('BLR-1', 'BOILER', 'Campus heating water');

SELECT '1. The tab you just typed' AS section;

SELECT equipment_id, equipment_type, serves
FROM lab.equipment_tab
ORDER BY equipment_id;

SELECT '2. The real campus equipment count' AS section;

SELECT count(*) AS equipment_rows
FROM hvac.equipment;

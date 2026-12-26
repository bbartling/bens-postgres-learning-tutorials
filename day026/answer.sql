SET client_min_messages TO WARNING;

CREATE SCHEMA IF NOT EXISTS lab;

CREATE OR REPLACE VIEW lab.v_ahus AS
SELECT equipment_id, name, serves
FROM hvac.equipment
WHERE equipment_type = 'AHU';

SELECT count(*) AS ahus FROM lab.v_ahus;

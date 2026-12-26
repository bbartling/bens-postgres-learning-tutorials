SET client_min_messages TO WARNING;

DROP TABLE IF EXISTS lab.ahu_satdev_needs;

-- Written from ex:RuleAhuSatdev in semantic-models/openfdd_shapes.ttl.
CREATE TABLE lab.ahu_satdev_needs (
    equipment                         text PRIMARY KEY,
    discharge_air_temperature          text NOT NULL,   -- qualifiedMinCount 1
    discharge_air_temperature_setpoint text NOT NULL,   -- qualifiedMinCount 1
    supply_fan_operating_status        text             -- qualifiedMinCount 0
);

INSERT INTO lab.ahu_satdev_needs VALUES ('AHU-1', 'AHU-1.SAT', 'AHU-1.SATSP', 'AHU-1.FAN');

DROP TABLE IF EXISTS lab.refused;
CREATE TABLE lab.refused (what text, because text);

DO $$
DECLARE why text;
BEGIN
    INSERT INTO lab.ahu_satdev_needs VALUES ('AHU-4', 'AHU-4.SAT', NULL, 'AHU-4.FAN');
EXCEPTION WHEN not_null_violation THEN
    GET STACKED DIAGNOSTICS why = COLUMN_NAME;
    INSERT INTO lab.refused VALUES ('AHU-4', why || ' is required');
END $$;

SELECT '1. The unit that has everything' AS section;

SELECT * FROM lab.ahu_satdev_needs;

SELECT '2. The unit the table refused' AS section;

SELECT * FROM lab.refused;

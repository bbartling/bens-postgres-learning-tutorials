-- Campus tables for the course database hvac_learning.
-- Re-running this file drops and recreates the five campus tables.
-- Views you built later in the hvac schema are dropped with them.
-- Load rows with python/load_postgres.py after this file runs.

SET client_min_messages TO WARNING;

DO $$
BEGIN
    CREATE EXTENSION IF NOT EXISTS timescaledb;
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'TimescaleDB is not available in this database. Days 1-50 still work. Days 51-55 need the extension.';
END $$;

CREATE SCHEMA IF NOT EXISTS hvac;

DROP TABLE IF EXISTS hvac.telemetry CASCADE;
DROP TABLE IF EXISTS hvac.injected_faults CASCADE;
DROP TABLE IF EXISTS hvac.points CASCADE;
DROP TABLE IF EXISTS hvac.equipment CASCADE;
DROP TABLE IF EXISTS hvac.buildings CASCADE;

CREATE TABLE hvac.buildings (
    building_id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    floors INTEGER NOT NULL CHECK (floors > 0),
    area_sqft INTEGER NOT NULL CHECK (area_sqft > 0)
);

CREATE TABLE hvac.equipment (
    equipment_id TEXT PRIMARY KEY,
    building_id TEXT REFERENCES hvac.buildings (building_id),
    name TEXT NOT NULL,
    equipment_type TEXT NOT NULL,
    parent_equipment_id TEXT REFERENCES hvac.equipment (equipment_id) DEFERRABLE INITIALLY DEFERRED,
    serves TEXT NOT NULL
);

CREATE TABLE hvac.points (
    point_id TEXT PRIMARY KEY,
    equipment_id TEXT NOT NULL REFERENCES hvac.equipment (equipment_id),
    name TEXT NOT NULL,
    kind TEXT NOT NULL,
    unit TEXT,
    brick_class TEXT NOT NULL,
    description TEXT NOT NULL
);

-- point_id first, then time. That matches the question
-- "give me this point over this stretch of time."
CREATE TABLE hvac.telemetry (
    point_id TEXT NOT NULL REFERENCES hvac.points (point_id),
    ts TIMESTAMP NOT NULL,
    value NUMERIC(8, 2),
    PRIMARY KEY (point_id, ts)
);

CREATE TABLE hvac.injected_faults (
    fault_id TEXT PRIMARY KEY,
    rule_family TEXT NOT NULL,
    equipment_id TEXT NOT NULL REFERENCES hvac.equipment (equipment_id),
    point_id TEXT REFERENCES hvac.points (point_id),
    starts_at TIMESTAMP NOT NULL,
    ends_at TIMESTAMP NOT NULL,
    description TEXT NOT NULL
);

COMMENT ON TABLE hvac.buildings IS
    'Synthetic buildings. Two wings of Example Campus. Not a real site.';
COMMENT ON TABLE hvac.equipment IS
    'AHUs, VAVs, one chiller, one boiler, and a campus weather station. A blank building_id means the equipment serves the whole campus.';
COMMENT ON TABLE hvac.points IS
    'One row per historian point. brick_class is the Brick Schema 1.4.4 local name.';
COMMENT ON COLUMN hvac.telemetry.ts IS
    'Building local time, stored without a time zone.';
COMMENT ON COLUMN hvac.telemetry.value IS
    'Blank means the sample was stored with no value. A gap is a missing row, not a blank.';
COMMENT ON TABLE hvac.injected_faults IS
    'Faults the generator planted. The capstone compares rules to this list. Read it after you try the rules.';

CREATE SCHEMA IF NOT EXISTS lab;
CREATE SCHEMA IF NOT EXISTS fdd;
CREATE SCHEMA IF NOT EXISTS ts;

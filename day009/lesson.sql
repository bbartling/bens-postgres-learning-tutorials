SET client_min_messages TO WARNING;

CREATE SCHEMA IF NOT EXISTS lab;

DROP TABLE IF EXISTS lab.point_notes;

CREATE TABLE lab.point_notes (
    point_id TEXT PRIMARY KEY,
    note TEXT NOT NULL
);

SELECT '1. Insert, and show the row that landed' AS section;

INSERT INTO lab.point_notes (point_id, note)
VALUES ('AHU-1.SAT', 'Supply air temperature')
RETURNING point_id, note;

SELECT '2. Update the note' AS section;

UPDATE lab.point_notes
SET note = 'Supply air temperature, degrees F'
WHERE point_id = 'AHU-1.SAT'
RETURNING point_id, note;

SELECT '3. An insert that is thrown away' AS section;

BEGIN;

INSERT INTO lab.point_notes (point_id, note)
VALUES ('TEST.POINT', 'this should disappear');

ROLLBACK;

SELECT count(*) AS leftover_test_rows
FROM lab.point_notes
WHERE point_id = 'TEST.POINT';

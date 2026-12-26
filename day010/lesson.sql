SET client_min_messages TO WARNING;

CREATE SCHEMA IF NOT EXISTS lab;

DROP TABLE IF EXISTS lab.point_notes;

CREATE TABLE lab.point_notes (
    point_id TEXT PRIMARY KEY,
    note TEXT NOT NULL
);

INSERT INTO lab.point_notes (point_id, note)
VALUES
    ('AHU-1.SAT', 'keep'),
    ('TEMP.1', 'delete me'),
    ('TEMP.2', 'delete me too');

SELECT '1. Rows that match the delete filter, before the delete' AS section;

SELECT point_id, note
FROM lab.point_notes
WHERE point_id LIKE 'TEMP.%'
ORDER BY point_id;

SELECT '2. Delete, and show the receipt' AS section;

DELETE FROM lab.point_notes
WHERE point_id LIKE 'TEMP.%'
RETURNING point_id, note;

SELECT '3. What remains' AS section;

SELECT point_id, note
FROM lab.point_notes
ORDER BY point_id;

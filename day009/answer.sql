SET client_min_messages TO WARNING;

CREATE SCHEMA IF NOT EXISTS lab;

DROP TABLE IF EXISTS lab.answer_notes;

CREATE TABLE lab.answer_notes (
    point_id TEXT PRIMARY KEY,
    note TEXT NOT NULL
);

INSERT INTO lab.answer_notes (point_id, note)
VALUES ('AHU-2.SAT', 'check me');

UPDATE lab.answer_notes
SET note = 'checked'
WHERE point_id = 'AHU-2.SAT'
RETURNING point_id, note;

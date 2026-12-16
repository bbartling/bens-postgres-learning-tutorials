SET client_min_messages TO WARNING;

CREATE SCHEMA IF NOT EXISTS lab;

DROP TABLE IF EXISTS lab.delete_drill;

CREATE TABLE lab.delete_drill (
    point_id TEXT PRIMARY KEY
);

INSERT INTO lab.delete_drill (point_id)
VALUES ('AHU-1.SAT'), ('AHU-2.SAT'), ('AHU-3.SAT');

BEGIN;

DELETE FROM lab.delete_drill;

SELECT count(*) AS rows_if_you_forget_where FROM lab.delete_drill;

ROLLBACK;

SELECT count(*) AS rows_after_rollback FROM lab.delete_drill;

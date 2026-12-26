SET client_min_messages TO WARNING;

CREATE SCHEMA IF NOT EXISTS lab;

DROP TABLE IF EXISTS lab.point_docs;

CREATE TABLE lab.point_docs (
    point_id TEXT PRIMARY KEY,
    doc JSONB NOT NULL
);

INSERT INTO lab.point_docs (point_id, doc)
SELECT point_id,
       jsonb_build_object('unit', unit, 'kind', kind)
FROM hvac.points
WHERE equipment_id = 'AHU-1';

SELECT count(*) AS deg_f_points
FROM lab.point_docs
WHERE doc->>'unit' = '°F';

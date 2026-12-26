SET client_min_messages TO WARNING;

CREATE SCHEMA IF NOT EXISTS lab;

DROP TABLE IF EXISTS lab.point_docs;

CREATE TABLE lab.point_docs (
    point_id TEXT PRIMARY KEY,
    doc JSONB NOT NULL
);

INSERT INTO lab.point_docs (point_id, doc)
SELECT point_id,
       jsonb_build_object(
           'point_id', point_id,
           'kind', kind,
           'unit', unit,
           'equipment_id', equipment_id,
           'brick_class', brick_class
       )
FROM hvac.points
WHERE equipment_id = 'AHU-1';

SELECT '1. Supply air, read back out of the document' AS section;

SELECT doc->>'point_id' AS point_id,
       doc->>'unit' AS unit
FROM lab.point_docs
WHERE doc->>'kind' = 'supply_air_temp';

SELECT '2. Containment: documents whose kind is fan_status' AS section;

SELECT point_id
FROM lab.point_docs
WHERE doc @> '{"kind": "fan_status"}'
ORDER BY point_id;

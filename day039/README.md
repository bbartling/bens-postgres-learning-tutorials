# Day 39 — JSON for point metadata

**Module 8 of 12 · Python integration**  
**Time:** about 45 minutes

[Course home](../README.md) · [← Day 38](../day038/README.md) · [Day 40 →](../day040/README.md)

## Plain English

JSON is the clipboard format of web APIs. A BAS export sometimes arrives as one JSON object per point, with a name, a unit, and a handful of fields that do not deserve their own columns yet. PostgreSQL stores that object in `jsonb`, which is JSON kept in a binary form so you can index it and ask questions.

`->>` pulls a field out as text. `@>` asks whether the object contains a smaller object. That is "does this point's document say the kind is fan status?"

The script builds one document per AHU-1 point from the real columns. The columns remain the source of truth. The document is a copy for the exercise. Do not keep two editable copies of the unit in a production database and hope they stay equal.

## Step by step in pgAdmin

1. Open pgAdmin 4 and connect to the local server.
2. Right-click the database `hvac_learning` and choose **Query Tool**.
3. Paste the script below, or use **File, Open** on `lesson.sql` in this folder.
4. Press **F5**.
5. Read the result grids from top to bottom. A grid whose only column is `section` is a heading for the next grid.

## SQL

The script is [`lesson.sql`](lesson.sql). It is copied here so you can read it without leaving this page.

```sql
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
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section                    
----------------------------------------------
 1. Supply air, read back out of the document
(1 row)

 point_id  | unit 
-----------+------
 AHU-1.SAT | °F
(1 row)

                      section                       
----------------------------------------------------
 2. Containment: documents whose kind is fan_status
(1 row)

 point_id  
-----------
 AHU-1.FAN
(1 row)
```

## Exercise

How many AHU-1 documents have the unit `°F`? The degree symbol is part of the text. Four temperature-like points use it. Commands do not.

## Answer key

<details>
<summary>Answer key</summary>

Supply, return, mixed, and the setpoint. The valves and the damper are percent. The fan is 0/1.

```sql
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
```

```text
deg_f_points 
--------------
            4
(1 row)
```

</details>

[Course home](../README.md) · [← Day 38](../day038/README.md) · [Day 40 →](../day040/README.md)

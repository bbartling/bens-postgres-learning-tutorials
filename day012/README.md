# Day 12 — Foreign keys, a dropdown of valid IDs

**Module 3 of 12 · Relational databases**  
**Time:** about 45 minutes

[Course home](../README.md) · [← Day 11](../day011/README.md) · [Day 13 →](../day013/README.md)

## Plain English

A foreign key is a dropdown list backed by another table. `hvac.points.equipment_id` is only allowed to hold an id that already exists in `hvac.equipment`. That is the same rule as an Excel data-validation list, except the database enforces it when the row is written, not only when someone uses the dropdown.

The script builds a tiny pair of tables and tries to attach a point to `AHU-9`, which does not exist. The insert is refused. The point that points at `AHU-1` is kept.

Blank is allowed only when the column says so. `hvac.equipment.building_id` may be blank, because the chiller, the boiler, and the weather station serve the whole campus. `hvac.points.equipment_id` may not be blank. A point with no equipment is not a point we can trend.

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

DROP TABLE IF EXISTS lab.fk_result;
DROP TABLE IF EXISTS lab.pt;
DROP TABLE IF EXISTS lab.eq;

CREATE TABLE lab.eq (
    equipment_id TEXT PRIMARY KEY
);

CREATE TABLE lab.pt (
    point_id TEXT PRIMARY KEY,
    equipment_id TEXT NOT NULL REFERENCES lab.eq (equipment_id)
);

CREATE TABLE lab.fk_result (
    what TEXT NOT NULL,
    detail TEXT NOT NULL
);

INSERT INTO lab.eq (equipment_id) VALUES ('AHU-1');

INSERT INTO lab.pt (point_id, equipment_id)
VALUES ('AHU-1.SAT', 'AHU-1');

DO $$
BEGIN
    INSERT INTO lab.pt (point_id, equipment_id)
    VALUES ('GHOST.SAT', 'AHU-9');
    INSERT INTO lab.fk_result (what, detail)
    VALUES ('bad equipment id', 'unexpectedly succeeded');
EXCEPTION
    WHEN foreign_key_violation THEN
        INSERT INTO lab.fk_result (what, detail)
        VALUES ('bad equipment id', SQLERRM);
END $$;

SELECT '1. The refusal' AS section;

SELECT what, detail FROM lab.fk_result;

SELECT '2. The point that was allowed' AS section;

SELECT point_id, equipment_id FROM lab.pt ORDER BY point_id;

SELECT '3. Foreign keys on the real points table' AS section;

SELECT tc.constraint_name, kcu.column_name
FROM information_schema.table_constraints AS tc
JOIN information_schema.key_column_usage AS kcu
  ON tc.constraint_name = kcu.constraint_name
 AND tc.table_schema = kcu.table_schema
WHERE tc.table_schema = 'hvac'
  AND tc.table_name = 'points'
  AND tc.constraint_type = 'FOREIGN KEY'
ORDER BY kcu.column_name;
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section     
----------------
 1. The refusal
(1 row)

       what       |                                        detail                                         
------------------+---------------------------------------------------------------------------------------
 bad equipment id | insert or update on table "pt" violates foreign key constraint "pt_equipment_id_fkey"
(1 row)

            section            
-------------------------------
 2. The point that was allowed
(1 row)

 point_id  | equipment_id 
-----------+--------------
 AHU-1.SAT | AHU-1
(1 row)

                 section                  
------------------------------------------
 3. Foreign keys on the real points table
(1 row)

     constraint_name      | column_name  
--------------------------+--------------
 points_equipment_id_fkey | equipment_id
(1 row)
```

## Exercise

How many foreign keys does `hvac.telemetry` have? A trend row should be unable to name a point that is not in `hvac.points`.

## Answer key

<details>
<summary>Answer key</summary>

One foreign key, on `point_id`. The timestamp is not a foreign key. Time is not a lookup list.

```sql
SET client_min_messages TO WARNING;

SELECT count(*) AS foreign_keys
FROM information_schema.table_constraints
WHERE table_schema = 'hvac'
  AND table_name = 'telemetry'
  AND constraint_type = 'FOREIGN KEY';
```

```text
foreign_keys 
--------------
            1
(1 row)
```

</details>

[Course home](../README.md) · [← Day 11](../day011/README.md) · [Day 13 →](../day013/README.md)

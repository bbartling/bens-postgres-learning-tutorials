# Day 11 — Primary keys, the ID column you can trust

**Module 3 of 12 · Relational databases**  
**Time:** about 45 minutes

[Course home](../README.md) · [← Day 10](../day010/README.md) · [Day 12 →](../day012/README.md)

## Plain English

A primary key is the ID column that is not allowed to repeat and is not allowed to be blank. In the equipment sheet that is `equipment_id`. In the trend sheet it is the pair `(point_id, ts)`: one point, one timestamp, one row. Two samples at the same time for the same point would be a double-booked cell.

Excel will happily let you paste `AHU-1` twice. PostgreSQL will refuse the second insert and leave the first row alone. The script below catches that refusal and writes it into a small result table so the script can keep going. In pgAdmin you can also try the bare `INSERT` and read the error in the Messages tab. The error is the feature.

`hvac.telemetry` already has this rule. The last query shows the key columns in order.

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

DROP TABLE IF EXISTS lab.pk_demo_result;
DROP TABLE IF EXISTS lab.equipment_pk;

CREATE TABLE lab.equipment_pk (
    equipment_id TEXT PRIMARY KEY,
    equipment_type TEXT NOT NULL
);

CREATE TABLE lab.pk_demo_result (
    what TEXT NOT NULL,
    detail TEXT NOT NULL
);

INSERT INTO lab.equipment_pk (equipment_id, equipment_type)
VALUES ('AHU-1', 'AHU');

DO $$
BEGIN
    INSERT INTO lab.equipment_pk (equipment_id, equipment_type)
    VALUES ('AHU-1', 'AHU');
    INSERT INTO lab.pk_demo_result (what, detail)
    VALUES ('duplicate insert', 'unexpectedly succeeded');
EXCEPTION
    WHEN unique_violation THEN
        INSERT INTO lab.pk_demo_result (what, detail)
        VALUES ('duplicate insert', SQLERRM);
END $$;

SELECT '1. The refusal' AS section;

SELECT what, detail FROM lab.pk_demo_result;

SELECT '2. The row that was kept' AS section;

SELECT equipment_id, equipment_type FROM lab.equipment_pk;

SELECT '3. Primary key of the real trend table' AS section;

SELECT kcu.column_name, kcu.ordinal_position
FROM information_schema.table_constraints AS tc
JOIN information_schema.key_column_usage AS kcu
  ON tc.constraint_name = kcu.constraint_name
 AND tc.table_schema = kcu.table_schema
 AND tc.table_name = kcu.table_name
WHERE tc.table_schema = 'hvac'
  AND tc.table_name = 'telemetry'
  AND tc.constraint_type = 'PRIMARY KEY'
ORDER BY kcu.ordinal_position;
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section     
----------------
 1. The refusal
(1 row)

       what       |                               detail                               
------------------+--------------------------------------------------------------------
 duplicate insert | duplicate key value violates unique constraint "equipment_pk_pkey"
(1 row)

         section          
--------------------------
 2. The row that was kept
(1 row)

 equipment_id | equipment_type 
--------------+----------------
 AHU-1        | AHU
(1 row)

                section                 
----------------------------------------
 3. Primary key of the real trend table
(1 row)

 column_name | ordinal_position 
-------------+------------------
 point_id    |                1
 ts          |                2
(2 rows)
```

## Exercise

Which columns are in the primary key of `hvac.equipment`, and in what order? Use the same catalog query as the lesson, pointed at `equipment` instead of `telemetry`.

## Answer key

<details>
<summary>Answer key</summary>

One column, `equipment_id`. Equipment does not need a timestamp in its key because there is one row per unit, not one row per sample.

```sql
SET client_min_messages TO WARNING;

SELECT kcu.column_name, kcu.ordinal_position
FROM information_schema.table_constraints AS tc
JOIN information_schema.key_column_usage AS kcu
  ON tc.constraint_name = kcu.constraint_name
 AND tc.table_schema = kcu.table_schema
 AND tc.table_name = kcu.table_name
WHERE tc.table_schema = 'hvac'
  AND tc.table_name = 'equipment'
  AND tc.constraint_type = 'PRIMARY KEY'
ORDER BY kcu.ordinal_position;
```

```text
column_name  | ordinal_position 
--------------+------------------
 equipment_id |                1
(1 row)
```

</details>

[Course home](../README.md) · [← Day 10](../day010/README.md) · [Day 12 →](../day012/README.md)

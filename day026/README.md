# Day 26 — Views, a query with a name

**Module 6 of 12 · Database programming**  
**Time:** about 40 minutes

[Course home](../README.md) · [← Day 25](../day025/README.md) · [Day 27 →](../day027/README.md)

## Plain English

A view is a named query. It does not store rows. Each time you select from it, PostgreSQL runs the query underneath. That is a saved sheet which always shows the current cells, not a snapshot pasted to a new tab.

`hvac.v_point_directory` joins points to equipment so later queries can say `FROM hvac.v_point_directory` instead of repeating the join. The view lives in the `hvac` schema because it is part of the campus, not scratch work.

`CREATE OR REPLACE VIEW` lets you re-run this lesson. The columns of a replaced view can change only in limited ways. If you need to rename a column, drop the view first. This one is small enough to drop and create.

Granting access is a real part of views in a shared database. This course uses one login, so we stop at creating the view and reading it.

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

DROP VIEW IF EXISTS hvac.v_point_directory;

CREATE VIEW hvac.v_point_directory AS
SELECT p.point_id,
       p.kind,
       p.unit,
       p.brick_class,
       e.equipment_id,
       e.equipment_type,
       e.building_id
FROM hvac.points AS p
JOIN hvac.equipment AS e ON e.equipment_id = p.equipment_id;

SELECT '1. Boiler points through the view' AS section;

SELECT point_id, kind, unit, equipment_type
FROM hvac.v_point_directory
WHERE equipment_id = 'BLR-1'
ORDER BY point_id;

SELECT '2. The view is a query, listed in the catalog' AS section;

SELECT table_schema, table_name
FROM information_schema.views
WHERE table_schema = 'hvac'
  AND table_name = 'v_point_directory';
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section              
-----------------------------------
 1. Boiler points through the view
(1 row)

   point_id   |      kind      | unit | equipment_type 
--------------+----------------+------+----------------
 BLR-1.HWR    | hw_return_temp | °F   | BOILER
 BLR-1.HWS    | hw_supply_temp | °F   | BOILER
 BLR-1.STATUS | run_status     | 0/1  | BOILER
(3 rows)

                    section                    
-----------------------------------------------
 2. The view is a query, listed in the catalog
(1 row)

 table_schema |    table_name     
--------------+-------------------
 hvac         | v_point_directory
(1 row)
```

## Exercise

Create `lab.v_ahus` as the AHU rows from `hvac.equipment` (`equipment_id`, `name`, `serves`). Then count the rows in the view. The answer script does both.

## Answer key

<details>
<summary>Answer key</summary>

Three air handlers. The view did not copy them. It points at the equipment table.

```sql
SET client_min_messages TO WARNING;

CREATE SCHEMA IF NOT EXISTS lab;

CREATE OR REPLACE VIEW lab.v_ahus AS
SELECT equipment_id, name, serves
FROM hvac.equipment
WHERE equipment_type = 'AHU';

SELECT count(*) AS ahus FROM lab.v_ahus;
```

```text
ahus 
------
    3
(1 row)
```

</details>

[Course home](../README.md) · [← Day 25](../day025/README.md) · [Day 27 →](../day027/README.md)

# Day 1 — Prove the server is running

**Module 1 of 12 · Windows and pgAdmin**  
**Time:** about 35 minutes

[Course home](../README.md) · [Day 2 →](../day002/README.md)

## Plain English

PostgreSQL is the program that stores the rows. pgAdmin is the program you click. The split is the same idea as Excel: the workbook file is not the same thing as the Excel window, but you usually meet them together.

A database is a workbook that more than one person can filter at the same time, with rules about which values are allowed. This course keeps a synthetic campus in a database named `hvac_learning`. Building A and Building B are not a real site. They exist so every query on this page has a known answer.

Today you only prove that the server answers, that you are connected to `hvac_learning`, and that the two buildings are already loaded. Installation itself is in [windows-setup](../windows-setup/README.md).

## Step by step in pgAdmin

1. Open pgAdmin 4 and connect to the local server.
2. Right-click the database `hvac_learning` and choose **Query Tool**.
3. Paste the script below, or use **File, Open** on `lesson.sql` in this folder.
4. Press **F5**.
5. Read the result grids from top to bottom. A grid whose only column is `section` is a heading for the next grid.
6. If the version grid is empty, you are not connected. Check the server node in the left browser. A red mark means the password or the port is wrong.

## SQL

The script is [`lesson.sql`](lesson.sql). It is copied here so you can read it without leaving this page.

```sql
SET client_min_messages TO WARNING;

SELECT '1. Server version' AS section;

SELECT version();

SELECT '2. Where you are connected' AS section;

SELECT current_database() AS database_name,
       current_user AS login_role,
       current_schema() AS current_schema;

SELECT '3. Campus buildings already loaded' AS section;

SELECT building_id, name, floors, area_sqft
FROM hvac.buildings
ORDER BY building_id;
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section      
-------------------
 1. Server version
(1 row)

                                                                 version                                                                  
------------------------------------------------------------------------------------------------------------------------------------------
 PostgreSQL 16.16 (Ubuntu 16.16-0ubuntu0.24.04.1) on x86_64-pc-linux-gnu, compiled by gcc (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0, 64-bit
(1 row)

          section           
----------------------------
 2. Where you are connected
(1 row)

 database_name | login_role | current_schema 
---------------+------------+----------------
 hvac_learning | postgres   | public
(1 row)

              section               
------------------------------------
 3. Campus buildings already loaded
(1 row)

 building_id |    name    | floors | area_sqft 
-------------+------------+--------+-----------
 BLDG-A      | Building A |      3 |     45000
 BLDG-B      | Building B |      2 |     28000
(2 rows)
```

## Exercise

List the base tables in the `hvac` schema. In Excel you would look at the sheet tabs along the bottom. In PostgreSQL those names live in `information_schema.tables`.

Write the query yourself before you open the answer. You want `table_schema = 'hvac'` and `table_type = 'BASE TABLE'`.

## Answer key

<details>
<summary>Answer key</summary>

Five tables. `injected_faults` is the list of problems the data generator planted. Leave it alone until the last module. The other four are the workbook: buildings, equipment, points, and telemetry.

```sql
SET client_min_messages TO WARNING;

SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'hvac'
  AND table_type = 'BASE TABLE'
ORDER BY table_name;
```

```text
table_name    
-----------------
 buildings
 equipment
 injected_faults
 points
 telemetry
(5 rows)
```

</details>

[Course home](../README.md) · [Day 2 →](../day002/README.md)

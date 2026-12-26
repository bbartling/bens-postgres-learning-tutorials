# Day 3 — Schemas, the folders under a database

**Module 1 of 12 · Windows and pgAdmin**  
**Time:** about 40 minutes

[Course home](../README.md) · [← Day 2](../day002/README.md) · [Day 4 →](../day004/README.md)

## Plain English

If a database is a workbook, a schema is a group of tabs. This course uses four:

- `hvac` holds the campus. Treat it as the original file.
- `lab` is scratch paper. Lessons create and drop tables here.
- `fdd` will hold fault-detection views at the end.
- `ts` will hold TimescaleDB experiments.
- `public` is PostgreSQL's default folder. We leave it empty on purpose.

`search_path` is the list of folders PostgreSQL checks when you type a table name with no schema in front. Typing `hvac.buildings` is like clicking the tab yourself. It keeps working when someone changes the search path. Prefer the explicit name until you have a reason not to.

The table you create below is named `schema_demo`. The result grid shows its schema is `lab`, not `public`.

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

DROP TABLE IF EXISTS lab.schema_demo;

CREATE TABLE lab.schema_demo (
    note TEXT NOT NULL
);

INSERT INTO lab.schema_demo (note)
VALUES ('This table lives in the lab schema, not in public.');

SELECT '1. Where schema_demo actually landed' AS section;

SELECT table_schema, table_name
FROM information_schema.tables
WHERE table_name = 'schema_demo'
ORDER BY table_schema;

SELECT '2. The search path for this session' AS section;

SHOW search_path;

SELECT '3. The note' AS section;

SELECT note FROM lab.schema_demo;
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section                
--------------------------------------
 1. Where schema_demo actually landed
(1 row)

 table_schema | table_name  
--------------+-------------
 lab          | schema_demo
(1 row)

               section               
-------------------------------------
 2. The search path for this session
(1 row)

   search_path   
-----------------
 "$user", public
(1 row)

   section   
-------------
 3. The note
(1 row)

                        note                        
----------------------------------------------------
 This table lives in the lab schema, not in public.
(1 row)
```

## Exercise

List the schema names `fdd`, `hvac`, `lab`, `public`, and `ts` from `information_schema.schemata`, sorted by name. This is the folder list you will keep using.

## Answer key

<details>
<summary>Answer key</summary>

Five schema names, alphabetical.

```sql
SET client_min_messages TO WARNING;

SELECT schema_name
FROM information_schema.schemata
WHERE schema_name IN ('public', 'hvac', 'lab', 'fdd', 'ts')
ORDER BY schema_name;
```

```text
schema_name 
-------------
 fdd
 hvac
 lab
 public
 ts
(5 rows)
```

</details>

[Course home](../README.md) · [← Day 2](../day002/README.md) · [Day 4 →](../day004/README.md)

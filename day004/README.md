# Day 4 — Tables are tabs

**Module 1 of 12 · Windows and pgAdmin**  
**Time:** about 45 minutes

[Course home](../README.md) · [← Day 3](../day003/README.md) · [Day 5 →](../day005/README.md)

## Plain English

A table is a tab. Columns are the header row. Each data row is one record. `equipment_id` is the name you would freeze in the first column so it stays on screen while you scroll.

The campus already has a real equipment table, `hvac.equipment`. Today you build a small one by hand in `lab` so you can see the three steps: name the columns, insert rows, select them back. Nothing you do here changes the campus.

Column types are the rule Excel only half-enforces. `TEXT` is letters. Later tables use `INTEGER` and `NUMERIC` so a temperature cannot silently become a word.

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

DROP TABLE IF EXISTS lab.equipment_tab;

CREATE TABLE lab.equipment_tab (
    equipment_id TEXT,
    equipment_type TEXT,
    serves TEXT
);

INSERT INTO lab.equipment_tab (equipment_id, equipment_type, serves)
VALUES
    ('AHU-1', 'AHU', 'Floors 1-2'),
    ('AHU-2', 'AHU', 'Floor 3'),
    ('AHU-3', 'AHU', 'Building B'),
    ('CH-1', 'CHILLER', 'Campus chilled water'),
    ('BLR-1', 'BOILER', 'Campus heating water');

SELECT '1. The tab you just typed' AS section;

SELECT equipment_id, equipment_type, serves
FROM lab.equipment_tab
ORDER BY equipment_id;

SELECT '2. The real campus equipment count' AS section;

SELECT count(*) AS equipment_rows
FROM hvac.equipment;
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section          
---------------------------
 1. The tab you just typed
(1 row)

 equipment_id | equipment_type |        serves        
--------------+----------------+----------------------
 AHU-1        | AHU            | Floors 1-2
 AHU-2        | AHU            | Floor 3
 AHU-3        | AHU            | Building B
 BLR-1        | BOILER         | Campus heating water
 CH-1         | CHILLER        | Campus chilled water
(5 rows)

              section               
------------------------------------
 2. The real campus equipment count
(1 row)

 equipment_rows 
----------------
             16
(1 row)
```

## Exercise

Add an exhaust fan `EF-1` that serves restrooms, then select only that row. Do this on `lab.equipment_tab`. The answer script rebuilds the little table so it runs on its own.

## Answer key

<details>
<summary>Answer key</summary>

One row. The fan is only in the scratch table. It is not part of the campus.

```sql
SET client_min_messages TO WARNING;

CREATE SCHEMA IF NOT EXISTS lab;

DROP TABLE IF EXISTS lab.equipment_tab;

CREATE TABLE lab.equipment_tab (
    equipment_id TEXT,
    equipment_type TEXT,
    serves TEXT
);

INSERT INTO lab.equipment_tab (equipment_id, equipment_type, serves)
VALUES
    ('AHU-1', 'AHU', 'Floors 1-2'),
    ('AHU-2', 'AHU', 'Floor 3'),
    ('AHU-3', 'AHU', 'Building B'),
    ('CH-1', 'CHILLER', 'Campus chilled water'),
    ('BLR-1', 'BOILER', 'Campus heating water'),
    ('EF-1', 'FAN', 'Restrooms');

SELECT equipment_id, equipment_type, serves
FROM lab.equipment_tab
WHERE equipment_id = 'EF-1';
```

```text
equipment_id | equipment_type |  serves   
--------------+----------------+-----------
 EF-1         | FAN            | Restrooms
(1 row)
```

</details>

[Course home](../README.md) · [← Day 3](../day003/README.md) · [Day 5 →](../day005/README.md)

# Day 8 — Sort, distinct values, and blank cells

**Module 2 of 12 · Basic SQL**  
**Time:** about 45 minutes

[Course home](../README.md) · [← Day 7](../day007/README.md) · [Day 9 →](../day009/README.md)

## Plain English

`ORDER BY` is the A-to-Z button. `DISTINCT` is "remove duplicate values," like copying a column and using Excel's Remove Duplicates. It is not a substitute for `GROUP BY`. It only collapses identical rows.

`NULL` is a blank cell. It is not zero, and it is not an empty string. A blank building id on the chiller means "this equipment is not inside one building." A blank trend value means "the historian stored a sample and the value was missing." Those are different facts, and SQL keeps them different.

`count(*)` counts rows. `count(value)` counts rows where `value` is not blank. The difference is the number of blanks. AHU-2's mixed-air temperature has four blanks on 12 January, planted on purpose.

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

SELECT '1. Equipment types, one of each' AS section;

SELECT DISTINCT equipment_type
FROM hvac.equipment
ORDER BY equipment_type;

SELECT '2. Blank building ids, shown as text so you can see them' AS section;

SELECT equipment_id,
       equipment_type,
       COALESCE(building_id, '(blank)') AS building_id
FROM hvac.equipment
ORDER BY hvac.equipment.building_id NULLS LAST, equipment_id;

SELECT '3. Blank mixed-air values on AHU-2' AS section;

SELECT count(*) AS rows,
       count(value) AS values_present,
       count(*) FILTER (WHERE value IS NULL) AS blanks
FROM hvac.telemetry
WHERE point_id = 'AHU-2.MAT';
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section             
---------------------------------
 1. Equipment types, one of each
(1 row)

 equipment_type 
----------------
 AHU
 BOILER
 CHILLER
 VAV
 WEATHER
(5 rows)

                         section                          
----------------------------------------------------------
 2. Blank building ids, shown as text so you can see them
(1 row)

 equipment_id | equipment_type | building_id 
--------------+----------------+-------------
 AHU-1        | AHU            | BLDG-A
 AHU-2        | AHU            | BLDG-A
 VAV-A1       | VAV            | BLDG-A
 VAV-A2       | VAV            | BLDG-A
 VAV-A3       | VAV            | BLDG-A
 VAV-A4       | VAV            | BLDG-A
 VAV-A5       | VAV            | BLDG-A
 VAV-A6       | VAV            | BLDG-A
 AHU-3        | AHU            | BLDG-B
 VAV-B1       | VAV            | BLDG-B
 VAV-B2       | VAV            | BLDG-B
 VAV-B3       | VAV            | BLDG-B
 VAV-B4       | VAV            | BLDG-B
 BLR-1        | BOILER         | (blank)
 CH-1         | CHILLER        | (blank)
 SITE         | WEATHER        | (blank)
(16 rows)

              section               
------------------------------------
 3. Blank mixed-air values on AHU-2
(1 row)

 rows | values_present | blanks 
------+----------------+--------
 2016 |           2012 |      4
(1 row)
```

## Exercise

How many mixed-air samples on `AHU-2.MAT` are blank? Return one number, named `blanks`.

## Answer key

<details>
<summary>Answer key</summary>

Four blanks. The rows are still there. Day 24 is about rows that are missing entirely.

```sql
SET client_min_messages TO WARNING;

SELECT count(*) FILTER (WHERE value IS NULL) AS blanks
FROM hvac.telemetry
WHERE point_id = 'AHU-2.MAT';
```

```text
blanks 
--------
      4
(1 row)
```

</details>

[Course home](../README.md) · [← Day 7](../day007/README.md) · [Day 9 →](../day009/README.md)

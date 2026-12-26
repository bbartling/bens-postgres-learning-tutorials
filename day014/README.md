# Day 14 — Joins are XLOOKUP

**Module 3 of 12 · Relational databases**  
**Time:** about 50 minutes

[Course home](../README.md) · [← Day 13](../day013/README.md) · [Day 15 →](../day015/README.md)

## Plain English

`XLOOKUP` walks across to another sheet using a shared ID column and brings back a value. `JOIN` does that for every row, in one pass.

`JOIN`, also called an inner join, keeps only rows that match on both sides. A point with no equipment disappears. An equipment row with a blank `building_id` disappears if you inner-join to buildings, because a blank never equals a building id. `NULL = NULL` is not true in SQL. A blank is not equal to anything, including another blank.

`LEFT JOIN` keeps every row of the table on the left, and fills the right-hand columns with blanks when there is no match. Use it when the left table is the list you do not want to lose. Below, that list is equipment. The chiller, the boiler, and the weather station stay in the result, with a blank building name.

That is the whole trick. Inner join: only the matches. Left join: everyone on the left, matches where you have them.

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

SELECT '1. Points on one VAV, with the equipment name beside them' AS section;

SELECT p.point_id,
       p.kind,
       e.name AS equipment_name
FROM hvac.points AS p
JOIN hvac.equipment AS e ON e.equipment_id = p.equipment_id
WHERE p.equipment_id = 'VAV-A1'
ORDER BY p.point_id;

SELECT '2. How many equipment rows each join keeps' AS section;

SELECT
    (SELECT count(*) FROM hvac.equipment) AS equipment_rows,
    (SELECT count(*)
     FROM hvac.equipment AS e
     JOIN hvac.buildings AS b ON b.building_id = e.building_id) AS inner_join_rows,
    (SELECT count(*)
     FROM hvac.equipment AS e
     LEFT JOIN hvac.buildings AS b ON b.building_id = e.building_id) AS left_join_rows;

SELECT '3. Equipment a left join keeps and an inner join drops' AS section;

SELECT e.equipment_id,
       e.equipment_type,
       COALESCE(b.name, '(no building)') AS building_name
FROM hvac.equipment AS e
LEFT JOIN hvac.buildings AS b ON b.building_id = e.building_id
WHERE b.building_id IS NULL
ORDER BY e.equipment_id;
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section                          
-----------------------------------------------------------
 1. Points on one VAV, with the equipment name beside them
(1 row)

  point_id  |        kind        | equipment_name 
------------+--------------------+----------------
 VAV-A1.DAT | discharge_air_temp | VAV A1
 VAV-A1.DMP | vav_damper_cmd     | VAV A1
 VAV-A1.ZT  | zone_air_temp      | VAV A1
(3 rows)

                  section                   
--------------------------------------------
 2. How many equipment rows each join keeps
(1 row)

 equipment_rows | inner_join_rows | left_join_rows 
----------------+-----------------+----------------
             16 |              13 |             16
(1 row)

                        section                         
--------------------------------------------------------
 3. Equipment a left join keeps and an inner join drops
(1 row)

 equipment_id | equipment_type | building_name 
--------------+----------------+---------------
 BLR-1        | BOILER         | (no building)
 CH-1         | CHILLER        | (no building)
 SITE         | WEATHER        | (no building)
(3 rows)
```

## Exercise

List the same three campus-level equipment rows using a `LEFT JOIN` and `WHERE b.building_id IS NULL`. Return `equipment_id` and `serves`, sorted by `equipment_id`. This is the "which lookup failed?" question.

## Answer key

<details>
<summary>Answer key</summary>

The boiler, the chiller, and the weather station. Their `building_id` is blank on purpose.

```sql
SET client_min_messages TO WARNING;

SELECT e.equipment_id, e.serves
FROM hvac.equipment AS e
LEFT JOIN hvac.buildings AS b ON b.building_id = e.building_id
WHERE b.building_id IS NULL
ORDER BY e.equipment_id;
```

```text
equipment_id |        serves        
--------------+----------------------
 BLR-1        | Campus heating water
 CH-1         | Campus chilled water
 SITE         | Outdoor air
(3 rows)
```

</details>

[Course home](../README.md) · [← Day 13](../day013/README.md) · [Day 15 →](../day015/README.md)

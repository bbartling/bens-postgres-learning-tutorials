# Day 15 — From building to equipment to points

**Module 3 of 12 · Relational databases**  
**Time:** about 50 minutes

[Course home](../README.md) · [← Day 14](../day014/README.md) · [Day 16 →](../day016/README.md)

## Plain English

Real questions cross three tabs. "How many points are in Building A, and what kind of equipment holds them?" is a join from buildings to equipment to points, then a `GROUP BY`.

`GROUP BY` is a pivot's row labels. Every column in the `SELECT` that is not inside `count` or `sum` has to be in the `GROUP BY`. If you want one row per building and equipment type, those two columns are the group.

The parent link on a VAV is another join, this time from equipment back to equipment. `parent_equipment_id` points at the AHU that feeds the box. That is `XLOOKUP` against the same sheet. The second query is that lookup.

Campus-level equipment does not appear in the first query, because the join to buildings is an inner join. Day 14 is why.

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

SELECT '1. Points by building and equipment type' AS section;

SELECT b.name AS building,
       e.equipment_type,
       count(DISTINCT e.equipment_id) AS equipment,
       count(p.point_id) AS points
FROM hvac.buildings AS b
JOIN hvac.equipment AS e ON e.building_id = b.building_id
LEFT JOIN hvac.points AS p ON p.equipment_id = e.equipment_id
GROUP BY b.name, e.equipment_type
ORDER BY b.name, e.equipment_type;

SELECT '2. Which AHU feeds which VAV' AS section;

SELECT parent.equipment_id AS ahu,
       child.equipment_id AS vav,
       child.serves
FROM hvac.equipment AS child
JOIN hvac.equipment AS parent
  ON parent.equipment_id = child.parent_equipment_id
ORDER BY parent.equipment_id, child.equipment_id;
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section                  
------------------------------------------
 1. Points by building and equipment type
(1 row)

  building  | equipment_type | equipment | points 
------------+----------------+-----------+--------
 Building A | AHU            |         2 |     16
 Building A | VAV            |         6 |     18
 Building B | AHU            |         1 |      8
 Building B | VAV            |         4 |     12
(4 rows)

           section            
------------------------------
 2. Which AHU feeds which VAV
(1 row)

  ahu  |  vav   | serves  
-------+--------+---------
 AHU-1 | VAV-A1 | Zone A1
 AHU-1 | VAV-A2 | Zone A2
 AHU-1 | VAV-A3 | Zone A3
 AHU-1 | VAV-A4 | Zone A4
 AHU-2 | VAV-A5 | Zone A5
 AHU-2 | VAV-A6 | Zone A6
 AHU-3 | VAV-B1 | Zone B1
 AHU-3 | VAV-B2 | Zone B2
 AHU-3 | VAV-B3 | Zone B3
 AHU-3 | VAV-B4 | Zone B4
(10 rows)
```

## Exercise

How many VAV boxes does each AHU feed? Return `ahu` and `vavs`. Sort by `ahu`. Use `parent_equipment_id` and `equipment_type = 'VAV'`.

## Answer key

<details>
<summary>Answer key</summary>

AHU-1 feeds four boxes, AHU-2 feeds two, AHU-3 feeds four.

```sql
SET client_min_messages TO WARNING;

SELECT parent_equipment_id AS ahu,
       count(*) AS vavs
FROM hvac.equipment
WHERE equipment_type = 'VAV'
GROUP BY parent_equipment_id
ORDER BY ahu;
```

```text
ahu  | vavs 
-------+------
 AHU-1 |    4
 AHU-2 |    2
 AHU-3 |    4
(3 rows)
```

</details>

[Course home](../README.md) · [← Day 14](../day014/README.md) · [Day 16 →](../day016/README.md)

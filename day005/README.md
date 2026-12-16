# Day 5 — A query you can read next month

**Module 1 of 12 · Windows and pgAdmin**  
**Time:** about 40 minutes

[Course home](../README.md) · [← Day 4](../day004/README.md) · [Day 6 →](../day006/README.md)

## Plain English

A query is a filter you can re-run. The spreadsheet version is a mess of hidden AutoFilter clicks. The SQL version is text. Six months from now the text still says what you meant.

Three habits make that text readable:

- Name calculated columns with `AS`, the way you would title a formula column.
- Use `LIMIT` while you are exploring, so you do not dump 100,000 trend rows into the grid.
- Put a comment above a query that is not obvious. Comments start with `--` and PostgreSQL ignores them.

`area_sqft / 1000.0` is a formula column. The `.0` matters. Dividing two integers drops the fraction. Dividing by `1000.0` keeps it.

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

-- Area in thousands of square feet, one decimal.
-- LIMIT is harmless here because the campus has two buildings.

SELECT '1. Buildings with a formula column' AS section;

SELECT building_id,
       name,
       floors,
       area_sqft,
       round(area_sqft / 1000.0, 1) AS area_thousands
FROM hvac.buildings
ORDER BY building_id
LIMIT 10;

SELECT '2. How many trend rows are in the campus' AS section;

SELECT count(*) AS telemetry_rows
FROM hvac.telemetry;
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section               
------------------------------------
 1. Buildings with a formula column
(1 row)

 building_id |    name    | floors | area_sqft | area_thousands 
-------------+------------+--------+-----------+----------------
 BLDG-A      | Building A |      3 |     45000 |           45.0
 BLDG-B      | Building B |      2 |     28000 |           28.0
(2 rows)

                 section                  
------------------------------------------
 2. How many trend rows are in the campus
(1 row)

 telemetry_rows 
----------------
         122952
(1 row)
```

## Exercise

Add a formula column `sqft_per_floor` equal to `area_sqft / floors`. Both columns are integers, so PostgreSQL will use integer division. Building A is 45000 / 3. Building B is 28000 / 2. Sort by `building_id`.

## Answer key

<details>
<summary>Answer key</summary>

Integer division is exact for these two buildings. 45000 / 3 is 15000, not 15000.0.

```sql
SET client_min_messages TO WARNING;

SELECT building_id,
       floors,
       area_sqft,
       area_sqft / floors AS sqft_per_floor
FROM hvac.buildings
ORDER BY building_id;
```

```text
building_id | floors | area_sqft | sqft_per_floor 
-------------+--------+-----------+----------------
 BLDG-A      |      3 |     45000 |          15000
 BLDG-B      |      2 |     28000 |          14000
(2 rows)
```

</details>

[Course home](../README.md) · [← Day 4](../day004/README.md) · [Day 6 →](../day006/README.md)

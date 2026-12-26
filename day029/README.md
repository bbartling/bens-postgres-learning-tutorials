# Day 29 — Functions, formulas you can call

**Module 6 of 16 · Database programming**  
**Time:** about 45 minutes

[Course home](../README.md) · [← Day 28](../day028/README.md) · [Day 30 →](../day030/README.md)

## Plain English

A function is a formula with a name and arguments. `hvac.f_to_c(55)` is easier to read, and harder to mistype, than the conversion written out in twenty queries.

`LANGUAGE sql` functions are a single query. `IMMUTABLE` tells PostgreSQL the answer depends only on the arguments. That is true for unit conversion. It is not true for a function that reads "now" or looks up a row. Do not mark those immutable.

`hvac.f_out_of_range` returns true when the absolute error is larger than a band, false when it is not, and **blank when either input is blank**. A blank sample is not "out of range", and it is not "in range" either. Nobody knows. A function that answers `false` there turns a dead sensor into a healthy one. Day 62 is about this mistake.

Both functions use `CREATE OR REPLACE`, so re-running the lesson updates them in place.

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

CREATE OR REPLACE FUNCTION hvac.f_to_c(deg_f NUMERIC)
RETURNS NUMERIC
LANGUAGE sql
IMMUTABLE
AS $$
    SELECT round((deg_f - 32) * 5.0 / 9.0, 2);
$$;

CREATE OR REPLACE FUNCTION hvac.f_out_of_range(actual NUMERIC, setpoint NUMERIC, band NUMERIC)
RETURNS BOOLEAN
LANGUAGE sql
IMMUTABLE
AS $$
    SELECT abs(actual - setpoint) > band;    -- a blank input gives a blank answer
$$;

SELECT '1. Call the functions' AS section;

SELECT hvac.f_to_c(55) AS fifty_five_f_in_c,
       hvac.f_out_of_range(67.5, 55, 3) AS hot_deck,
       hvac.f_out_of_range(55.2, 55, 3) AS normal_deck,
       hvac.f_out_of_range(NULL, 55, 3) AS blank_sample;
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section        
-----------------------
 1. Call the functions
(1 row)

 fifty_five_f_in_c | hot_deck | normal_deck | blank_sample 
-------------------+----------+-------------+--------------
             12.78 | t        | f           | 
(1 row)
```

## Exercise

Create `lab.f_clamp(value, low, high)` that pins a number into a range, the way a valve command is pinned between 0 and 100. Use `least` and `greatest`. Then clamp 120 and -5 into 0 to 100.

## Answer key

<details>
<summary>Answer key</summary>

120 becomes 100. -5 becomes 0. A command of 40 would pass through unchanged. The function does not store anything.

```sql
SET client_min_messages TO WARNING;

CREATE SCHEMA IF NOT EXISTS lab;

CREATE OR REPLACE FUNCTION lab.f_clamp(value NUMERIC, low NUMERIC, high NUMERIC)
RETURNS NUMERIC
LANGUAGE sql
IMMUTABLE
AS $$
    SELECT least(high, greatest(low, value));
$$;

SELECT lab.f_clamp(120, 0, 100) AS high_side,
       lab.f_clamp(-5, 0, 100) AS low_side,
       lab.f_clamp(40, 0, 100) AS inside;
```

```text
high_side | low_side | inside 
-----------+----------+--------
       100 |        0 |     40
(1 row)
```

</details>

[Course home](../README.md) · [← Day 28](../day028/README.md) · [Day 30 →](../day030/README.md)

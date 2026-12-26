# Day 34 — Partition by month

**Module 7 of 12 · Performance engineering**  
**Time:** about 50 minutes

[Course home](../README.md) · [← Day 33](../day033/README.md) · [Day 35 →](../day035/README.md)

## Plain English

Partitioning splits one logical table into physical pieces. For trends, the piece is usually a month. A query that names January can ignore February's piece. Maintenance such as dropping an old month drops a piece instead of deleting millions of rows one by one.

The script builds `lab.telemetry_p`, partitioned by `ts`, with one partition for January 2024. The primary key includes `ts` because, on a partitioned table, the key has to include the partition column.

Inserts go into the parent. PostgreSQL routes each row to the partition whose range contains `ts`. `tableoid::regclass` prints the piece that actually stored the row.

This is native PostgreSQL partitioning. Day 52 introduces hypertables, which are Timescale's version of the same idea with less hand-built range management. Learn this day first so the hypertable is not magic.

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

DROP TABLE IF EXISTS lab.telemetry_p;

CREATE TABLE lab.telemetry_p (
    point_id TEXT NOT NULL,
    ts TIMESTAMP NOT NULL,
    value NUMERIC(8, 2),
    PRIMARY KEY (point_id, ts)
) PARTITION BY RANGE (ts);

CREATE TABLE lab.telemetry_p_2024_01
    PARTITION OF lab.telemetry_p
    FOR VALUES FROM ('2024-01-01') TO ('2024-02-01');

INSERT INTO lab.telemetry_p (point_id, ts, value)
SELECT point_id, ts, value
FROM hvac.telemetry
WHERE point_id = 'AHU-1.SAT';

SELECT '1. Which piece holds the rows' AS section;

SELECT tableoid::regclass AS partition_name,
       count(*) AS rows
FROM lab.telemetry_p
GROUP BY tableoid
ORDER BY partition_name;

SELECT '2. A January timestamp lands in the January piece' AS section;

SELECT tableoid::regclass AS partition_name
FROM lab.telemetry_p
WHERE ts = TIMESTAMP '2024-01-18 08:00:00'
LIMIT 1;
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section            
-------------------------------
 1. Which piece holds the rows
(1 row)

     partition_name      | rows 
-------------------------+------
 lab.telemetry_p_2024_01 | 1992
(1 row)

                      section                      
---------------------------------------------------
 2. A January timestamp lands in the January piece
(1 row)

     partition_name      
-------------------------
 lab.telemetry_p_2024_01
(1 row)
```

## Exercise

How many rows landed in `lab.telemetry_p`? AHU-1 supply air is the series with the six-hour gap, so the count is a full 21 days minus 24 samples. The answer reads the partition you just built. Run the lesson first, or run the answer script, which loads the partition itself.

## Answer key

<details>
<summary>Answer key</summary>

1992 rows. 21 days times 96 samples is 2016, and the gap removed 24.

```sql
SET client_min_messages TO WARNING;

CREATE SCHEMA IF NOT EXISTS lab;

DROP TABLE IF EXISTS lab.telemetry_p;

CREATE TABLE lab.telemetry_p (
    point_id TEXT NOT NULL,
    ts TIMESTAMP NOT NULL,
    value NUMERIC(8, 2),
    PRIMARY KEY (point_id, ts)
) PARTITION BY RANGE (ts);

CREATE TABLE lab.telemetry_p_2024_01
    PARTITION OF lab.telemetry_p
    FOR VALUES FROM ('2024-01-01') TO ('2024-02-01');

INSERT INTO lab.telemetry_p (point_id, ts, value)
SELECT point_id, ts, value
FROM hvac.telemetry
WHERE point_id = 'AHU-1.SAT';

SELECT count(*) AS rows FROM lab.telemetry_p;
```

```text
rows 
------
 1992
(1 row)
```

</details>

[Course home](../README.md) · [← Day 33](../day033/README.md) · [Day 35 →](../day035/README.md)

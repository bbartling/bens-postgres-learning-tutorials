# Day 51 — What TimescaleDB adds

**Module 11 of 12 · Advanced time-series databases**  
**Time:** about 40 minutes

[Course home](../README.md) · [← Day 50](../day050/README.md) · [Day 52 →](../day052/README.md)

## Plain English

TimescaleDB is an extension. It lives inside PostgreSQL. Your `SELECT`, your joins, and pgAdmin all stay the same. What it adds is a hypertable: a table that PostgreSQL stores in time chunks so a year of 5-minute trends does not sit in one heap.

The campus historian, `hvac.telemetry`, is an ordinary table. Days 1 through 50 used it that way on purpose. These five days use a separate schema, `ts`, so a Timescale experiment cannot rewrite the campus. Each of these lessons drops and recreates `ts` at the top. Run a lesson again and you get a clean hypertable.

`create_hypertable` returns a row that includes an id. That id changes every time you rebuild, so the script calls it with `PERFORM` and then reads `timescaledb_information.hypertables`. The catalog row is the thing you can compare tomorrow.

If the extension is missing, the script stops with a message that points at the setup guide. The rest of the course does not need Timescale.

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

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_extension WHERE extname = 'timescaledb') THEN
        RAISE EXCEPTION
            'TimescaleDB is not installed in this database. See windows-setup/README.md. Days 1-50 do not need it.';
    END IF;
END $$;

SELECT '1. Extension version' AS section;

SELECT extversion AS timescaledb_version
FROM pg_extension
WHERE extname = 'timescaledb';

SELECT '2. The campus historian is not a hypertable' AS section;

SELECT count(*) AS campus_history_is_a_hypertable
FROM timescaledb_information.hypertables
WHERE hypertable_schema = 'hvac'
  AND hypertable_name = 'telemetry';

DROP SCHEMA IF EXISTS ts CASCADE;
CREATE SCHEMA ts;

CREATE TABLE ts.reading (
    equipment_id TEXT NOT NULL,
    ts TIMESTAMPTZ NOT NULL,
    value NUMERIC(8, 2) NOT NULL
);

DO $$
BEGIN
    PERFORM create_hypertable(
        'ts.reading',
        by_range('ts', INTERVAL '7 days'),
        if_not_exists => TRUE
    );
END $$;

SELECT '3. The empty hypertable, from the catalog' AS section;

SELECT hypertable_schema,
       hypertable_name,
       num_dimensions,
       num_chunks,
       compression_enabled,
       primary_dimension,
       primary_dimension_type::text AS primary_dimension_type
FROM timescaledb_information.hypertables
WHERE hypertable_schema = 'ts'
  AND hypertable_name = 'reading';
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section        
----------------------
 1. Extension version
(1 row)

 timescaledb_version 
---------------------
 2.32.3
(1 row)

                   section                   
---------------------------------------------
 2. The campus historian is not a hypertable
(1 row)

 campus_history_is_a_hypertable 
--------------------------------
                              0
(1 row)

                  section                  
-------------------------------------------
 3. The empty hypertable, from the catalog
(1 row)

 hypertable_schema | hypertable_name | num_dimensions | num_chunks | compression_enabled | primary_dimension |  primary_dimension_type  
-------------------+-----------------+----------------+------------+---------------------+-------------------+--------------------------
 ts                | reading         |              1 |          0 | f                   | ts                | timestamp with time zone
(1 row)
```

## Exercise

What is the primary dimension type of `ts.reading`? Read it from the catalog, not from memory.

## Answer key

<details>
<summary>Answer key</summary>

The column is `timestamp with time zone`. The campus table uses `timestamp without time zone` because those samples are building-local clock time. The hypertable uses `timestamptz` because that is what Timescale expects for chunking.

```sql
SET client_min_messages TO WARNING;

SELECT primary_dimension_type::text AS primary_dimension_type
FROM timescaledb_information.hypertables
WHERE hypertable_schema = 'ts'
  AND hypertable_name = 'reading';
```

```text
primary_dimension_type  
--------------------------
 timestamp with time zone
(1 row)
```

</details>

[Course home](../README.md) · [← Day 50](../day050/README.md) · [Day 52 →](../day052/README.md)

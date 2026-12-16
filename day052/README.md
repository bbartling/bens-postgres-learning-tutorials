# Day 52 — A hypertable of supply-air temperature

**Module 11 of 12 · Advanced time-series databases**  
**Time:** about 45 minutes

[Course home](../README.md) · [← Day 51](../day051/README.md) · [Day 53 →](../day053/README.md)

## Plain English

A hypertable is still a table. You `INSERT` into it and `SELECT` from it. Timescale decides which chunk holds each timestamp. With a 7-day chunk interval, the chunk edges land on a fixed calendar, not on the first row you inserted. The catalog shows those edges. It does not show an internal chunk name, because that name changes when you rebuild.

The script copies the three supply-air series out of `hvac.telemetry`. `ts AT TIME ZONE 'UTC'` takes the building-local clock time and stores that same clock reading as UTC. The session is set to UTC first, so 08:00 stays 08:00 on the page. This is a teaching choice so the grids match the campus. A production historian would store a real offset.

AHU-1 has fewer rows than AHU-2 and AHU-3. That is the gap on 11 January. The missing samples were never inserted. A hypertable does not fill holes.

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

SET TIME ZONE 'UTC';

DROP SCHEMA IF EXISTS ts CASCADE;
CREATE SCHEMA ts;

CREATE TABLE ts.sat (
    equipment_id TEXT NOT NULL,
    ts TIMESTAMPTZ NOT NULL,
    value NUMERIC(8, 2) NOT NULL
);

DO $$
BEGIN
    PERFORM create_hypertable(
        'ts.sat',
        by_range('ts', INTERVAL '7 days'),
        if_not_exists => TRUE
    );
END $$;

INSERT INTO ts.sat (equipment_id, ts, value)
SELECT p.equipment_id,
       t.ts AT TIME ZONE 'UTC',
       t.value
FROM hvac.telemetry AS t
JOIN hvac.points AS p ON p.point_id = t.point_id
WHERE p.kind = 'supply_air_temp'
  AND t.value IS NOT NULL;

SELECT '1. Rows copied, including the gap' AS section;

SELECT equipment_id, count(*) AS samples
FROM ts.sat
GROUP BY equipment_id
ORDER BY equipment_id;

SELECT '2. Chunk edges' AS section;

SELECT range_start, range_end
FROM timescaledb_information.chunks
WHERE hypertable_schema = 'ts'
  AND hypertable_name = 'sat'
ORDER BY range_start;
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section              
-----------------------------------
 1. Rows copied, including the gap
(1 row)

 equipment_id | samples 
--------------+---------
 AHU-1        |    1992
 AHU-2        |    2016
 AHU-3        |    2016
(3 rows)

    section     
----------------
 2. Chunk edges
(1 row)

      range_start       |       range_end        
------------------------+------------------------
 2024-01-04 00:00:00+00 | 2024-01-11 00:00:00+00
 2024-01-11 00:00:00+00 | 2024-01-18 00:00:00+00
 2024-01-18 00:00:00+00 | 2024-01-25 00:00:00+00
 2024-01-25 00:00:00+00 | 2024-02-01 00:00:00+00
(4 rows)
```

## Exercise

How many chunks does `ts.sat` have? Count the catalog rows.

## Answer key

<details>
<summary>Answer key</summary>

Four chunks cover 8 January through 28 January when the interval is 7 days and the edges are aligned to Timescale's calendar. The first chunk starts before the first sample. The last chunk ends after the last sample.

```sql
SET client_min_messages TO WARNING;

SELECT count(*) AS chunks
FROM timescaledb_information.chunks
WHERE hypertable_schema = 'ts'
  AND hypertable_name = 'sat';
```

```text
chunks 
--------
      4
(1 row)
```

</details>

[Course home](../README.md) · [← Day 51](../day051/README.md) · [Day 53 →](../day053/README.md)

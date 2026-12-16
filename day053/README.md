# Day 53 — Continuous aggregates

**Module 11 of 12 · Advanced time-series databases**  
**Time:** about 50 minutes

[Course home](../README.md) · [← Day 52](../day052/README.md) · [Day 54 →](../day054/README.md)

## Plain English

A continuous aggregate is a materialized view that Timescale knows how to refresh in time order. You define a `time_bucket`, you create the view `WITH NO DATA`, and you refresh it. The view holds the summary. The hypertable still holds the samples.

An hour bucket of 15-minute data should contain 4 samples when nothing is missing. That count is part of the result on purpose. A bucket with 3 samples is a bucket you should not average without saying so.

The script prints AHU-1 from 08:00 to 11:00 on 9 January, a normal morning, and the same hours on 18 January, the hot-deck morning. The rule from Day 28 is visible here without writing the rule again: the 18th sits well above a 55 F setpoint. The aggregate does not know that. You do, because you can see both mornings.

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

CREATE MATERIALIZED VIEW ts.sat_hourly
WITH (timescaledb.continuous) AS
SELECT equipment_id,
       time_bucket(INTERVAL '1 hour', ts) AS bucket,
       avg(value) AS avg_f,
       count(*) AS samples
FROM ts.sat
GROUP BY equipment_id, bucket
WITH NO DATA;

CALL refresh_continuous_aggregate('ts.sat_hourly', NULL, NULL);

SELECT '1. AHU-1, a normal morning' AS section;

SELECT bucket, round(avg_f::numeric, 2) AS avg_f, samples
FROM ts.sat_hourly
WHERE equipment_id = 'AHU-1'
  AND bucket >= TIMESTAMPTZ '2024-01-09 08:00:00+00'
  AND bucket < TIMESTAMPTZ '2024-01-09 12:00:00+00'
ORDER BY bucket;

SELECT '2. AHU-1, the hot-deck morning' AS section;

SELECT bucket, round(avg_f::numeric, 2) AS avg_f, samples
FROM ts.sat_hourly
WHERE equipment_id = 'AHU-1'
  AND bucket >= TIMESTAMPTZ '2024-01-18 08:00:00+00'
  AND bucket < TIMESTAMPTZ '2024-01-18 12:00:00+00'
ORDER BY bucket;
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section           
----------------------------
 1. AHU-1, a normal morning
(1 row)

         bucket         | avg_f | samples 
------------------------+-------+---------
 2024-01-09 08:00:00+00 | 54.93 |       4
 2024-01-09 09:00:00+00 | 54.95 |       4
 2024-01-09 10:00:00+00 | 55.04 |       4
 2024-01-09 11:00:00+00 | 54.91 |       4
(4 rows)

            section             
--------------------------------
 2. AHU-1, the hot-deck morning
(1 row)

         bucket         | avg_f | samples 
------------------------+-------+---------
 2024-01-18 08:00:00+00 | 67.64 |       4
 2024-01-18 09:00:00+00 | 67.52 |       4
 2024-01-18 10:00:00+00 | 67.41 |       4
 2024-01-18 11:00:00+00 | 67.37 |       4
(4 rows)
```

## Exercise

On 18 January, what is AHU-2's hourly average at 08:00, rounded to two decimals, and how many samples are in the bucket? AHU-2 did not get the hot-deck fault.

## Answer key

<details>
<summary>Answer key</summary>

Four samples, and an average near the setpoint. The hot deck is AHU-1's problem. The aggregate lets you check the neighbor without scanning every 15-minute row.

```sql
SET client_min_messages TO WARNING;

SELECT equipment_id,
       bucket,
       round(avg_f::numeric, 2) AS avg_f,
       samples
FROM ts.sat_hourly
WHERE equipment_id = 'AHU-2'
  AND bucket = TIMESTAMPTZ '2024-01-18 08:00:00+00';
```

```text
equipment_id |         bucket         | avg_f | samples 
--------------+------------------------+-------+---------
 AHU-2        | 2024-01-18 08:00:00+00 | 54.93 |       4
(1 row)
```

</details>

[Course home](../README.md) · [← Day 52](../day052/README.md) · [Day 54 →](../day054/README.md)

# Day 55 — Retention

**Module 11 of 12 · Advanced time-series databases**  
**Time:** about 45 minutes

[Course home](../README.md) · [← Day 54](../day054/README.md) · [Day 56 →](../day056/README.md)

## Plain English

A retention policy is a job that drops old chunks on a schedule. `add_retention_policy` returns a job id. That id is different on every database, so the script does not print it. The jobs view has a stable piece: the procedure name, the hypertable, and the schedule.

Adding the policy does not delete anything in this lesson. The policy waits for its next run. To see the effect on purpose, the script calls `drop_chunks` with `older_than` set to 18 January. `drop_chunks` drops whole chunks whose range ends at or before that instant. It does not delete a row in the middle of a chunk and leave the rest.

That is the part people get wrong. If you wanted to keep 15 January and the 15th shares a chunk with the 11th, both days leave together. Look at `earliest_kept`. It is the start of the first chunk that stayed, not the timestamp you typed.

The script removes the policy at the end so a second run does not trip over a job that still points at a table you are about to drop. Dropping the schema would have removed it too. Removing it by name is the habit to copy.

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

DO $$
BEGIN
    PERFORM add_retention_policy('ts.sat', INTERVAL '365 days', if_not_exists => TRUE);
END $$;

SELECT '1. The policy is scheduled, not finished' AS section;

SELECT proc_name,
       hypertable_name::text AS hypertable_name,
       schedule_interval::text AS schedule_interval
FROM timescaledb_information.jobs
WHERE hypertable_schema = 'ts'
  AND hypertable_name = 'sat'
  AND proc_name = 'policy_retention';

SELECT '2. Drop chunks older than 18 January' AS section;

SELECT count(*) AS rows_before FROM ts.sat;

SELECT count(*) AS chunks_dropped
FROM (
    SELECT drop_chunks('ts.sat', older_than => TIMESTAMPTZ '2024-01-18 00:00:00+00')
) AS dropped;

SELECT count(*) AS rows_after FROM ts.sat;

SELECT min(ts) AS earliest_kept
FROM ts.sat;

DO $$
BEGIN
    PERFORM remove_retention_policy('ts.sat', if_exists => TRUE);
END $$;
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section                  
------------------------------------------
 1. The policy is scheduled, not finished
(1 row)

    proc_name     | hypertable_name | schedule_interval 
------------------+-----------------+-------------------
 policy_retention | sat             | 1 day
(1 row)

               section                
--------------------------------------
 2. Drop chunks older than 18 January
(1 row)

 rows_before 
-------------
        6024
(1 row)

 chunks_dropped 
----------------
              2
(1 row)

 rows_after 
------------
       3168
(1 row)

     earliest_kept      
------------------------
 2024-01-18 00:00:00+00
(1 row)
```

## Exercise

After the drop, how many samples remain on each air handler? They should match, because the gap on 11 January lived in a chunk that was dropped.

## Answer key

<details>
<summary>Answer key</summary>

1,056 each. That is 11 days, 18 January through 28 January, at 96 samples a day. AHU-1's missing morning left with the older chunks.

```sql
SET client_min_messages TO WARNING;

SELECT equipment_id, count(*) AS samples
FROM ts.sat
GROUP BY equipment_id
ORDER BY equipment_id;
```

```text
equipment_id | samples 
--------------+---------
 AHU-1        |    1056
 AHU-2        |    1056
 AHU-3        |    1056
(3 rows)
```

</details>

[Course home](../README.md) · [← Day 54](../day054/README.md) · [Day 56 →](../day056/README.md)

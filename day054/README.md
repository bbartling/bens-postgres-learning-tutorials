# Day 54 — Compression

**Module 11 of 16 · Advanced time-series databases**  
**Time:** about 45 minutes

[Course home](../README.md) · [← Day 53](../day053/README.md) · [Day 55 →](../day055/README.md)

## Plain English

Compression stores a chunk in a tighter form. You still `SELECT` it. Timescale decompresses the rows you asked for. The settings that matter are `compress_segmentby` (the column you usually filter, here the equipment id) and `compress_orderby` (the time column).

A tiny table can get larger when you compress it. The chunk machinery has overhead, and a few dozen rows do not pay it back. This lesson uses a made-up series for that reason: 40,001 minutes of one air handler, alternating 55 F and 68 F, in its own hypertable `ts.flat_temp`. It is not campus history. It is a ruler.

Newer TimescaleDB releases call this the *columnstore*, and their documentation uses that word. The older names used here still work.

`compress_chunk` returns chunk names, and those names change when the hypertable is recreated. The script counts the calls instead of printing the names. `hypertable_compression_stats` then shows the size before and after. Query the first two minutes afterward. Compression did not change 55 into something else, and it did not delete the row.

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

CREATE TABLE ts.flat_temp (
    equipment_id TEXT NOT NULL,
    ts TIMESTAMPTZ NOT NULL,
    value NUMERIC(8, 2) NOT NULL
);

DO $$
BEGIN
    PERFORM create_hypertable(
        'ts.flat_temp',
        by_range('ts', INTERVAL '7 days'),
        if_not_exists => TRUE
    );
END $$;

INSERT INTO ts.flat_temp (equipment_id, ts, value)
SELECT 'AHU-1',
       TIMESTAMPTZ '2024-01-01 00:00:00+00' + (n * INTERVAL '1 minute'),
       CASE WHEN n % 2 = 0 THEN 55.00 ELSE 68.00 END
FROM generate_series(0, 40000) AS g(n);

ALTER TABLE ts.flat_temp SET (
    timescaledb.compress,
    timescaledb.compress_segmentby = 'equipment_id',
    timescaledb.compress_orderby = 'ts DESC'
);

SELECT '1. Chunks compressed' AS section;

SELECT count(*) AS chunks_compressed
FROM (
    SELECT compress_chunk(c, if_not_compressed => true)
    FROM show_chunks('ts.flat_temp') AS c
) AS compressed;

SELECT '2. Size before and after' AS section;

SELECT total_chunks,
       number_compressed_chunks,
       pg_size_pretty(before_compression_total_bytes) AS before_bytes,
       pg_size_pretty(after_compression_total_bytes) AS after_bytes
FROM hypertable_compression_stats('ts.flat_temp');

SELECT '3. The first two minutes are still there' AS section;

SELECT ts, value
FROM ts.flat_temp
WHERE ts < TIMESTAMPTZ '2024-01-01 00:02:00+00'
ORDER BY ts;
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section        
----------------------
 1. Chunks compressed
(1 row)

 chunks_compressed 
-------------------
                 5
(1 row)

         section          
--------------------------
 2. Size before and after
(1 row)

 total_chunks | number_compressed_chunks | before_bytes | after_bytes 
--------------+--------------------------+--------------+-------------
            5 |                        5 | 3888 kB      | 320 kB
(1 row)

                 section                  
------------------------------------------
 3. The first two minutes are still there
(1 row)

           ts           | value 
------------------------+-------
 2024-01-01 00:00:00+00 | 55.00
 2024-01-01 00:01:00+00 | 68.00
(2 rows)
```

## Exercise

How many rows does `ts.flat_temp` still have after compression?

## Answer key

<details>
<summary>Answer key</summary>

40,001. Compression changed the storage. It did not change the row count. If a count comes back short, something dropped a chunk. Compression is not that something.

```sql
SET client_min_messages TO WARNING;

SELECT count(*) AS rows_after_compression
FROM ts.flat_temp;
```

```text
rows_after_compression 
------------------------
                  40001
(1 row)
```

</details>

[Course home](../README.md) · [← Day 53](../day053/README.md) · [Day 55 →](../day055/README.md)

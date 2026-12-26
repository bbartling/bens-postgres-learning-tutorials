# Day 21 — Timestamps, days, and hours

**Module 5 of 12 · Time-series analytics**  
**Time:** about 45 minutes

[Course home](../README.md) · [← Day 20](../day020/README.md) · [Day 22 →](../day022/README.md)

## Plain English

The campus stores `ts` as `timestamp without time zone`. That is building-local time, the way a lot of BAS historians store trends. There is no offset in the column. Midnight is midnight at the building.

`date_trunc('hour', ts)` chops a timestamp down to the start of its hour. Grouping by that value is an hourly rollup, the same move as a pivot table with hours as rows.

`extract(isodow FROM ts)` is the weekday, Monday = 1 through Sunday = 7. 8 January 2024 is a Monday. 13 January is a Saturday. The query shows both so you can trust the calendar before you filter on it.

A `timestamptz` column is different. It stores an instant, and PostgreSQL displays it in the session time zone. The last query pins the session to UTC and converts one building-local timestamp as if the building were on Central Standard Time. January is standard time, six hours behind UTC. The point of the exercise is the type, not a recommendation that every building use Chicago's clock.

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

SELECT '1. Two midnights and their weekdays' AS section;

SELECT ts,
       extract(isodow FROM ts) AS iso_dow,
       to_char(ts, 'Dy') AS day_name
FROM hvac.telemetry
WHERE point_id = 'SITE.OAT'
  AND ts IN (TIMESTAMP '2024-01-08 00:00:00', TIMESTAMP '2024-01-13 00:00:00')
ORDER BY ts;

SELECT '2. Hourly mean supply air, AHU-2, morning of 9 January' AS section;

SELECT date_trunc('hour', ts) AS hour_start,
       round(avg(value)::numeric, 2) AS mean_sat,
       count(*) AS samples
FROM hvac.telemetry
WHERE point_id = 'AHU-2.SAT'
  AND ts >= TIMESTAMP '2024-01-09 06:00:00'
  AND ts < TIMESTAMP '2024-01-09 12:00:00'
GROUP BY date_trunc('hour', ts)
ORDER BY hour_start;

SELECT '3. The same clock time, read as Central Standard Time and shown in UTC' AS section;

SET TIME ZONE 'UTC';

SELECT TIMESTAMP '2024-01-08 08:00:00' AS building_local,
       (TIMESTAMP '2024-01-08 08:00:00' AT TIME ZONE 'America/Chicago') AS utc_instant;
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section               
-------------------------------------
 1. Two midnights and their weekdays
(1 row)

         ts          | iso_dow | day_name 
---------------------+---------+----------
 2024-01-08 00:00:00 |       1 | Mon
 2024-01-13 00:00:00 |       6 | Sat
(2 rows)

                        section                         
--------------------------------------------------------
 2. Hourly mean supply air, AHU-2, morning of 9 January
(1 row)

     hour_start      | mean_sat | samples 
---------------------+----------+---------
 2024-01-09 06:00:00 |    55.10 |       4
 2024-01-09 07:00:00 |    54.91 |       4
 2024-01-09 08:00:00 |    55.01 |       4
 2024-01-09 09:00:00 |    54.91 |       4
 2024-01-09 10:00:00 |    54.85 |       4
 2024-01-09 11:00:00 |    55.01 |       4
(6 rows)

                                section                                 
------------------------------------------------------------------------
 3. The same clock time, read as Central Standard Time and shown in UTC
(1 row)

   building_local    |      utc_instant       
---------------------+------------------------
 2024-01-08 08:00:00 | 2024-01-08 14:00:00+00
(1 row)
```

## Exercise

How many distinct calendar days are in `hvac.telemetry`? Name the column `days`. The history starts 8 January and ends 28 January.

## Answer key

<details>
<summary>Answer key</summary>

21 days. The generator's end is exclusive of 29 January, so the last sample is 28 January at 23:45.

```sql
SET client_min_messages TO WARNING;

SELECT count(DISTINCT ts::date) AS days
FROM hvac.telemetry;
```

```text
days 
------
   21
(1 row)
```

</details>

[Course home](../README.md) · [← Day 20](../day020/README.md) · [Day 22 →](../day022/README.md)

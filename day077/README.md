# Day 77 — How big is it, and when is the disk full?

**Module 16 of 16 · Looking after the database**  
**Time:** about 40 minutes

[Course home](../README.md) · [← Day 76](../day076/README.md) · [Day 78 →](../day078/README.md)

## Plain English

A full disk is the most common way a trend database dies, and the easiest to see coming. You need two numbers: how big it is, and how many rows arrive per day.

The arithmetic is worth doing once by hand. 1,000 points at one reading every 5 minutes are 288,000 rows a day, or 105 million a year. A row of the campus table takes about 130 bytes with its index, so that is 14 GB a year. At one reading per minute it is 68 GB.

Look at which part is large. For narrow rows such as a reading, the index is often as big as the table. A second index "just in case" costs as much disk as the data itself, and slows every insert.

There are only three ways to stay below the limit:

1. **Keep less.** Drop readings older than a date (Day 55).
2. **Pack it.** Timescale's compression often makes trends ten times smaller (Day 54).
3. **Buy disk.** Fine, if you know the date.

Leave room. PostgreSQL needs free space to work: a `VACUUM FULL` or a new index needs as much as the table itself. Act at 70 percent, not at 95.

## SQL

The script is [`lesson.sql`](lesson.sql). Open it in pgAdmin's Query Tool on `hvac_learning`, or run `psql -d hvac_learning -f lesson.sql`.

```sql
SET client_min_messages TO WARNING;

SELECT '1. Table and index, largest first' AS section;

SELECT n.nspname || '.' || c.relname AS table_name,
       pg_size_pretty(pg_table_size(c.oid)) AS table_size,
       pg_size_pretty(pg_indexes_size(c.oid)) AS index_size
FROM pg_class AS c
JOIN pg_namespace AS n ON n.oid = c.relnamespace
WHERE c.relkind = 'r' AND n.nspname IN ('hvac', 'fdd')
ORDER BY pg_total_relation_size(c.oid) DESC
LIMIT 2;

SELECT '2. How fast it grows' AS section;

WITH daily AS (
    SELECT date_trunc('day', ts) AS day, count(*) AS rows
    FROM hvac.telemetry
    GROUP BY 1
)
SELECT round(avg(rows)) AS rows_per_day,
       round(avg(rows) * 365) AS rows_per_year,
       round(avg(rows) * 365 * 130 / 1e9, 2) AS gb_per_year
FROM daily;
```

## Expected results

From `lesson.sql`:

```text
section              
-----------------------------------
 1. Table and index, largest first
(1 row)

   table_name   | table_size | index_size 
----------------+------------+------------
 fdd.sample     | 8240 kB    | 10 MB
 hvac.telemetry | 7720 kB    | 8392 kB
(2 rows)

       section        
----------------------
 2. How fast it grows
(1 row)

 rows_per_day | rows_per_year | gb_per_year 
--------------+---------------+-------------
         5855 |       2137023 |        0.28
(1 row)
```

## In Open-FDD

A plan before the disk fills: how many points, how often, how long to keep, compressed or not. Write the four answers in the site's notes. Open-FDD's plugin has a size limit setting for its own results, but the readings belong to the historian, and their retention is your decision.

## Exercise

A site has 2,500 points, one reading per minute, and keeps 2 years. How many GB is that at 130 bytes per row? Let PostgreSQL do the arithmetic. Name the column `gb`, rounded to whole GB.

## Answer key

<details>
<summary>Answer key</summary>

More than most people guess. At one reading per 5 minutes it is a fifth. Ask what the rules need before you choose the interval: five minutes is enough for almost all of them.

```sql
SET client_min_messages TO WARNING;

SELECT round(2500 * 60 * 24 * 365 * 2::numeric * 130 / 1e9) AS gb;
```

```text
gb  
-----
 342
(1 row)
```

</details>

[Course home](../README.md) · [← Day 76](../day076/README.md) · [Day 78 →](../day078/README.md)

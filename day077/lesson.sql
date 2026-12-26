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

SET client_min_messages TO WARNING;

WITH reading AS (SELECT 68::numeric AS sat, NULL::numeric AS sp)
SELECT CASE WHEN sat > sp + 3 THEN 1 ELSE 0 END AS careless,
       CASE WHEN sat IS NULL OR sp IS NULL THEN NULL
            WHEN sat > sp + 3 THEN 1
            ELSE 0 END AS honest
FROM reading;

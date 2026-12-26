SET client_min_messages TO WARNING;

WITH expected AS (
    SELECT generate_series(
        TIMESTAMP '2024-01-08 00:00:00',
        TIMESTAMP '2024-01-28 23:45:00',
        INTERVAL '15 minutes'
    ) AS ts
)
SELECT count(*) - count(t.ts) AS missing
FROM expected AS e
LEFT JOIN hvac.telemetry AS t
  ON t.ts = e.ts
 AND t.point_id = 'SITE.OAT';

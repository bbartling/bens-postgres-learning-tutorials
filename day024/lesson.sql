SET client_min_messages TO WARNING;

SELECT '1. AHU-1 supply air, 08:00 to 16:00 on 11 January' AS section;

WITH expected AS (
    SELECT generate_series(
        TIMESTAMP '2024-01-11 08:00:00',
        TIMESTAMP '2024-01-11 16:00:00',
        INTERVAL '15 minutes'
    ) AS ts
),
actual AS (
    SELECT ts
    FROM hvac.telemetry
    WHERE point_id = 'AHU-1.SAT'
      AND ts >= TIMESTAMP '2024-01-11 08:00:00'
      AND ts <= TIMESTAMP '2024-01-11 16:00:00'
)
SELECT count(*) AS expected_samples,
       count(actual.ts) AS present_samples,
       count(*) - count(actual.ts) AS missing_samples
FROM expected
LEFT JOIN actual USING (ts);

SELECT '2. The first eight missing timestamps' AS section;

WITH expected AS (
    SELECT generate_series(
        TIMESTAMP '2024-01-11 08:00:00',
        TIMESTAMP '2024-01-11 16:00:00',
        INTERVAL '15 minutes'
    ) AS ts
),
actual AS (
    SELECT ts
    FROM hvac.telemetry
    WHERE point_id = 'AHU-1.SAT'
      AND ts >= TIMESTAMP '2024-01-11 08:00:00'
      AND ts <= TIMESTAMP '2024-01-11 16:00:00'
)
SELECT expected.ts AS missing_ts
FROM expected
LEFT JOIN actual USING (ts)
WHERE actual.ts IS NULL
ORDER BY expected.ts
LIMIT 8;

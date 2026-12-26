SET client_min_messages TO WARNING;

CREATE SCHEMA IF NOT EXISTS lab;

DROP TABLE IF EXISTS lab.gap_fill;

CREATE TABLE lab.gap_fill AS
WITH expected AS (
    SELECT generate_series(
        TIMESTAMP '2024-01-11 08:00:00',
        TIMESTAMP '2024-01-11 16:00:00',
        INTERVAL '15 minutes'
    ) AS ts
),
actual AS (
    SELECT ts, value
    FROM hvac.telemetry
    WHERE point_id = 'AHU-1.SAT'
      AND ts >= TIMESTAMP '2024-01-11 08:00:00'
      AND ts <= TIMESTAMP '2024-01-11 16:00:00'
),
marked AS (
    SELECT e.ts,
           a.value AS raw_value,
           sum(CASE WHEN a.value IS NULL THEN 0 ELSE 1 END)
               OVER (ORDER BY e.ts) AS grp
    FROM expected AS e
    LEFT JOIN actual AS a ON a.ts = e.ts
)
SELECT ts,
       raw_value,
       first_value(raw_value) OVER (PARTITION BY grp ORDER BY ts) AS carried_forward
FROM marked;

SELECT '1. Counts for the window' AS section;

SELECT count(*) AS expected_samples,
       count(raw_value) AS present_samples,
       count(*) FILTER (WHERE raw_value IS NULL) AS missing_samples
FROM lab.gap_fill;

SELECT '2. Last real sample, then the carried values' AS section;

SELECT ts, raw_value, carried_forward
FROM lab.gap_fill
WHERE ts >= TIMESTAMP '2024-01-11 08:45:00'
  AND ts < TIMESTAMP '2024-01-11 10:00:00'
ORDER BY ts;

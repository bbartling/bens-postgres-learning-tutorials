SET client_min_messages TO WARNING;

DROP MATERIALIZED VIEW IF EXISTS hvac.mv_daily_sat;

CREATE MATERIALIZED VIEW hvac.mv_daily_sat AS
SELECT p.equipment_id,
       date_trunc('day', t.ts)::date AS day,
       round(avg(t.value), 2) AS mean_sat,
       count(t.value) AS samples
FROM hvac.telemetry AS t
JOIN hvac.points AS p ON p.point_id = t.point_id
WHERE p.kind = 'supply_air_temp'
GROUP BY p.equipment_id, date_trunc('day', t.ts);

SELECT '1. Daily means on 18 January' AS section;

SELECT equipment_id, day, mean_sat, samples
FROM hvac.mv_daily_sat
WHERE day = DATE '2024-01-18'
ORDER BY equipment_id;

SELECT '2. Refresh is a separate step' AS section;

REFRESH MATERIALIZED VIEW hvac.mv_daily_sat;

SELECT count(*) AS daily_rows FROM hvac.mv_daily_sat;

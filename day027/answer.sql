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

SELECT count(*) AS days
FROM hvac.mv_daily_sat
WHERE equipment_id = 'AHU-2';

SET client_min_messages TO WARNING;

CREATE SCHEMA IF NOT EXISTS fdd;

CREATE OR REPLACE VIEW fdd.v_point_map AS
SELECT p.point_id,
       p.equipment_id,
       e.equipment_type,
       e.building_id,
       p.kind,
       p.unit,
       p.brick_class
FROM hvac.points AS p
JOIN hvac.equipment AS e ON e.equipment_id = p.equipment_id;

DROP VIEW IF EXISTS fdd.v_fault_report;
DROP VIEW IF EXISTS fdd.v_stuck_damper;

CREATE VIEW fdd.v_stuck_damper AS
SELECT m.equipment_id,
       t.ts::date AS day,
       count(*) AS samples,
       min(t.value) AS position_pct
FROM fdd.v_point_map AS m
JOIN hvac.telemetry AS t ON t.point_id = m.point_id
WHERE m.kind = 'oa_damper_cmd'
GROUP BY m.equipment_id, t.ts::date
HAVING count(*) = 96
   AND min(t.value) = max(t.value)
   AND max(t.value) <> 0;

SELECT count(*) AS ahu1_stuck_days
FROM fdd.v_stuck_damper
WHERE equipment_id = 'AHU-1';

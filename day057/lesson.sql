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

CREATE OR REPLACE VIEW fdd.v_sat_out_of_range AS
SELECT sat.ts,
       sat_map.equipment_id,
       sat.value AS supply_f,
       sp.value AS setpoint_f
FROM fdd.v_point_map AS sat_map
JOIN hvac.telemetry AS sat ON sat.point_id = sat_map.point_id
JOIN fdd.v_point_map AS sp_map
    ON sp_map.equipment_id = sat_map.equipment_id
   AND sp_map.kind = 'supply_air_temp_sp'
JOIN hvac.telemetry AS sp
    ON sp.point_id = sp_map.point_id
   AND sp.ts = sat.ts
JOIN fdd.v_point_map AS fan_map
    ON fan_map.equipment_id = sat_map.equipment_id
   AND fan_map.kind = 'fan_status'
JOIN hvac.telemetry AS fan
    ON fan.point_id = fan_map.point_id
   AND fan.ts = sat.ts
WHERE sat_map.kind = 'supply_air_temp'
  AND fan.value = 1
  AND sat.value > sp.value + 3;

SELECT '1. Days the rule fired' AS section;

SELECT equipment_id, ts::date AS day, count(*) AS samples
FROM fdd.v_sat_out_of_range
GROUP BY equipment_id, ts::date
ORDER BY equipment_id, day;

SELECT '2. The first sample of the hot morning' AS section;

SELECT ts, equipment_id, supply_f, setpoint_f
FROM fdd.v_sat_out_of_range
WHERE ts = TIMESTAMP '2024-01-18 08:00:00';

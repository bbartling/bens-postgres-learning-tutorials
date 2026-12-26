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

CREATE OR REPLACE VIEW fdd.v_simultaneous_heat_cool AS
SELECT h.ts,
       h_map.equipment_id,
       h.value AS heating_pct,
       c.value AS cooling_pct
FROM fdd.v_point_map AS h_map
JOIN hvac.telemetry AS h ON h.point_id = h_map.point_id
JOIN fdd.v_point_map AS c_map
    ON c_map.equipment_id = h_map.equipment_id
   AND c_map.kind = 'cooling_valve_cmd'
JOIN hvac.telemetry AS c
    ON c.point_id = c_map.point_id
   AND c.ts = h.ts
JOIN fdd.v_point_map AS fan_map
    ON fan_map.equipment_id = h_map.equipment_id
   AND fan_map.kind = 'fan_status'
JOIN hvac.telemetry AS fan
    ON fan.point_id = fan_map.point_id
   AND fan.ts = h.ts
WHERE h_map.kind = 'heating_valve_cmd'
  AND fan.value = 1
  AND h.value > 15
  AND c.value > 15;

SELECT '1. Where both valves were open' AS section;

SELECT equipment_id,
       ts::date AS day,
       count(*) AS samples,
       min(heating_pct) AS min_heat,
       min(cooling_pct) AS min_cool
FROM fdd.v_simultaneous_heat_cool
GROUP BY equipment_id, ts::date
ORDER BY equipment_id, day;

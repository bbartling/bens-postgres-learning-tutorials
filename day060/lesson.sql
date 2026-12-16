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

CREATE OR REPLACE VIEW fdd.v_flatline_sensor AS
SELECT m.equipment_id,
       m.point_id,
       t.ts::date AS day,
       count(*) AS samples,
       min(t.value) AS stuck_value
FROM fdd.v_point_map AS m
JOIN hvac.telemetry AS t ON t.point_id = m.point_id
WHERE m.kind = 'zone_air_temp'
GROUP BY m.equipment_id, m.point_id, t.ts::date
HAVING count(*) = 96
   AND min(t.value) = max(t.value);

CREATE OR REPLACE VIEW fdd.v_data_gap AS
WITH expected AS (
    SELECT m.equipment_id, m.point_id, g.ts
    FROM fdd.v_point_map AS m
    CROSS JOIN generate_series(
        TIMESTAMP '2024-01-08 00:00:00',
        TIMESTAMP '2024-01-28 23:45:00',
        INTERVAL '15 minutes'
    ) AS g(ts)
    WHERE m.kind = 'supply_air_temp'
)
SELECT e.equipment_id,
       e.ts::date AS day,
       count(*) FILTER (WHERE t.point_id IS NULL) AS missing
FROM expected AS e
LEFT JOIN hvac.telemetry AS t
    ON t.point_id = e.point_id
   AND t.ts = e.ts
GROUP BY e.equipment_id, e.ts::date
HAVING count(*) FILTER (WHERE t.point_id IS NULL) > 0;

CREATE OR REPLACE VIEW fdd.v_fault_report AS
SELECT 'sat_out_of_range'::text AS rule,
       equipment_id,
       ts::date AS day,
       count(*)::integer AS samples
FROM fdd.v_sat_out_of_range
GROUP BY equipment_id, ts::date
UNION ALL
SELECT 'simultaneous_heat_cool', equipment_id, ts::date, count(*)::integer
FROM fdd.v_simultaneous_heat_cool
GROUP BY equipment_id, ts::date
UNION ALL
SELECT 'stuck_damper', equipment_id, day, samples::integer
FROM fdd.v_stuck_damper
UNION ALL
SELECT 'sensor_flatline', equipment_id, day, samples::integer
FROM fdd.v_flatline_sensor
UNION ALL
SELECT 'data_gap', equipment_id, day, missing::integer
FROM fdd.v_data_gap;

SELECT '1. The report' AS section;

SELECT rule, equipment_id, day, samples
FROM fdd.v_fault_report
ORDER BY day, rule, equipment_id;

SELECT '2. Planted faults, other than blank values' AS section;

SELECT f.fault_id,
       f.rule_family,
       f.equipment_id,
       COALESCE(sum(r.samples), 0) AS reported_samples
FROM hvac.injected_faults AS f
LEFT JOIN fdd.v_fault_report AS r
    ON r.equipment_id = f.equipment_id
   AND r.day BETWEEN f.starts_at::date AND f.ends_at::date
   AND r.rule = CASE f.rule_family
        WHEN 'SAT_OUT_OF_RANGE' THEN 'sat_out_of_range'
        WHEN 'SIMULTANEOUS_HEAT_COOL' THEN 'simultaneous_heat_cool'
        WHEN 'STUCK_DAMPER' THEN 'stuck_damper'
        WHEN 'SENSOR_FLATLINE' THEN 'sensor_flatline'
        WHEN 'DATA_GAP' THEN 'data_gap'
   END
WHERE f.rule_family <> 'NULL_VALUE'
GROUP BY f.fault_id, f.rule_family, f.equipment_id, f.starts_at
ORDER BY f.starts_at;

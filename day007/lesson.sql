SET client_min_messages TO WARNING;

SELECT '1. Three points on AHU-1' AS section;

SELECT point_id, kind, unit
FROM hvac.points
WHERE equipment_id = 'AHU-1'
  AND kind IN ('supply_air_temp', 'supply_air_temp_sp', 'cooling_valve_cmd')
ORDER BY point_id;

SELECT '2. AHU-1 supply air above 60 F, 08:00 to 09:00 on 18 January' AS section;

SELECT ts, value
FROM hvac.telemetry
WHERE point_id = 'AHU-1.SAT'
  AND ts >= TIMESTAMP '2024-01-18 08:00:00'
  AND ts < TIMESTAMP '2024-01-18 09:00:00'
  AND value > 60
ORDER BY ts;

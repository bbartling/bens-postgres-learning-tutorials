SET client_min_messages TO WARNING;

SELECT '1. One sample, Fahrenheit and Celsius' AS section;

SELECT point_id,
       ts,
       value AS deg_f,
       round(((value - 32) * 5.0 / 9.0)::numeric, 2) AS deg_c
FROM hvac.telemetry
WHERE point_id = 'AHU-1.SAT'
  AND ts = TIMESTAMP '2024-01-08 08:00:00';

SELECT '2. Only the columns a tech asked for' AS section;

SELECT equipment_id, name, serves
FROM hvac.equipment
WHERE equipment_type = 'AHU'
ORDER BY equipment_id;

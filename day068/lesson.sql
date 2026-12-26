SET client_min_messages TO WARNING;

SELECT '1. A piece of the history table a rule reads' AS section;

SELECT ts AT TIME ZONE 'America/Chicago' AS local_time,
       round(max(value) FILTER (WHERE role = 'discharge_air_temperature')::numeric, 2) AS discharge_air_temperature,
       round(max(value) FILTER (WHERE role = 'discharge_air_temperature_setpoint')::numeric, 2) AS setpoint,
       max(value) FILTER (WHERE role = 'supply_fan_operating_status') AS fan_status
FROM fdd.input_sample
JOIN fdd.point USING (site_id, point_key)
WHERE equipment_id = 'AHU-1'
  AND ts >= TIMESTAMPTZ '2024-01-18 07:45 America/Chicago'
  AND ts < TIMESTAMPTZ '2024-01-18 08:30 America/Chicago'
GROUP BY ts
ORDER BY ts;

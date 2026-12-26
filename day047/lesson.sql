SET client_min_messages TO WARNING;

SELECT '1. One row per AHU, supply sensor as a column' AS section;

SELECT e.equipment_id AS ahu,
       max(p.point_id) FILTER (WHERE p.kind = 'supply_air_temp') AS supply_air_temperature,
       max(p.point_id) FILTER (WHERE p.kind = 'fan_status') AS fan_status
FROM hvac.equipment AS e
LEFT JOIN hvac.points AS p ON p.equipment_id = e.equipment_id
WHERE e.equipment_type = 'AHU'
GROUP BY e.equipment_id
ORDER BY e.equipment_id;

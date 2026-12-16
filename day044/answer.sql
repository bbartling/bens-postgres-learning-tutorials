SET client_min_messages TO WARNING;

SELECT count(*) AS supply_sensors
FROM hvac.points
WHERE kind = 'supply_air_temp';

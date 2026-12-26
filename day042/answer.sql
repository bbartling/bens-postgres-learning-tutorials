SET client_min_messages TO WARNING;

SELECT count(*) AS zone_sensors
FROM hvac.points
WHERE brick_class = 'Zone_Air_Temperature_Sensor';

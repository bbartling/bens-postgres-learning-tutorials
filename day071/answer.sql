SET client_min_messages TO WARNING;

SELECT string_agg(role, ', ' ORDER BY role) AS required_roles
FROM (VALUES ('heating_valve_position_command', 1),
             ('cooling_valve_position_command', 1),
             ('supply_fan_operating_status', 0)) AS shape(role, min_count)
WHERE min_count >= 1;

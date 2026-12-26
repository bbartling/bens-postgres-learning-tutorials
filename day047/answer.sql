SET client_min_messages TO WARNING;

SELECT count(*) AS ahus_with_both
FROM (
    SELECT e.equipment_id
    FROM hvac.equipment AS e
    LEFT JOIN hvac.points AS p ON p.equipment_id = e.equipment_id
    WHERE e.equipment_type = 'AHU'
    GROUP BY e.equipment_id
    HAVING count(*) FILTER (WHERE p.kind = 'supply_air_temp') = 1
       AND count(*) FILTER (WHERE p.kind = 'fan_status') = 1
) AS ready;

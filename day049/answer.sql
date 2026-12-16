SET client_min_messages TO WARNING;

WITH matches AS (
    SELECT *
    FROM (
        VALUES
            ('AHU-1', 'AHU-1.SAT'),
            ('AHU-3', 'AHU-3.SAT.A'),
            ('AHU-3', 'AHU-3.SAT.B')
    ) AS m(ahu, sensor)
)
SELECT count(m.sensor) AS sensors
FROM (VALUES ('AHU-2')) AS a(ahu)
LEFT JOIN matches AS m ON m.ahu = a.ahu;

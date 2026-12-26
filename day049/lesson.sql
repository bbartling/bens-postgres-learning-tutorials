SET client_min_messages TO WARNING;

SELECT '1. A value list with a missing sensor and a double sensor' AS section;

WITH matches AS (
    SELECT *
    FROM (
        VALUES
            ('AHU-1', 'AHU-1.SAT'),
            ('AHU-3', 'AHU-3.SAT.A'),
            ('AHU-3', 'AHU-3.SAT.B')
    ) AS m(ahu, sensor)
),
ahus AS (
    SELECT *
    FROM (VALUES ('AHU-1'), ('AHU-2'), ('AHU-3')) AS a(ahu)
)
SELECT a.ahu,
       count(m.sensor) AS sensors,
       max(m.sensor) AS singleton_if_you_are_careless
FROM ahus AS a
LEFT JOIN matches AS m ON m.ahu = a.ahu
GROUP BY a.ahu
ORDER BY a.ahu;

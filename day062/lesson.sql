SET client_min_messages TO WARNING;

SELECT '1. Three answers, not two' AS section;

SELECT 80 > 75 AS hot,
       70 > 75 AS not_hot,
       NULL::int > 75 AS unknown,
       NULL::int = NULL::int AS blank_equals_blank,
       NULL::int IS NULL AS the_right_question;

SELECT '2. The false PASS: four blank samples counted as healthy' AS section;

SELECT count(*) AS samples,
       sum(CASE WHEN value > 90 THEN 1 ELSE 0 END) AS hot,
       sum(CASE WHEN value > 90 THEN 0 ELSE 1 END) AS called_healthy,
       count(value) AS really_known
FROM hvac.telemetry
WHERE point_id = 'AHU-2.MAT'
  AND ts >= TIMESTAMP '2024-01-12 08:00'
  AND ts < TIMESTAMP '2024-01-12 12:00';

SELECT '3. The honest version' AS section;

WITH judged AS (
    SELECT ts,
           CASE WHEN value IS NULL THEN NULL
                WHEN value > 90 THEN 1
                ELSE 0 END AS raw_fault
    FROM hvac.telemetry
    WHERE point_id = 'AHU-2.MAT'
      AND ts >= TIMESTAMP '2024-01-12 08:00'
      AND ts < TIMESTAMP '2024-01-12 12:00'
)
SELECT count(*) FILTER (WHERE raw_fault = 1) * 0.25 AS fault_hours,
       count(raw_fault) * 0.25 AS covered_hours,
       count(*) * 0.25 AS window_hours
FROM judged;

SELECT '4. NOT IN with a blank in the list returns nothing at all' AS section;

SELECT (SELECT count(*) FROM hvac.buildings
        WHERE building_id NOT IN (SELECT building_id FROM hvac.equipment WHERE equipment_type = 'CHILLER')) AS with_not_in,
       (SELECT count(*) FROM hvac.buildings AS b
        WHERE NOT EXISTS (SELECT 1 FROM hvac.equipment AS e
                          WHERE e.equipment_type = 'CHILLER' AND e.building_id = b.building_id)) AS with_not_exists;

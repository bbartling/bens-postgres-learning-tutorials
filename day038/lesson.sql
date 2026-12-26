SET client_min_messages TO WARNING;

SELECT '1. Row counts that should match the CSVs' AS section;

SELECT
    (SELECT count(*) FROM hvac.equipment) AS equipment_rows,
    (SELECT count(*) FROM hvac.points) AS point_rows,
    (SELECT count(*) FROM hvac.buildings) AS building_rows;

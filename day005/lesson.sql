SET client_min_messages TO WARNING;

-- Area in thousands of square feet, one decimal.
-- LIMIT is harmless here because the campus has two buildings.

SELECT '1. Buildings with a formula column' AS section;

SELECT building_id,
       name,
       floors,
       area_sqft,
       round(area_sqft / 1000.0, 1) AS area_thousands
FROM hvac.buildings
ORDER BY building_id
LIMIT 10;

SELECT '2. How many trend rows are in the campus' AS section;

SELECT count(*) AS telemetry_rows
FROM hvac.telemetry;

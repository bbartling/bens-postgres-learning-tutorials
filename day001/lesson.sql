SET client_min_messages TO WARNING;

SELECT '1. Server version' AS section;

SELECT version();

SELECT '2. Where you are connected' AS section;

SELECT current_database() AS database_name,
       current_user AS login_role,
       current_schema() AS current_schema;

SELECT '3. Campus buildings already loaded' AS section;

SELECT building_id, name, floors, area_sqft
FROM hvac.buildings
ORDER BY building_id;

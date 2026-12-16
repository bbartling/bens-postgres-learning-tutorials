SET client_min_messages TO WARNING;

SELECT building_id,
       floors,
       area_sqft,
       area_sqft / floors AS sqft_per_floor
FROM hvac.buildings
ORDER BY building_id;

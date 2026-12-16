SET client_min_messages TO WARNING;

SELECT '1. Point classes stored on the table' AS section;

SELECT brick_class, count(*) AS points
FROM hvac.points
GROUP BY brick_class
ORDER BY brick_class;

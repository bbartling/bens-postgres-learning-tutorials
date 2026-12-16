SET client_min_messages TO WARNING;

SELECT count(*) AS ahu1_points_in_the_sql_question
FROM hvac.points
WHERE point_id IN ('AHU-1.SAT', 'AHU-1.CLG');

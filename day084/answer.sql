SET client_min_messages TO WARNING;

SELECT 'results without covered time' AS check_name,
       CASE WHEN count(*) = 0 THEN 'ok' ELSE 'LOOK' END AS status,
       count(*) || ' results could not be judged' AS detail
FROM fdd.rule_result
WHERE site_id = 'campus'
  AND coalesce(covered_hours, 0) = 0;

SET client_min_messages TO WARNING;

SELECT role, count(*) AS points
FROM fdd.point
GROUP BY role
HAVING count(*) > 3
ORDER BY points DESC, role;

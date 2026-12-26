SET client_min_messages TO WARNING;

SELECT '1. What a restore must bring back: the numbers to compare' AS section;

SELECT (SELECT count(*) FROM hvac.telemetry) AS readings,
       (SELECT count(*) FROM hvac.points) AS points,
       (SELECT max(ts) FROM hvac.telemetry) AS newest,
       (SELECT round(sum(value), 2) FROM hvac.telemetry) AS checksum;

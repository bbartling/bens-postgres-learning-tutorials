SET client_min_messages TO WARNING;

SELECT count(DISTINCT ts::date) AS days
FROM hvac.telemetry;

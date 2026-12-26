SET client_min_messages TO WARNING;

CREATE SCHEMA IF NOT EXISTS lab;

DROP TABLE IF EXISTS lab.refresh_log;
DROP MATERIALIZED VIEW IF EXISTS lab.mv_oat_daily;

CREATE TABLE lab.refresh_log (
    note TEXT NOT NULL
);

CREATE MATERIALIZED VIEW lab.mv_oat_daily AS
SELECT ts::date AS day,
       round(avg(value), 2) AS mean_oat
FROM hvac.telemetry
WHERE point_id = 'SITE.OAT'
GROUP BY ts::date;

CREATE OR REPLACE PROCEDURE lab.refresh_oat(note TEXT)
LANGUAGE plpgsql
AS $$
BEGIN
    REFRESH MATERIALIZED VIEW lab.mv_oat_daily;
    DELETE FROM lab.refresh_log;
    INSERT INTO lab.refresh_log (note) VALUES (note);
END;
$$;

CALL lab.refresh_oat('day 30 practice');

SELECT '1. The note the procedure wrote' AS section;

SELECT note FROM lab.refresh_log;

SELECT '2. The snapshot it refreshed' AS section;

SELECT count(*) AS days,
       min(day) AS first_day,
       max(day) AS last_day
FROM lab.mv_oat_daily;

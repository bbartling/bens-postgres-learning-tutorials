SET client_min_messages TO WARNING;

SELECT '1. Two midnights and their weekdays' AS section;

SELECT ts,
       extract(isodow FROM ts) AS iso_dow,
       to_char(ts, 'Dy') AS day_name
FROM hvac.telemetry
WHERE point_id = 'SITE.OAT'
  AND ts IN (TIMESTAMP '2024-01-08 00:00:00', TIMESTAMP '2024-01-13 00:00:00')
ORDER BY ts;

SELECT '2. Hourly mean supply air, AHU-2, morning of 9 January' AS section;

SELECT date_trunc('hour', ts) AS hour_start,
       round(avg(value)::numeric, 2) AS mean_sat,
       count(*) AS samples
FROM hvac.telemetry
WHERE point_id = 'AHU-2.SAT'
  AND ts >= TIMESTAMP '2024-01-09 06:00:00'
  AND ts < TIMESTAMP '2024-01-09 12:00:00'
GROUP BY date_trunc('hour', ts)
ORDER BY hour_start;

SELECT '3. The same clock time, read as Central Standard Time and shown in UTC' AS section;

SET TIME ZONE 'UTC';

SELECT TIMESTAMP '2024-01-08 08:00:00' AS building_local,
       (TIMESTAMP '2024-01-08 08:00:00' AT TIME ZONE 'America/Chicago') AS utc_instant;

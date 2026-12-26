SET client_min_messages TO WARNING;

SET TIME ZONE 'UTC';

SELECT '1. A temperature needs the offset, a difference does not' AS section;

SELECT round((55 * p.si_scale + p.si_offset)::numeric, 2) AS setpoint_c,
       round((3 * p.si_scale)::numeric, 2) AS band_c,
       round((3 * p.si_scale + p.si_offset)::numeric, 2) AS band_wrong
FROM fdd.point AS p
WHERE p.point_key = 'AHU-1.SAT';

SELECT '2. The same wall clock is two different instants' AS section;

SELECT TIMESTAMP '2024-01-18 08:00' AT TIME ZONE 'America/Chicago' AS winter_instant,
       TIMESTAMP '2024-07-18 08:00' AT TIME ZONE 'America/Chicago' AS summer_instant;

SELECT '3. How long is a day? Count the 15 minute samples from midnight to midnight' AS section;

SELECT day::date AS day,
       extract(epoch FROM ((day + INTERVAL '1 day') AT TIME ZONE 'America/Chicago')
                        - (day AT TIME ZONE 'America/Chicago'))::int / 900 AS samples
FROM (VALUES (TIMESTAMP '2024-03-09'), ('2024-03-10'), ('2024-11-03')) AS d(day);

SELECT '4. One wall-clock time in November, two instants' AS section;

SELECT i AS instant, i AT TIME ZONE 'America/Chicago' AS wall_clock
FROM (VALUES (TIMESTAMPTZ '2024-11-03 06:30+00'), ('2024-11-03 07:30+00')) AS t(i);

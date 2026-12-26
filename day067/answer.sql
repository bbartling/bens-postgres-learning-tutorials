SET client_min_messages TO WARNING;

SELECT min(ts) AT TIME ZONE 'America/Chicago' AS first_local,
       max(ts) AT TIME ZONE 'America/Chicago' AS last_local
FROM fdd.sample;

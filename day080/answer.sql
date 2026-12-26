SET client_min_messages TO WARNING;

SELECT round(extract(epoch FROM TIME '16:30' - TIME '01:00') / 3600, 1) AS hours_lost;

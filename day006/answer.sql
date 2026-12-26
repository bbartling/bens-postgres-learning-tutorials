SET client_min_messages TO WARNING;

SELECT round(((32 - 32) * 5.0 / 9.0)::numeric, 2) AS freezing_c,
       round(((212 - 32) * 5.0 / 9.0)::numeric, 2) AS boiling_c;

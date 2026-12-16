SET client_min_messages TO WARNING;

SELECT count(*) AS rows_after_compression
FROM ts.flat_temp;

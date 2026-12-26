SET client_min_messages TO WARNING;

SELECT round(2500 * 60 * 24 * 365 * 2::numeric * 130 / 1e9) AS gb;

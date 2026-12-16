SET client_min_messages TO WARNING;

SELECT pg_encoding_to_char(encoding) AS encoding
FROM pg_database
WHERE datname = 'hvac_learning';

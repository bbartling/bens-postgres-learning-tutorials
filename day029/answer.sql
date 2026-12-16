SET client_min_messages TO WARNING;

CREATE SCHEMA IF NOT EXISTS lab;

CREATE OR REPLACE FUNCTION lab.f_clamp(value NUMERIC, low NUMERIC, high NUMERIC)
RETURNS NUMERIC
LANGUAGE sql
IMMUTABLE
AS $$
    SELECT least(high, greatest(low, value));
$$;

SELECT lab.f_clamp(120, 0, 100) AS high_side,
       lab.f_clamp(-5, 0, 100) AS low_side,
       lab.f_clamp(40, 0, 100) AS inside;

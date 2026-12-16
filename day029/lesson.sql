SET client_min_messages TO WARNING;

CREATE OR REPLACE FUNCTION hvac.f_to_c(deg_f NUMERIC)
RETURNS NUMERIC
LANGUAGE sql
IMMUTABLE
AS $$
    SELECT round((deg_f - 32) * 5.0 / 9.0, 2);
$$;

CREATE OR REPLACE FUNCTION hvac.f_out_of_range(actual NUMERIC, setpoint NUMERIC, band NUMERIC)
RETURNS BOOLEAN
LANGUAGE sql
IMMUTABLE
AS $$
    SELECT actual IS NOT NULL
       AND setpoint IS NOT NULL
       AND abs(actual - setpoint) > band;
$$;

SELECT '1. Call the functions' AS section;

SELECT hvac.f_to_c(55) AS fifty_five_f_in_c,
       hvac.f_out_of_range(67.5, 55, 3) AS hot_deck,
       hvac.f_out_of_range(55.2, 55, 3) AS normal_deck,
       hvac.f_out_of_range(NULL, 55, 3) AS blank_sample;

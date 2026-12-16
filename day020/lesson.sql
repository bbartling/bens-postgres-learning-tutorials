SET client_min_messages TO WARNING;

SELECT '1. AHU-1 heating valve against outdoor air, weekday occupied hours' AS section;

SELECT round(regr_slope(htg.value, oat.value)::numeric, 3) AS slope_pct_per_f,
       round(regr_intercept(htg.value, oat.value)::numeric, 2) AS intercept_pct,
       round(regr_r2(htg.value, oat.value)::numeric, 3) AS r_squared,
       regr_count(htg.value, oat.value) AS samples
FROM hvac.telemetry AS htg
JOIN hvac.telemetry AS oat
  ON oat.ts = htg.ts
 AND oat.point_id = 'SITE.OAT'
WHERE htg.point_id = 'AHU-1.HTG'
  AND htg.ts >= TIMESTAMP '2024-01-08'
  AND htg.ts < TIMESTAMP '2024-01-16'
  AND extract(isodow FROM htg.ts) < 6
  AND extract(hour FROM htg.ts) BETWEEN 7 AND 17;

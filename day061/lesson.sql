SET client_min_messages TO WARNING;

SELECT '1. Pivot: tall samples to one column per role' AS section;

SELECT t.ts,
       max(t.value) FILTER (WHERE p.kind = 'supply_air_temp') AS sat,
       max(t.value) FILTER (WHERE p.kind = 'supply_air_temp_sp') AS sp,
       max(t.value) FILTER (WHERE p.kind = 'fan_status') AS fan
FROM hvac.telemetry AS t
JOIN hvac.points AS p USING (point_id)
WHERE p.equipment_id = 'AHU-1'
  AND t.ts >= TIMESTAMP '2024-01-18 07:30'
  AND t.ts < TIMESTAMP '2024-01-18 08:30'
GROUP BY t.ts
ORDER BY t.ts;

SELECT '2. groupby, mean, and a filter on the group' AS section;

SELECT p.equipment_id, round(avg(t.value), 2) AS mean_f
FROM hvac.telemetry AS t
JOIN hvac.points AS p USING (point_id)
WHERE p.kind = 'zone_air_temp'
GROUP BY p.equipment_id
HAVING avg(t.value) > 73
ORDER BY mean_f DESC;

SELECT '3. shift(1) per equipment: the first row of each unit has no previous sample' AS section;

SELECT p.equipment_id, t.ts, t.value,
       lag(t.value) OVER (PARTITION BY p.equipment_id ORDER BY t.ts) AS previous
FROM hvac.telemetry AS t
JOIN hvac.points AS p USING (point_id)
WHERE p.kind = 'supply_air_temp'
  AND t.ts >= TIMESTAMP '2024-01-09 08:00'
  AND t.ts < TIMESTAMP '2024-01-09 08:30'
ORDER BY p.equipment_id, t.ts;

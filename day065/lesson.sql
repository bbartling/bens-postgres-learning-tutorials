SET client_min_messages TO WARNING;

SELECT 'Supply air away from setpoint, all air handlers, 21 days' AS section;

WITH wide AS (                                       -- one row per time, one column per role
    SELECT p.equipment_id, t.ts,
           max(t.value) FILTER (WHERE p.kind = 'supply_air_temp') AS sat,
           max(t.value) FILTER (WHERE p.kind = 'supply_air_temp_sp') AS sp,
           max(t.value) FILTER (WHERE p.kind = 'fan_status') AS fan
    FROM hvac.telemetry AS t
    JOIN hvac.points AS p USING (point_id)
    WHERE p.equipment_id LIKE 'AHU-%'
    GROUP BY p.equipment_id, t.ts
),
base AS (                                            -- the engineering: 1 fault, 0 fine, NULL unknown
    SELECT equipment_id, ts,
           CASE WHEN fan = 0 THEN 0
                WHEN sat IS NULL OR sp IS NULL OR fan IS NULL THEN NULL
                WHEN abs(sat - sp) > 3 THEN 1
                ELSE 0 END AS raw_fault
    FROM wide
),
held AS (                                            -- the time each row stands for
    SELECT *, extract(epoch FROM lead(ts) OVER (PARTITION BY equipment_id ORDER BY ts) - ts) / 3600 AS hours
    FROM base
),
lagged AS (
    SELECT *, CASE WHEN raw_fault = lag(raw_fault) OVER (PARTITION BY equipment_id ORDER BY ts) THEN 0 ELSE 1 END AS is_new
    FROM held
),
grp AS (
    SELECT *, sum(is_new) OVER (PARTITION BY equipment_id ORDER BY ts) AS streak FROM lagged
),
ranked AS (
    SELECT *, sum(hours) OVER (PARTITION BY equipment_id, streak ORDER BY ts) AS streak_hours FROM grp
)
SELECT equipment_id,
       round(coalesce(sum(hours) FILTER (WHERE raw_fault = 1 AND streak_hours >= 0.5), 0), 2) AS fault_hours,
       round(sum(hours) FILTER (WHERE raw_fault IS NOT NULL), 2) AS covered_hours
FROM ranked
GROUP BY equipment_id
ORDER BY equipment_id;

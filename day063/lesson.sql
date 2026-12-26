SET client_min_messages TO WARNING;

DROP TABLE IF EXISTS lab.zone, lab.setpoint;

-- A zone sensor every 15 minutes, and a setpoint that reported at 08:00 and 08:30 and then went silent.
CREATE TABLE lab.zone AS
SELECT ts, 74.0 AS zone_f
FROM generate_series(TIMESTAMP '2024-01-09 08:00', TIMESTAMP '2024-01-09 10:15', INTERVAL '15 minutes') AS ts;

CREATE TABLE lab.setpoint (ts timestamp, setpoint_f numeric);
INSERT INTO lab.setpoint VALUES ('2024-01-09 08:00', 70), ('2024-01-09 08:30', 71);

SELECT '1. For each row, the newest earlier setpoint, at most one hour old' AS section;

SELECT z.ts::time AS at, z.zone_f, s.setpoint_f, s.ts::time AS reported_at
FROM lab.zone AS z
LEFT JOIN LATERAL (
    SELECT ts, setpoint_f
    FROM lab.setpoint
    WHERE ts <= z.ts AND ts >= z.ts - INTERVAL '1 hour'
    ORDER BY ts DESC
    LIMIT 1
) AS s ON true
ORDER BY z.ts;

SELECT '2. The same answer with a running maximum of [time, value]' AS section;

WITH both_on_one_clock AS (
    SELECT ts, zone_f, setpoint_f, extract(epoch FROM ts)::float8 AS epoch
    FROM lab.zone FULL JOIN lab.setpoint USING (ts)
),
seen AS (
    SELECT ts, zone_f, epoch,
           max(CASE WHEN setpoint_f IS NOT NULL THEN ARRAY[epoch, setpoint_f::float8] END)
               OVER (ORDER BY ts ROWS UNBOUNDED PRECEDING) AS latest
    FROM both_on_one_clock
)
SELECT count(*) AS rows,
       count(*) FILTER (WHERE epoch - latest[1] <= 3600) AS setpoint_known,
       count(*) FILTER (WHERE epoch - latest[1] > 3600) AS setpoint_unknown
FROM seen
WHERE zone_f IS NOT NULL;

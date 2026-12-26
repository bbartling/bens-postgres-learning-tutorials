SET client_min_messages TO WARNING;

SELECT count(s.setpoint_f) AS known
FROM generate_series(TIMESTAMP '2024-01-09 08:00', TIMESTAMP '2024-01-09 10:15', INTERVAL '15 minutes') AS z(ts)
LEFT JOIN LATERAL (
    SELECT setpoint_f
    FROM (VALUES (TIMESTAMP '2024-01-09 08:00', 70), (TIMESTAMP '2024-01-09 08:30', 71)) AS sp(ts, setpoint_f)
    WHERE sp.ts <= z.ts AND sp.ts >= z.ts - INTERVAL '30 minutes'
    ORDER BY sp.ts DESC
    LIMIT 1
) AS s ON true;

SET client_min_messages TO WARNING;

CREATE SCHEMA IF NOT EXISTS lab;

DROP TABLE IF EXISTS lab.api_samples;

CREATE TABLE lab.api_samples (
    point_id TEXT NOT NULL,
    ts TIMESTAMP NOT NULL,
    value NUMERIC(8, 2) NOT NULL,
    PRIMARY KEY (point_id, ts)
);

INSERT INTO lab.api_samples (point_id, ts, value)
VALUES
    ('AHU-1.SAT', '2024-01-28 22:00:00', 69.40),
    ('AHU-1.SAT', '2024-01-28 22:15:00', 69.10),
    ('AHU-2.SAT', '2024-01-28 22:00:00', 68.80),
    ('AHU-2.FAN', '2024-01-28 22:00:00', 0),
    ('VAV-A3.ZT', '2024-01-28 22:00:00', 73.20),
    ('SITE.OAT', '2024-01-28 22:00:00', 27.50);

SELECT '1. Staged samples' AS section;

SELECT point_id, ts, value
FROM lab.api_samples
ORDER BY point_id, ts;

SELECT '2. A second insert of one row does not add a row' AS section;

INSERT INTO lab.api_samples (point_id, ts, value)
VALUES ('SITE.OAT', '2024-01-28 22:00:00', 27.50)
ON CONFLICT (point_id, ts) DO NOTHING;

SELECT count(*) AS rows_after_reload FROM lab.api_samples;

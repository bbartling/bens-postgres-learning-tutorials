SET client_min_messages TO WARNING;

SET lock_timeout = '2s';
DROP TABLE IF EXISTS lab.live_point;
CREATE TABLE lab.live_point AS SELECT point_id, unit FROM hvac.points;

SELECT '1. Three steps in one transaction, and the third is a mistake' AS section;

DO $$
BEGIN
    ALTER TABLE lab.live_point ADD COLUMN si_scale double precision NOT NULL DEFAULT 1;
    UPDATE lab.live_point SET si_scale = 5 / 9.0 WHERE unit = '°F';
    ALTER TABLE lab.live_point ADD CONSTRAINT scale_is_one CHECK (si_scale = 1);   -- wrong on purpose
EXCEPTION WHEN check_violation THEN
    NULL;   -- the block is undone as a whole
END $$;

SELECT count(*) AS columns_after_the_failure
FROM information_schema.columns
WHERE table_schema = 'lab' AND table_name = 'live_point';

SELECT '2. The right way: column, data, rule for new rows, then check the old ones' AS section;

BEGIN;
ALTER TABLE lab.live_point ADD COLUMN si_scale double precision NOT NULL DEFAULT 1;
UPDATE lab.live_point SET si_scale = 5 / 9.0 WHERE unit = '°F';
ALTER TABLE lab.live_point ADD CONSTRAINT scale_is_positive CHECK (si_scale > 0) NOT VALID;
COMMIT;

SELECT conname, convalidated FROM pg_constraint WHERE conname = 'scale_is_positive';

ALTER TABLE lab.live_point VALIDATE CONSTRAINT scale_is_positive;

SELECT conname, convalidated FROM pg_constraint WHERE conname = 'scale_is_positive';

SET client_min_messages TO WARNING;

SELECT '1. Superusers: the shorter this list, the better' AS section;

SELECT count(*) >= 1 AS at_least_one,
       count(*) FILTER (WHERE rolname LIKE 'fdd%' OR rolname LIKE '%app%') AS applications_that_are_superusers
FROM pg_roles
WHERE rolsuper;

SELECT '2. How new passwords are stored' AS section;

SELECT current_setting('password_encryption') AS method;

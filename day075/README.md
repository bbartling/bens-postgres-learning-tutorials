# Day 75 — Logins with just enough rights

**Module 16 of 16 · Looking after the database**  
**Time:** about 45 minutes

[Course home](../README.md) · [← Day 74](../day074/README.md) · [Day 76 →](../day076/README.md)

## Plain English

The first job of an administrator is deciding who may do what. In PostgreSQL a login, a group and an owner are all the same thing: a **role**.

A fault detection database needs three:

| Role | Who | May |
|---|---|---|
| owner | you, during an install or upgrade | create and change tables |
| application | the program that runs the rules | read samples, write results |
| reader | dashboards, reports, a curious engineer | read, nothing else |

Do not let the application log in as `postgres`. That is a superuser: it can read files on the server, drop the database, and skip every rule you set. If the application has a bug or its password leaks, the damage is as large as its rights.

Two details trip up everybody:

* A right on a table is useless without `USAGE` on its schema. Think of the schema as the locked room and the table as the cabinet inside.
* `GRANT ... ON ALL TABLES` means all tables **that exist today**. For tomorrow's tables you need `ALTER DEFAULT PRIVILEGES`.

`SET ROLE` lets you try a role without logging in again. Use it after every grant. A right you did not test is a right you do not know.

## SQL

The script is [`lesson.sql`](lesson.sql). Open it in pgAdmin's Query Tool on `hvac_learning`, or run `psql -d hvac_learning -f lesson.sql`.

```sql
SET client_min_messages TO WARNING;

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'course_reader') THEN DROP OWNED BY course_reader; DROP ROLE course_reader; END IF;
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'course_app') THEN DROP OWNED BY course_app; DROP ROLE course_app; END IF;
END $$;

-- NOLOGIN: practice roles. A real one has LOGIN PASSWORD '...', and the password never goes into a script.
CREATE ROLE course_reader NOLOGIN;
CREATE ROLE course_app NOLOGIN;

GRANT USAGE ON SCHEMA fdd TO course_reader, course_app;
GRANT SELECT ON ALL TABLES IN SCHEMA fdd TO course_reader, course_app;
GRANT INSERT, UPDATE ON fdd.rule_result TO course_app;
ALTER DEFAULT PRIVILEGES IN SCHEMA fdd GRANT SELECT ON TABLES TO course_reader;

SELECT '1. Who may do what' AS section;

SELECT r.role,
       has_table_privilege(r.role, 'fdd.sample', 'SELECT') AS read_samples,
       has_table_privilege(r.role, 'fdd.rule_result', 'INSERT') AS write_results,
       has_table_privilege(r.role, 'fdd.sample', 'DELETE') AS delete_samples,
       has_schema_privilege(r.role, 'hvac', 'USAGE') AS enter_hvac
FROM (VALUES ('course_app'), ('course_reader')) AS r(role)
ORDER BY r.role;

SELECT '2. Try it: read as the reader' AS section;

SET ROLE course_reader;
SELECT current_user AS i_am, count(*) AS points FROM fdd.point;

SELECT '3. Try it: delete as the reader' AS section;

DO $$
BEGIN
    DELETE FROM fdd.point;
    RAISE EXCEPTION 'the reader could delete';
EXCEPTION WHEN insufficient_privilege THEN
    NULL;   -- the answer we want
END $$;
SELECT count(*) AS points_still_there FROM fdd.point;
RESET ROLE;
```

## Expected results

From `lesson.sql`:

```text
section       
--------------------
 1. Who may do what
(1 row)

     role      | read_samples | write_results | delete_samples | enter_hvac 
---------------+--------------+---------------+----------------+------------
 course_app    | t            | t             | f              | f
 course_reader | t            | f             | f              | f
(2 rows)

            section            
-------------------------------
 2. Try it: read as the reader
(1 row)

     i_am      | points 
---------------+--------
 course_reader |     61
(1 row)

             section             
---------------------------------
 3. Try it: delete as the reader
(1 row)

 points_still_there 
--------------------
                 61
(1 row)

RESET
```

## In Open-FDD

Open-FDD's Timescale guide separates the same two roles: an installer that runs the schema files once, and a runtime role the application uses every hour. When a new release needs a new right, the error is `permission denied for table ...`. Read the table name in it, grant exactly that, and write it down.

## Exercise

A new table `fdd.course_new` is created tomorrow. Can the reader see it without another `GRANT`? Prove it: create the table, ask `has_table_privilege` for `SELECT`, and drop it. Return `reader_can_see` and `app_can_see`. Run the lesson first.

## Answer key

<details>
<summary>Answer key</summary>

The reader can, because of the default privileges. The application cannot. Default privileges belong to the role that ran `ALTER DEFAULT PRIVILEGES`: tables created by somebody else are not covered.

```sql
SET client_min_messages TO WARNING;

CREATE TABLE fdd.course_new (id int);

SELECT has_table_privilege('course_reader', 'fdd.course_new', 'SELECT') AS reader_can_see,
       has_table_privilege('course_app', 'fdd.course_new', 'SELECT') AS app_can_see;

DROP TABLE fdd.course_new;
ALTER DEFAULT PRIVILEGES IN SCHEMA fdd REVOKE SELECT ON TABLES FROM course_reader;
DROP OWNED BY course_reader, course_app;
DROP ROLE course_reader, course_app;
```

```text
reader_can_see | app_can_see 
----------------+-------------
 t              | f
(1 row)
```

</details>

[Course home](../README.md) · [← Day 74](../day074/README.md) · [Day 76 →](../day076/README.md)

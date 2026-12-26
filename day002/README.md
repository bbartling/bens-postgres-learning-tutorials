# Day 2 — Servers and databases

**Module 1 of 12 · Windows and pgAdmin**  
**Time:** about 40 minutes

[Course home](../README.md) · [← Day 1](../day001/README.md) · [Day 3 →](../day003/README.md)

## Plain English

A server is the running PostgreSQL program. A database is one workbook on that server. `postgres` is the maintenance database the installer creates. `hvac_learning` is the workbook for this course. Templates exist so PostgreSQL can stamp out a new database. You can ignore them.

Creating a database is a one-time act. You already did it in the setup guide, either with the Create Database dialog or with `CREATE DATABASE hvac_learning` while connected to `postgres`. You cannot create the database you are currently standing inside, and `CREATE DATABASE` refuses to run inside a transaction. The dialog is the calmer path.

Today's script does not create anything. It shows the two databases you care about, and the schemas waiting inside `hvac_learning`. A schema is a folder of tabs. Day 3 opens that folder.

## Step by step in pgAdmin

1. Open pgAdmin 4 and connect to the local server.
2. Right-click the database `hvac_learning` and choose **Query Tool**.
3. Paste the script below, or use **File, Open** on `lesson.sql` in this folder.
4. Press **F5**.
5. Read the result grids from top to bottom. A grid whose only column is `section` is a heading for the next grid.
6. Optional, only if `hvac_learning` does not exist yet: connect the Query Tool to the `postgres` database and run `CREATE DATABASE hvac_learning;` once. Then reconnect to `hvac_learning` before the script below.

## SQL

The script is [`lesson.sql`](lesson.sql). It is copied here so you can read it without leaving this page.

```sql
SET client_min_messages TO WARNING;

SELECT '1. Databases on this server' AS section;

SELECT datname AS database_name,
       pg_catalog.pg_get_userbyid(datdba) AS owner,
       pg_encoding_to_char(encoding) AS encoding
FROM pg_database
WHERE datname IN ('postgres', 'hvac_learning')
ORDER BY datname;

SELECT '2. Schemas in hvac_learning' AS section;

SELECT nspname AS schema_name
FROM pg_namespace
WHERE nspname IN ('public', 'hvac', 'lab', 'fdd', 'ts')
ORDER BY nspname;
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section           
-----------------------------
 1. Databases on this server
(1 row)

 database_name |  owner   | encoding 
---------------+----------+----------
 hvac_learning | postgres | UTF8
 postgres      | postgres | UTF8
(2 rows)

           section           
-----------------------------
 2. Schemas in hvac_learning
(1 row)

 schema_name 
-------------
 fdd
 hvac
 lab
 public
 ts
(5 rows)
```

## Exercise

Return only the encoding of `hvac_learning`. It should be `UTF8`, which is how the degree symbol in `°F` survives the trip from the CSV files into the database.

## Answer key

<details>
<summary>Answer key</summary>

One row. UTF8 is the encoding this course loads.

```sql
SET client_min_messages TO WARNING;

SELECT pg_encoding_to_char(encoding) AS encoding
FROM pg_database
WHERE datname = 'hvac_learning';
```

```text
encoding 
----------
 UTF8
(1 row)
```

</details>

[Course home](../README.md) · [← Day 1](../day001/README.md) · [Day 3 →](../day003/README.md)

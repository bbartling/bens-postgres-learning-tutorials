# SQL scripts

`schema.sql` drops and recreates the campus tables in the `hvac` schema, and creates empty `lab`, `fdd`, and `ts` schemas for the lessons. It tries to enable TimescaleDB and continues if the extension is not installed.

Load data with `python/load_postgres.py`, which runs this file and then copies `datasets/*.csv`.

Lesson scripts live next to each day: `day001/lesson.sql` and `day001/answer.sql`. They are written for the pgAdmin Query Tool. They do not use `psql` backslash commands.

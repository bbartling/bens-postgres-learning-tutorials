# Learning PostgreSQL in the modern era of smart buildings, IoT, and semantic data modeling

A 60-day hands-on course by Ben Bartling, Bens Software Solutions LLC. Ben has worked as an HVAC field and controls technician since 2008, and he created the open-source fault-detection project [Open-FDD](https://github.com/bbartling/open-fdd).

Each day is a folder, `day001` through `day060`, with a short explanation, pgAdmin steps, a script you can run, the output from a real run against this repository's sample campus, and one exercise. Plan on 30 to 60 minutes. Track yourself in [PROGRESS.md](PROGRESS.md).

## Standing on the shoulders of

This course can teach a path from a semantic model to a SQL report because other people already did the hard work of making those models usable on a job.

**Gabe Fierro** ([gtf.fyi](https://gtf.fyi)) has spent years bringing semantic models into practical smart-building data engineering. [Shifty](https://shifty.gtf.fyi) is how days 47 through 50 turn a SHACL shape or a SPARQL query into a table a technician can join. His write-up of the [OntoEnv and Shifty workflow for ASHRAE 223P models](https://gtf.fyi/posts/tools/ontoenv-shifty-223) is the reason those tools show up together in serious 223P work. His contributions to Brick and to 223P are a big part of why a supply-air sensor can have a name that more than one vendor shares. Thank you, Gabe. This course uses the tools. It is not one of his projects, and it does not speak for him.

**The Brick Schema community** ([brickschema.org](https://brickschema.org)) maintains the vocabulary this campus is written in. Class names in the Turtle file were checked against Brick 1.4.4.

**ASHRAE 223P** is the standards effort for semantic models of building systems. The public documentation is at [docs.open223.info](https://docs.open223.info/). The sketch in this repository uses the namespace `http://data.ashrae.org/standard223#`. It is a teaching drawing. It is not a validated 223P model, and ASHRAE has not reviewed this course.

The last five days are a miniature, database-native version of the idea behind [Open-FDD](https://github.com/bbartling/open-fdd): fault rules as SQL views over telemetry, joined to a mapping so the rule names a role ("supply air temperature") instead of a vendor trend name. Open-FDD is the full library, with many more rules, unit handling, and a way to run it on a real export. This course is a way to learn the PostgreSQL underneath that kind of tool. Finishing day 60 does not make this repository an Open-FDD release.

The people and projects named here have not endorsed this course. The section is a thank-you.

## Who it is for

HVAC and building-automation people who already live in Excel. A worksheet tab is a table. A column is a column. `VLOOKUP` and `XLOOKUP` on a shared ID column are what SQL calls a `JOIN`. If you can filter a trend export and write a formula, you can do this. You do not need a computer-science degree, and you do not need to have written SQL before.

The lessons use pgAdmin 4 on Windows first. The same SQL runs in `psql`. A Docker Compose file is in [windows-setup](windows-setup/README.md) if you would rather not use the Windows installer.

## How to start

1. Install PostgreSQL and pgAdmin, create the database `hvac_learning`, and load the sample campus. The steps are in [windows-setup](windows-setup/README.md).
2. For days 36 through 50, install the Python libraries in [python/requirements.txt](python/requirements.txt).
3. Open [Day 1](day001/README.md) and run `lesson.sql`.
4. Check the box in [PROGRESS.md](PROGRESS.md) when the exercise is done.

The teaching login, unless you change it, is host `localhost`, port `5432`, database `hvac_learning`, user `postgres`, password `postgres`. Override it with `PGHOST`, `PGPORT`, `PGDATABASE`, `PGUSER`, and `PGPASSWORD`. That password is for a laptop. Do not use it on a shared server.

Days 51 through 55 need the TimescaleDB extension. The capstone does not. If the extension is missing, those five days stop with a message and the rest of the course still runs.

## The sixty days

| Days | Module | Start here |
|---|---|---|
| 1–5 | Windows and pgAdmin: install, servers, databases, schemas, a query you can read next month | [Day 1](day001/README.md) |
| 6–10 | Basic SQL: columns, filters, sort, blanks, insert, update, delete | [Day 6](day006/README.md) |
| 11–15 | Relational databases: primary keys, foreign keys, normalization, joins | [Day 11](day011/README.md) |
| 16–20 | Engineering statistics: mean, median, standard deviation, percentiles, a straight-line fit | [Day 16](day016/README.md) |
| 21–25 | Time series: timestamps, rolling averages, the previous sample, gaps | [Day 21](day021/README.md) |
| 26–30 | Database programming: views, materialized views, common table expressions, functions, procedures | [Day 26](day026/README.md) |
| 31–35 | Performance: indexes, query plans, partitioning | [Day 31](day031/README.md) |
| 36–40 | Python: psycopg, pandas, CSV, JSON, an API-shaped payload | [Day 36](day036/README.md) |
| 41–45 | Semantic models: RDF, Turtle, Brick, ASHRAE 223P, SPARQL, SHACL | [Day 41](day041/README.md) |
| 46–50 | From a graph to a table: a mapping you can join, then Shifty | [Day 46](day046/README.md) |
| 51–55 | TimescaleDB: hypertables, continuous aggregates, compression, retention | [Day 51](day051/README.md) |
| 56–60 | A small fault report for the sample campus | [Day 56](day056/README.md) |

## What you are building toward

Day 46 is the turn. A two-air-handler Turtle file, a SPARQL query, a table called `ahu_mapping`, and then:

```sql
SELECT m.ahu, avg(t.value)
FROM ahu_mapping AS m
JOIN telemetry AS t ON m.sensor = t.point_id
GROUP BY m.ahu;
```

After that, a report does not need the vendor's point name anywhere except in the mapping. Days 56 through 60 turn the same idea into views: supply air out of range, heating and cooling at once, a stuck outside-air damper, a zone sensor that never moves, and a missing stretch of samples. The report is in [capstone](capstone/README.md).

## The sample campus

Everything in `datasets/` and `semantic-models/` is synthetic. The site is called Example Campus. It has Building A, Building B, three air handlers, ten VAV boxes, one chiller, one boiler, and a weather station. Temperatures are degrees Fahrenheit. The history is 15-minute samples from 8 January 2024 through 28 January 2024, with a few faults and one gap planted on purpose. There is no real building, client, or city in the files.

Regenerate the CSVs and the Turtle file with `python/generate_campus.py`. Load PostgreSQL with `python/load_postgres.py`. The schema is `sql/schema.sql`.

## What was run

The expected-result grids were captured on PostgreSQL 16.16 with TimescaleDB 2.32.3, and on Python with the pins in `python/requirements.txt`, including `pyshifty` 0.7.0. Shifty's result database is experimental and SQLite-based. Days 47 through 50 follow the behavior of that installed version. A `version()` string or an `EXPLAIN` cost can differ on another build. Row values for this campus should match.

The Docker Compose file was not started for those runs. It is there so a Windows machine with Docker Desktop can reach the same PostgreSQL and Timescale versions.

## Layout

| Path | What it is |
|---|---|
| [windows-setup](windows-setup/README.md) | PostgreSQL and pgAdmin on Windows, plus Docker Compose |
| [datasets](datasets/README.md) | Synthetic CSVs and a small API payload |
| [sql](sql/README.md) | Schema for the campus tables |
| [python](python/README.md) | Generator, loader, and connection helper |
| [semantic-models](semantic-models/README.md) | Brick model, SHACL shapes, SPARQL, 223P sketch |
| [shifty-labs](shifty-labs/README.md) | Small graphs for days 46 through 50 |
| [capstone](capstone/README.md) | The fault-report script from day 60 |
| [PROGRESS.md](PROGRESS.md) | A checkbox for each day |

## License

[MIT](LICENSE). Copyright (c) 2026 Ben Bartling, Bens Software Solutions LLC.

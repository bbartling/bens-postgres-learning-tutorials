# Learning PostgreSQL for smart buildings and fault detection

**New here? Read [Start here](START_HERE.md) first: tables, fault detection, RDF and SHACL in ten minutes.**

An 84-day hands-on course by Ben Bartling, Bens Software Solutions LLC. Ben has worked as an HVAC field and controls technician since 2008, and he created the open-source fault-detection project [Open-FDD](https://github.com/bbartling/open-fdd).

Each day is a folder, `day001` through `day084`, with a short explanation, a script you can run, the output from a real run against this repository's sample campus, and one exercise. Plan on 30 to 60 minutes. Track yourself in [PROGRESS.md](PROGRESS.md).

## What you can do at the end

* Read and write a fault rule in SQL, and check it against pandas.
* Explain what a table, a role, RDF and a SHACL shape are, and how they fit together.
* Install Open-FDD's own tables, run its shipped rules, and read the results.
* Look after the database: logins, locks, disk, slow queries, backups that really restore, upgrades.

## Fast track for HVAC people who know pandas

You do not need all 84 days. These 34 lessons, about 26 hours, take you from "I know the HVAC side" to running an Open-FDD database.

| Step | Lessons | You learn |
|---|---|---|
| 1. Tables | [Start here](START_HERE.md), then [4](day004/README.md), [11](day011/README.md), [12](day012/README.md), [14](day014/README.md), [15](day015/README.md) | tables, keys, joins |
| 2. Your pandas, in SQL | [61](day061/README.md), [62](day062/README.md), [63](day063/README.md), [64](day064/README.md), [65](day065/README.md) | pivot, unknown values, carry, streaks, one whole rule |
| 3. Inside Open-FDD | [66](day066/README.md), [67](day067/README.md), [68](day068/README.md), [69](day069/README.md) | the real tables, units, a real rule, its results |
| 4. RDF and SHACL | [41](day041/README.md), [44](day044/README.md), [45](day045/README.md), then [70](day070/README.md), [71](day071/README.md), [72](day072/README.md), [73](day073/README.md), [74](day074/README.md) | from a sentence to a table to a verdict |
| 5. Speed | [31](day031/README.md), [32](day032/README.md) | indexes and query plans |
| 6. Administrator | [75](day075/README.md) to [84](day084/README.md) | rights, locks, disk, VACUUM, backups, settings, safety |

Keep two pages open while you work: the [pandas to SQL phrasebook](day061/README.md) and the [runbook](runbook/README.md).

## Standing on the shoulders of

This course can teach a path from a semantic model to a SQL report because other people already did the hard work of making those models usable on a job.

**Gabe Fierro** ([gtf.fyi](https://gtf.fyi)) has spent years bringing semantic models into practical smart-building data engineering. [Shifty](https://shifty.gtf.fyi) is how days 47 through 50 turn a SHACL shape or a SPARQL query into a table a technician can join. His write-up of the [OntoEnv and Shifty workflow for ASHRAE 223P models](https://gtf.fyi/posts/tools/ontoenv-shifty-223) is the reason those tools show up together in serious 223P work. His contributions to Brick and to 223P are a big part of why a supply-air sensor can have a name that more than one vendor shares. Thank you, Gabe. This course uses the tools. It is not one of his projects, and it does not speak for him.

**The Brick Schema community** ([brickschema.org](https://brickschema.org)) maintains the vocabulary this campus is written in. Class names in the Turtle file were checked against Brick 1.4.4.

**ASHRAE 223P** is the standards effort for semantic models of building systems. The public documentation is at [docs.open223.info](https://docs.open223.info/). The sketch in this repository uses the namespace `http://data.ashrae.org/standard223#`. It is a teaching drawing. It is not a validated 223P model, and ASHRAE has not reviewed this course.

Days 56 to 60 are a miniature, database-native version of the idea behind [Open-FDD](https://github.com/bbartling/open-fdd): fault rules as SQL views over telemetry, joined to a mapping so the rule names a role ("supply air temperature") instead of a vendor trend name. Open-FDD is the full library, with many more rules, unit handling, and a way to run it on a real export. This course is a way to learn the PostgreSQL underneath that kind of tool. From day 66 on, the miniature is over: the course installs the tables of the published `open-fdd` package and runs its shipped rules. This repository is still a course, not an Open-FDD release.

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

Days 66 through 74 install Open-FDD's tables next to the campus: run `python python/setup_openfdd.py` once.

Days 51 through 55 need the TimescaleDB extension. The capstone does not. If the extension is missing, those five days stop with a message and the rest of the course still runs.

## All 84 days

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
| 61–65 | Pandas to SQL for fault detection: phrasebook, unknown values, carry, streaks, one whole rule | [Day 61](day061/README.md) |
| 66–69 | Inside Open-FDD's database: its tables, units and time, a real rule, its results | [Day 66](day066/README.md) |
| 70–74 | From RDF and SHACL to tables: what they are, shapes as table definitions, the binding tables, a verdict | [Day 70](day070/README.md) |
| 75–84 | Looking after the database: rights, locks, disk, VACUUM, slow queries, backups, settings, changes, safety, the weekly check | [Day 75](day075/README.md) |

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

The expected-result grids of days 1 to 60 were captured on PostgreSQL 16.16 with TimescaleDB 2.32.3, and on Python with the pins in `python/requirements.txt`, including `pyshifty` 0.7.0. Shifty's result database is experimental and SQLite-based. Days 47 through 50 follow the behavior of that installed version. A `version()` string or an `EXPLAIN` cost can differ on another build. Row values for this campus should match.

Days 61 to 84 were captured in the Docker image of [windows-setup](windows-setup/README.md) (PostgreSQL 16, TimescaleDB 2.32.3) with `open-fdd` 4.7.1, which ships rules 5.2.1. All 84 days run on every push: `python tools/run_course.py --check` runs every script and compares the output with the pages.

Open-FDD 5.2.2 is in preparation. It moves the "carry for one hour" step (Day 63) and the "unknown is not a pass" step (Day 62) into shared code before and inside every rule. The lessons say where a number will change.

## Layout

| Path | What it is |
|---|---|
| [windows-setup](windows-setup/README.md) | PostgreSQL and pgAdmin on Windows, plus Docker Compose |
| [datasets](datasets/README.md) | Synthetic CSVs and a small API payload |
| [sql](sql/README.md) | Schema for the campus tables |
| [python](python/README.md) | Generator, loader, and connection helper |
| [semantic-models](semantic-models/README.md) | Brick model, SHACL shapes, SPARQL, 223P sketch |
| [shifty-labs](shifty-labs/README.md) | Small graphs for days 46 through 50 |
| [START_HERE.md](START_HERE.md) | Five ideas: the whole map on one page |
| [runbook](runbook/README.md) | Weekly check, monthly check, and what to do when something breaks |
| [capstone](capstone/README.md) | The fault-report script from day 60 |
| [PROGRESS.md](PROGRESS.md) | A checkbox for each day |

## License

[MIT](LICENSE). Copyright (c) 2026 Ben Bartling, Bens Software Solutions LLC.

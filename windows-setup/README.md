# Windows setup, and a Docker alternative

Do this once before Day 1. The rest of the course assumes a local database named `hvac_learning`, user `postgres`, port `5432`.

The password in the Docker file is `postgres` because this is a laptop exercise. Pick your own password on a Windows install, and use that password when the lesson scripts ask. Do not reuse it anywhere else.

Days 1 through 50 need PostgreSQL and pgAdmin. Days 36 through 50 also need Python. Days 51 through 55 need the TimescaleDB extension. Days 56 through 60 are ordinary SQL again. Days 61 through 84 use both SQL and Python, and Day 80 needs `pg_dump` and `pg_restore` from the Command Line Tools. If you skip Timescale, read days 51 through 55 as a tour and continue with the capstone.

## Install PostgreSQL and pgAdmin on Windows

1. Open [the PostgreSQL Windows download page](https://www.postgresql.org/download/windows/) and run the installer published there (the EnterpriseDB installer). This course was checked on PostgreSQL 16. PostgreSQL 16 or 17 is fine.
2. When the installer asks which components to include, leave **PostgreSQL Server**, **pgAdmin 4**, and **Command Line Tools** selected. Command Line Tools gives you `psql`, which the Python loader uses. You can skip Stack Builder.
3. Use the default port **5432**.
4. Set a password for the database superuser `postgres`. Write it down. This is the database password, not your Windows login.
5. Leave the locale on the default.
6. Finish the installer. It may offer Stack Builder. Close it.

The program folder is usually `C:\Program Files\PostgreSQL\16\`. The `16` is the version. Yours may say `17`. Nothing in this course uses a path under your user profile.

## Open pgAdmin and register the server

1. Start **pgAdmin 4** from the Start menu.
2. The first time, pgAdmin asks for a **master password**. That password only unlocks pgAdmin's saved passwords on this PC. It is not the database password from the installer.
3. In the left-hand browser, open **Servers**. The installer usually adds **PostgreSQL 16**. If it asks for a password, use the `postgres` password from the installer.
4. If no server is listed: right-click **Servers**, choose **Register**, then **Server**.
   - General tab, Name: `local`
   - Connection tab, Host: `localhost`, Port: `5432`, Maintenance database: `postgres`, Username: `postgres`
   - Save the password if you are the only person on this PC.

## Create the course database

1. Right-click **Databases** and choose **Create**, then **Database**.
2. Database name: `hvac_learning`
3. Owner: `postgres`
4. Save.

You can do the same thing from the Query Tool while you are connected to the `postgres` database (not to `hvac_learning` yet):

```sql
CREATE DATABASE hvac_learning;
```

`CREATE DATABASE` cannot run inside a transaction, and it cannot run while you are already connected to the database you are creating. pgAdmin's Create dialog is the safer button.

## Open the Query Tool

You will do this every day.

1. In the browser, click database **hvac_learning**.
2. Right-click it and choose **Query Tool**. The menu item is also under **Tools**.
3. Paste a script into the editor.
4. Press **F5**, or the play button (Execute).
5. Read the **Data Output** panel under the editor. Each `SELECT` gets its own result grid.
6. Messages, including errors, show in the **Messages** tab. Read the first line of the error before you change the query.

Save scripts with **File, Save** if you want a copy. The course also keeps each day's script at `dayNNN/lesson.sql`.

## Install Python

Days 36 through 50, and the data loader, need Python 3.11 or newer.

1. Install Python from [python.org](https://www.python.org/downloads/windows/).
2. On the first installer screen, check **Add python.exe to PATH**.
3. Open a new Command Prompt or PowerShell, `cd` to this repository, and run:

```bat
py -m venv .venv
.venv\Scripts\activate
py -m pip install -r python\requirements.txt
```

PowerShell users who have not enabled scripts can run `.venv\Scripts\python.exe` without `activate`.

## Load the sample campus

The CSVs in `datasets/` are already generated. You do not have to regenerate them.

From the repository folder, Command Prompt:

```bat
set PGPASSWORD=postgres
set PGUSER=postgres
set PGDATABASE=hvac_learning
py python\load_postgres.py
```

Use your real `postgres` password in `PGPASSWORD` if you did not choose `postgres`.

The loader runs `sql/schema.sql`, then copies the CSVs. When it finishes it prints counts: 2 buildings, 16 equipment rows, 61 points, and about 123,000 telemetry rows.

If `psql` is not on PATH, open `sql/schema.sql` in the Query Tool on `hvac_learning`, press F5, then run:

```bat
py python\load_postgres.py --data-only
```

To regenerate the CSVs and the Turtle model from the Python description:

```bat
py python\generate_campus.py
py python\load_postgres.py
```

## Optional: psql

`psql` is the terminal client. The course uses pgAdmin so you can see grids. The same SQL works in `psql`.

```bat
"C:\Program Files\PostgreSQL\16\bin\psql.exe" -h localhost -U postgres -d hvac_learning
```

Change `16` if your version folder is different. Inside `psql`, `\dt hvac.*` lists the campus tables and `\q` quits.

## Optional: Docker, instead of the Windows installer

If you already use Docker Desktop, you can run the database from `windows-setup/docker-compose.yml`. The image is TimescaleDB 2.32.3 on PostgreSQL 16. The lesson grids in this repository were captured on PostgreSQL 16.16 with the TimescaleDB 2.32.3 extension installed on the machine. Days 61 to 84 were captured with this image, and the automatic test on GitHub runs all lessons on it. You still use pgAdmin on Windows and point it at `localhost` port `5432`.

```bat
cd windows-setup
docker compose up -d
```

Then set `PGPASSWORD=postgres` and run the loader as above. The Compose file creates the empty database `hvac_learning` for you.

Stop it with `docker compose down`. The volume `hvac_pgdata` keeps the data. `docker compose down -v` deletes that volume.

Create the Timescale extension once if the loader did not (the loader's schema script tries):

```sql
CREATE EXTENSION IF NOT EXISTS timescaledb;
```

## What "done" looks like

In pgAdmin, connected to `hvac_learning`, this returns one row with your version string and the database name:

```sql
SELECT version(), current_database();
```

And this returns `2`:

```sql
SELECT count(*) FROM hvac.buildings;
```

Then open [Day 1](../day001/README.md).

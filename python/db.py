"""Connection helper for the lesson scripts.

Defaults match the local teaching database from windows-setup/. Override with
the usual libpq environment variables if your password or port is different.

    PGHOST, PGPORT, PGDATABASE, PGUSER, PGPASSWORD
"""

from __future__ import annotations

import os
from urllib.parse import quote_plus

import psycopg


def settings() -> dict[str, str]:
    return {
        "host": os.environ.get("PGHOST", "localhost"),
        "port": os.environ.get("PGPORT", "5432"),
        "dbname": os.environ.get("PGDATABASE", "hvac_learning"),
        "user": os.environ.get("PGUSER", "postgres"),
        "password": os.environ.get("PGPASSWORD", "postgres"),
    }


def connect():
    cfg = settings()
    return psycopg.connect(
        host=cfg["host"],
        port=cfg["port"],
        dbname=cfg["dbname"],
        user=cfg["user"],
        password=cfg["password"],
    )


def engine():
    """SQLAlchemy engine. pandas wants this more than a raw psycopg connection."""
    from sqlalchemy import create_engine

    cfg = settings()
    user = quote_plus(cfg["user"])
    password = quote_plus(cfg["password"])
    url = f"postgresql+psycopg://{user}:{password}@{cfg['host']}:{cfg['port']}/{cfg['dbname']}"
    return create_engine(url)

"""Lesson script. Run from anywhere. The path below finds the repository root."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

import json
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import threading
import urllib.request

from db import connect
from text_table import print_table

PORT = 8765


class Handler(BaseHTTPRequestHandler):
    payload = b""

    def do_GET(self):
        body = Handler.payload
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, fmt, *args):
        return


def main() -> None:
    Handler.payload = (ROOT / "datasets" / "api_sample.json").read_bytes()
    server = ThreadingHTTPServer(("127.0.0.1", PORT), Handler)
    thread = threading.Thread(target=server.serve_forever, daemon=True)
    thread.start()
    try:
        with urllib.request.urlopen(f"http://127.0.0.1:{PORT}/history", timeout=5) as response:
            payload = json.load(response)
    finally:
        server.shutdown()
        server.server_close()

    samples = payload["samples"]
    print(f"source {payload['source']}")
    print(f"fetched {len(samples)}")
    with connect() as conn:
        with conn.cursor() as cur:
            cur.execute("CREATE SCHEMA IF NOT EXISTS lab")
            cur.execute("DROP TABLE IF EXISTS lab.api_samples")
            cur.execute(
                """
                CREATE TABLE lab.api_samples (
                    point_id TEXT NOT NULL,
                    ts TIMESTAMP NOT NULL,
                    value NUMERIC(8, 2) NOT NULL,
                    PRIMARY KEY (point_id, ts)
                )
                """
            )
            for sample in samples:
                cur.execute(
                    """
                    INSERT INTO lab.api_samples (point_id, ts, value)
                    VALUES (%s, %s, %s)
                    ON CONFLICT (point_id, ts) DO UPDATE SET value = EXCLUDED.value
                    """,
                    (sample["point_id"], sample["ts"], sample["value"]),
                )
            # A second load must not double the rows.
            for sample in samples:
                cur.execute(
                    """
                    INSERT INTO lab.api_samples (point_id, ts, value)
                    VALUES (%s, %s, %s)
                    ON CONFLICT (point_id, ts) DO NOTHING
                    """,
                    (sample["point_id"], sample["ts"], sample["value"]),
                )
            cur.execute(
                """
                SELECT point_id, ts::text, value
                FROM lab.api_samples
                ORDER BY point_id, ts
                """
            )
            print_table(["point_id", "ts", "value"], cur.fetchall())
        conn.commit()


if __name__ == "__main__":
    main()

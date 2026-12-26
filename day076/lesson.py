"""Day 76. One connection forgets to commit. A second one waits. Find the first one and free the second."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

import threading
import time

from db import connect


def main() -> None:
    with connect() as admin:
        admin.autocommit = True
        admin.execute("DROP TABLE IF EXISTS lab.setting")
        admin.execute("CREATE TABLE lab.setting (name text PRIMARY KEY, value numeric)")
        admin.execute("INSERT INTO lab.setting VALUES ('band', 3)")

        forgetful, waiting = connect(), connect()
        forgetful.execute("UPDATE lab.setting SET value = 5 WHERE name = 'band'")    # and no commit

        def second_writer() -> None:
            waiting.execute("UPDATE lab.setting SET value = 4 WHERE name = 'band'")
            waiting.commit()

        thread = threading.Thread(target=second_writer)
        thread.start()
        look = """SELECT a.wait_event_type, b.pid, b.state
                  FROM pg_stat_activity AS a
                  CROSS JOIN LATERAL unnest(pg_blocking_pids(a.pid)) AS p(pid)
                  JOIN pg_stat_activity AS b ON b.pid = p.pid
                  WHERE a.pid = %s"""
        row = None
        while row is None:
            time.sleep(0.1)
            row = admin.execute(look, (waiting.info.backend_pid,)).fetchone()
        print("the second writer waits for a:", row[0])
        print("the one in the way is:", row[2])
        print("it is the forgetful one:", row[1] == forgetful.info.backend_pid)

        print("a reader is not blocked, and sees:", admin.execute("SELECT value FROM lab.setting").fetchone()[0])

        admin.execute("SELECT pg_terminate_backend(%s)", (row[1],))
        thread.join()
        print("after ending it, the value is:", admin.execute("SELECT value FROM lab.setting").fetchone()[0])
        waiting.close()


if __name__ == "__main__":
    main()

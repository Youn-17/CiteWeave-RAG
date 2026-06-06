from __future__ import annotations

from pathlib import Path

import psycopg


def connect(database_url: str) -> psycopg.Connection:
    return psycopg.connect(database_url)


def execute_sql_file(database_url: str, sql_path: Path) -> None:
    sql = sql_path.read_text(encoding="utf-8")
    with connect(database_url) as conn:
        with conn.cursor() as cur:
            cur.execute(sql)
        conn.commit()


def package_root() -> Path:
    return Path(__file__).resolve().parents[2]


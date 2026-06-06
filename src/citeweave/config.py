from __future__ import annotations

import os
from dataclasses import dataclass


@dataclass(frozen=True)
class Settings:
    database_url: str
    embedding_provider: str = "zhipu"
    embedding_model: str = "embedding-3"
    embedding_dimensions: int = 2048

    @classmethod
    def from_env(cls) -> "Settings":
        database_url = os.environ.get("CITEWEAVE_DATABASE_URL", "").strip()
        if not database_url:
            raise SystemExit(
                "CITEWEAVE_DATABASE_URL is not set. Copy .env.example or export a PostgreSQL URL."
            )
        return cls(
            database_url=database_url,
            embedding_provider=os.environ.get("CITEWEAVE_EMBEDDING_PROVIDER", "zhipu"),
            embedding_model=os.environ.get("CITEWEAVE_EMBEDDING_MODEL", "embedding-3"),
            embedding_dimensions=int(os.environ.get("CITEWEAVE_EMBEDDING_DIMENSIONS", "2048")),
        )


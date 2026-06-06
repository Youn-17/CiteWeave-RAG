from __future__ import annotations

import argparse
import json
import re
import uuid
from datetime import datetime
from pathlib import Path
from typing import Any

from .config import Settings
from .models import LLMReviewOutput, LLMReviewTask


NAMESPACE = uuid.uuid5(uuid.NAMESPACE_URL, "https://github.com/your-org/CiteWeave-RAG")
PROMPT_VERSION = "citeweave_claim_review_v1"
SYSTEM_INSTRUCTION = (
    "Review citation-grounded claim cards for an academic RAG system. Use only the "
    "provided citation context and existing claim. Do not invent source content."
)


def stable_uuid(*parts: str) -> str:
    return str(uuid.uuid5(NAMESPACE, "::".join(str(part) for part in parts)))


def clean_text(text: str | None, max_len: int = 1500) -> str:
    value = re.sub(r"\s+", " ", text or "").strip()
    if len(value) <= max_len:
        return value
    return value[: max_len - 1].rsplit(" ", 1)[0] + "..."


def init_db(args: argparse.Namespace) -> int:
    from .db import execute_sql_file, package_root

    settings = Settings.from_env()
    root = package_root()
    for rel in ["sql/001_core_schema.sql", "sql/002_views.sql"]:
        execute_sql_file(settings.database_url, root / rel)
        print(f"applied: {rel}")
    return 0


def candidate_rows(database_url: str, limit: int, direction: str | None) -> list[dict[str, Any]]:
    from psycopg.rows import dict_row

    from .db import connect

    clauses = ["true"]
    params: dict[str, Any] = {"limit": limit}
    if direction:
        clauses.append("direction = %(direction)s")
        params["direction"] = direction
    sql = f"""
SELECT
  claim_id::text,
  document_id::text,
  chunk_id::text,
  citation_id::text,
  title,
  year,
  field,
  topic,
  direction,
  page_number,
  mention_text,
  sentence_text,
  context_before,
  context_after,
  claim_type,
  stance,
  cited_author_text,
  claim_text,
  evidence_text,
  confidence,
  requires_human_review,
  best_provenance_level,
  best_provider,
  best_match_confidence,
  provenance_status,
  llm_review_priority
FROM citeweave.v_claim_cards_llm_candidates
WHERE {' AND '.join(clauses)}
ORDER BY llm_review_priority DESC, confidence ASC NULLS LAST, title, claim_id
LIMIT %(limit)s;
"""
    with connect(database_url) as conn:
        with conn.cursor(row_factory=dict_row) as cur:
            cur.execute(sql, params)
            return list(cur.fetchall())


def make_task(run_id: str, row: dict[str, Any]) -> dict[str, Any]:
    return {
        "task_id": stable_uuid(run_id, row["claim_id"]),
        "run_id": run_id,
        "prompt_version": PROMPT_VERSION,
        "system_instruction": SYSTEM_INSTRUCTION,
        "input": {
            "claim_id": row["claim_id"],
            "document": {
                "document_id": row["document_id"],
                "title": row.get("title"),
                "year": row.get("year"),
                "field": row.get("field"),
                "topic": row.get("topic"),
                "direction": row.get("direction"),
            },
            "location": {
                "chunk_id": row.get("chunk_id"),
                "citation_id": row.get("citation_id"),
                "page_number": row.get("page_number"),
                "mention_text": row.get("mention_text"),
            },
            "citation_context": {
                "before": clean_text(row.get("context_before"), 700),
                "sentence": clean_text(row.get("sentence_text"), 1200),
                "after": clean_text(row.get("context_after"), 700),
            },
            "current_claim_card": {
                "claim_text": clean_text(row.get("claim_text"), 900),
                "claim_type": row.get("claim_type"),
                "stance": row.get("stance"),
                "cited_author_text": row.get("cited_author_text"),
                "evidence_text": clean_text(row.get("evidence_text"), 900),
                "confidence": float(row["confidence"]) if row.get("confidence") is not None else None,
                "requires_human_review": row.get("requires_human_review"),
            },
            "provenance": {
                "best_provenance_level": row.get("best_provenance_level"),
                "best_provider": row.get("best_provider"),
                "best_match_confidence": float(row["best_match_confidence"])
                if row.get("best_match_confidence") is not None
                else None,
                "status": row.get("provenance_status"),
            },
        },
        "output_schema": LLMReviewOutput.model_json_schema(),
    }


def export_llm_batch(args: argparse.Namespace) -> int:
    settings = Settings.from_env()
    output = Path(args.output)
    output.parent.mkdir(parents=True, exist_ok=True)
    stamp = datetime.now().strftime("%Y%m%d_%H%M%S")
    run_id = stable_uuid("run", args.run_name or output.stem, stamp)
    rows = candidate_rows(settings.database_url, args.limit, args.direction)
    with output.open("w", encoding="utf-8") as f:
        for row in rows:
            f.write(json.dumps(make_task(run_id, row), ensure_ascii=False) + "\n")
    print(f"run_id: {run_id}")
    print(f"jsonl: {output}")
    print(f"tasks: {len(rows)}")
    return 0


def validate_jsonl(args: argparse.Namespace) -> int:
    path = Path(args.path)
    count = 0
    for lineno, line in enumerate(path.read_text(encoding="utf-8").splitlines(), start=1):
        if not line.strip():
            continue
        data = json.loads(line)
        if args.kind == "task":
            LLMReviewTask.model_validate(data)
        else:
            LLMReviewOutput.model_validate(data.get("output", data))
        count += 1
    print(f"valid_{args.kind}_rows: {count}")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(prog="citeweave")
    sub = parser.add_subparsers(dest="command", required=True)

    p_init = sub.add_parser("init-db", help="Apply CiteWeave SQL schema and views.")
    p_init.set_defaults(func=init_db)

    p_export = sub.add_parser("export-llm-batch", help="Export claim cards for LLM review.")
    p_export.add_argument("--output", default="exports/llm_claim_review/batch.jsonl")
    p_export.add_argument("--limit", type=int, default=50)
    p_export.add_argument("--direction")
    p_export.add_argument("--run-name")
    p_export.set_defaults(func=export_llm_batch)

    p_validate = sub.add_parser("validate-jsonl", help="Validate task or review JSONL.")
    p_validate.add_argument("path")
    p_validate.add_argument("--kind", choices=["task", "review"], default="task")
    p_validate.set_defaults(func=validate_jsonl)

    args = parser.parse_args()
    return args.func(args)


if __name__ == "__main__":
    raise SystemExit(main())

#!/usr/bin/env python3
from __future__ import annotations

import json
import time
from pathlib import Path
from urllib.request import Request, urlopen


ROOT = Path(__file__).resolve().parents[1]
MANIFEST = ROOT / "manifest.jsonl"
PDF_DIR = ROOT / "pdfs"


def iter_manifest() -> list[dict]:
    rows = []
    for line in MANIFEST.read_text(encoding="utf-8").splitlines():
        if line.strip():
            rows.append(json.loads(line))
    return rows


def download(url: str, path: Path) -> None:
    req = Request(url, headers={"User-Agent": "CiteWeave-RAG example downloader"})
    with urlopen(req, timeout=60) as resp:
        path.write_bytes(resp.read())


def main() -> int:
    PDF_DIR.mkdir(parents=True, exist_ok=True)
    for row in iter_manifest():
        out = PDF_DIR / f"{row['paper_id']}.pdf"
        if out.exists() and out.stat().st_size > 0:
            print(f"exists: {out}")
            continue
        print(f"downloading: {row['paper_id']} -> {out}")
        download(row["pdf_url"], out)
        time.sleep(1)
    print("done")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())


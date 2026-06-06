# CiteWeave RAG

Citation-grounded academic RAG for literature reviews and discussion writing.

CiteWeave RAG is an open-source template for building a local research knowledge base that connects retrieved passages, citation mentions, claim cards, external provenance checks, lightweight knowledge graph signals, and LLM-assisted review. It is designed for researchers who want to write literature reviews and discussion sections with traceable evidence rather than ungrounded model memory.

> Chinese documentation: [README.zh-CN.md](README.zh-CN.md)

![CiteWeave RAG architecture](docs/assets/citeweave-architecture.svg)

## Why This Project Exists

General RAG systems retrieve text and pass it to an LLM. Academic writing needs stricter controls:

- Which paper does this claim come from?
- Is the claim the paper's own argument, or a secondary citation?
- Which page or citation sentence supports it?
- Has the cited source been externally verified?
- Did the LLM overstate, merge, or misattribute the claim?

CiteWeave models those questions as first-class database objects.

## Core Ideas

```text
PDF / Zotero / corpus metadata
  -> chunks and citation contexts
  -> embeddings and hybrid retrieval
  -> claim cards
  -> external citation provenance
  -> LLM claim review
  -> knowledge graph signals
  -> evidence packs for Codex / Claude / other writing agents
```

The project is influenced by:

- Lewis et al. (2020), which framed RAG as a combination of parametric generation and non-parametric memory for knowledge-intensive NLP.
- RAG survey work that organizes RAG by architectures, training strategies, applications, foundations, enhancements, and evaluation.
- RAG-Anything and multimodal RAG work, especially the idea that real academic documents contain text, tables, equations, figures, and layout structures.
- GraphRAG / LightRAG / KAG-style systems that combine vector retrieval with structured graph signals.
- Self-RAG and agentic RAG ideas, especially explicit critique, self-checking, and verification loops.

See [docs/references.md](docs/references.md) for links and citations.

![Citation provenance ladder](docs/assets/provenance-ladder.svg)

## Features

- PostgreSQL schema for academic RAG objects.
- Citation-grounded `claim_cards`.
- Provenance model for secondary citation verification.
- LLM review layer that does not overwrite raw extracted claims.
- JSONL export format for Codex, Claude Code, or other LLM agents.
- Evidence-first architecture for literature review and discussion writing.
- Synthetic examples that do not expose private PDFs, API keys, or copyrighted paper text.

## What Is Not Included

This public template intentionally excludes:

- Private PDFs.
- Zotero SQLite databases.
- API keys.
- Full proprietary embeddings.
- Copyrighted paper text.
- User-specific absolute paths.

The `examples/` directory contains synthetic records and one mock 2048-dimensional vector example for interface testing only.

For real public papers, see `examples/real_papers/`. It contains a manifest and download script rather than committed PDFs by default. This avoids redistributing publisher/arXiv PDFs without confirming each paper's license.

## Installation

```bash
git clone https://github.com/your-org/CiteWeave-RAG.git
cd CiteWeave-RAG
python -m venv .venv
source .venv/bin/activate
python -m pip install -e ".[dev]"
cp .env.example .env
```

Set:

```bash
export CITEWEAVE_DATABASE_URL="postgresql://postgres:postgres@localhost:5432/citeweave_rag"
```

Initialize the database:

```bash
citeweave init-db
```

## LLM Review Batch

After you ingest documents, chunks, citation mentions, and claim cards, export a review batch:

```bash
citeweave export-llm-batch \
  --direction "Generative AI and ChatGPT in Education" \
  --limit 50 \
  --output exports/llm_claim_review/chatgpt_review.jsonl
```

Validate a task batch:

```bash
citeweave validate-jsonl exports/llm_claim_review/chatgpt_review.jsonl --kind task
```

The JSONL task asks an LLM to choose:

```text
keep | revise | split | merge | discard | needs_human_review
```

The model must return structured JSON and can only quote from the provided citation context.

![Codex and Claude writing loop](docs/assets/writing-loop.svg)

## Suggested Workflow

1. Ingest metadata from Zotero, a BibTeX file, a folder manifest, or another catalog.
2. Parse PDFs with a layout-aware parser such as MinerU, Docling, GROBID, or PyMuPDF.
3. Build chunks and citation contexts.
4. Embed chunks with your chosen embedding provider.
5. Extract claim cards from citation contexts.
6. Verify important secondary citations with OpenAlex, Crossref, Semantic Scholar, Tavily, Unpaywall, or publisher pages.
7. Export high-priority claim cards for Codex / Claude review.
8. Generate an evidence pack for literature review or discussion writing.
9. Audit every cited sentence before using it in a manuscript.

## Repository Layout

```text
src/citeweave/       Python CLI and data models
sql/                 PostgreSQL schema and views
docs/                Architecture and references
examples/            Synthetic sample data
.github/workflows/   CI smoke test
```

## Safety and Research Integrity

CiteWeave treats LLM output as an auditable review layer, not as ground truth.

Before a claim enters a manuscript, it should have:

- `claim_id`
- `document_id`
- `citation_id` or direct chunk evidence
- page number when available
- evidence quote
- provenance status
- human acceptance when the claim is secondary, weak, or LLM-revised

## License

Apache-2.0.

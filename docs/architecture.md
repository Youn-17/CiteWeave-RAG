# Architecture

CiteWeave RAG is designed around a strict separation between evidence storage, retrieval, LLM-assisted interpretation, and manuscript writing.

## 1. Design Principles

### Evidence Before Generation

The database is the source of truth. The LLM is a reviewer, synthesizer, and writing assistant, not a hidden knowledge store.

### Citation Context as the Atomic Unit

Academic claims are often attached to inline citations. CiteWeave therefore treats `citation_mentions` and surrounding context as a first-class layer between raw chunks and final claim cards.

### Secondary Citation Awareness

Many literature reviews cite a paper that itself cites another work. CiteWeave separates:

- primary evidence: claims grounded in the current paper;
- secondary citation: claims attributed to cited authors inside the current paper;
- externally verified secondary citation: claims whose cited work has been checked through metadata, abstract, or full text.

### LLM Output Is Non-Destructive

LLM reviews are written to `llm_claim_reviews`. They do not overwrite `claim_cards` unless a later human-approved promotion step is added.

## 2. Data Layers

```text
documents
  -> chunks
  -> citation_mentions
  -> claim_cards
  -> external_evidence_sources
  -> llm_claim_reviews
```

### `documents`

Bibliographic metadata: title, year, venue, DOI, abstract, field, topic, direction.

### `chunks`

Text blocks from PDF parsing. In a production system these should include layout metadata, page ranges, section headings, table/figure labels, and parser provenance.

### `citation_mentions`

Inline citation sentence plus local context. This is the bridge from PDF parsing to citation-grounded claim extraction.

### `claim_cards`

Structured, queryable academic claims:

- claim text;
- claim type;
- cited author text;
- evidence text;
- confidence;
- stance and review flags in metadata.

### `external_evidence_sources`

Records external checks against OpenAlex, Crossref, Tavily, Semantic Scholar, Unpaywall, publisher pages, or institutional databases.

### `llm_claim_reviews`

Stores Codex / Claude / LLM review results:

- keep;
- revise;
- split;
- merge;
- discard;
- needs human review.

## 3. Retrieval Strategy

CiteWeave is retrieval-agnostic. A mature deployment can combine:

- dense vector retrieval;
- keyword / trigram search;
- metadata filters by field, topic, direction, year, venue;
- graph signals over theories, populations, methods, outcomes;
- reranking;
- provenance-aware filtering.

The key difference from a generic RAG demo is that retrieval should return evidence packages, not only plain text passages.

## 4. LLM Review Contract

The exported JSONL task gives the model:

- document metadata;
- citation location;
- sentence/context;
- current claim card;
- provenance status;
- strict output schema.

The model must not infer from outside memory. If the context is insufficient, it should mark the row as `needs_human_review`.

## 5. Writing Workflow

```text
research question
  -> evidence pack
  -> paragraph draft
  -> claim-to-reference alignment audit
  -> provenance repair queue
  -> manuscript insertion
```

Every manuscript sentence that makes a substantive claim should be traceable to a `claim_id`, retrieved evidence, and provenance state.

## 6. How CiteWeave Differs

Generic RAG:

```text
query -> chunks -> LLM answer
```

CiteWeave:

```text
query -> scoped evidence pack -> claim cards -> provenance -> LLM review -> auditable writing
```

This makes it slower than a minimal chatbot, but much more suitable for literature reviews, dissertation writing, systematic reviews, and discussion sections.


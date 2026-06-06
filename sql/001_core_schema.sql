CREATE SCHEMA IF NOT EXISTS citeweave;

CREATE EXTENSION IF NOT EXISTS pg_trgm;

CREATE TABLE IF NOT EXISTS citeweave.documents (
    document_id uuid PRIMARY KEY,
    source_key text NOT NULL,
    external_id text NOT NULL,
    title text,
    year text,
    publication_title text,
    doi text,
    url text,
    abstract text,
    language text,
    field text,
    topic text,
    direction text,
    metadata jsonb NOT NULL DEFAULT '{}'::jsonb,
    created_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (source_key, external_id)
);

CREATE TABLE IF NOT EXISTS citeweave.chunks (
    chunk_id uuid PRIMARY KEY,
    document_id uuid NOT NULL REFERENCES citeweave.documents(document_id) ON DELETE CASCADE,
    chunk_type text NOT NULL,
    section_title text,
    page_start integer,
    page_end integer,
    ordinal integer NOT NULL,
    text text NOT NULL,
    citation_keys jsonb NOT NULL DEFAULT '[]'::jsonb,
    metadata jsonb NOT NULL DEFAULT '{}'::jsonb
);

CREATE TABLE IF NOT EXISTS citeweave.citation_mentions (
    citation_id uuid PRIMARY KEY,
    chunk_id uuid NOT NULL REFERENCES citeweave.chunks(chunk_id) ON DELETE CASCADE,
    document_id uuid NOT NULL REFERENCES citeweave.documents(document_id) ON DELETE CASCADE,
    mention_text text NOT NULL,
    normalized_key text,
    sentence_text text,
    context_before text,
    context_after text,
    page_number integer,
    metadata jsonb NOT NULL DEFAULT '{}'::jsonb
);

CREATE TABLE IF NOT EXISTS citeweave.claim_cards (
    claim_id uuid PRIMARY KEY,
    document_id uuid NOT NULL REFERENCES citeweave.documents(document_id) ON DELETE CASCADE,
    chunk_id uuid REFERENCES citeweave.chunks(chunk_id) ON DELETE SET NULL,
    citation_id uuid REFERENCES citeweave.citation_mentions(citation_id) ON DELETE SET NULL,
    claim_text text NOT NULL,
    claim_type text,
    cited_author_text text,
    evidence_text text,
    confidence numeric(4,3),
    metadata jsonb NOT NULL DEFAULT '{}'::jsonb,
    created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS citeweave.embeddings (
    embedding_id uuid PRIMARY KEY,
    chunk_id uuid NOT NULL REFERENCES citeweave.chunks(chunk_id) ON DELETE CASCADE,
    provider text NOT NULL,
    model text NOT NULL,
    dimensions integer NOT NULL,
    vector_json jsonb,
    vector_path text,
    created_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (chunk_id, provider, model)
);

CREATE TABLE IF NOT EXISTS citeweave.external_evidence_sources (
    source_id uuid PRIMARY KEY,
    claim_id uuid NOT NULL REFERENCES citeweave.claim_cards(claim_id) ON DELETE CASCADE,
    provider text NOT NULL,
    query_text text NOT NULL,
    matched_title text,
    matched_authors jsonb NOT NULL DEFAULT '[]'::jsonb,
    matched_year text,
    doi text,
    url text,
    abstract text,
    fulltext_url text,
    fulltext_available boolean NOT NULL DEFAULT false,
    provenance_level text NOT NULL,
    match_confidence numeric(4,3),
    raw_response_path text,
    metadata jsonb NOT NULL DEFAULT '{}'::jsonb,
    checked_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS citeweave.llm_extraction_runs (
    run_id uuid PRIMARY KEY,
    run_name text NOT NULL,
    llm_provider text NOT NULL,
    llm_model text NOT NULL,
    prompt_version text NOT NULL,
    scope jsonb NOT NULL DEFAULT '{}'::jsonb,
    status text NOT NULL DEFAULT 'prepared',
    input_path text,
    output_path text,
    notes text,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS citeweave.llm_claim_reviews (
    review_id uuid PRIMARY KEY,
    run_id uuid REFERENCES citeweave.llm_extraction_runs(run_id) ON DELETE SET NULL,
    claim_id uuid REFERENCES citeweave.claim_cards(claim_id) ON DELETE CASCADE,
    document_id uuid NOT NULL REFERENCES citeweave.documents(document_id) ON DELETE CASCADE,
    chunk_id uuid REFERENCES citeweave.chunks(chunk_id) ON DELETE SET NULL,
    citation_id uuid REFERENCES citeweave.citation_mentions(citation_id) ON DELETE SET NULL,
    action text NOT NULL,
    revised_claim_text text,
    revised_claim_type text,
    revised_stance text,
    cited_author_text text,
    cited_years jsonb NOT NULL DEFAULT '[]'::jsonb,
    evidence_quote text,
    evidence_page integer,
    reasoning text,
    confidence numeric(4,3),
    needs_human_review boolean NOT NULL DEFAULT true,
    quality_flags jsonb NOT NULL DEFAULT '[]'::jsonb,
    metadata jsonb NOT NULL DEFAULT '{}'::jsonb,
    created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_cw_documents_field_topic_direction
    ON citeweave.documents(field, topic, direction);

CREATE INDEX IF NOT EXISTS idx_cw_documents_title_trgm
    ON citeweave.documents USING gin (title gin_trgm_ops);

CREATE INDEX IF NOT EXISTS idx_cw_chunks_document
    ON citeweave.chunks(document_id);

CREATE INDEX IF NOT EXISTS idx_cw_chunks_text_trgm
    ON citeweave.chunks USING gin (text gin_trgm_ops);

CREATE INDEX IF NOT EXISTS idx_cw_citation_mentions_document
    ON citeweave.citation_mentions(document_id);

CREATE INDEX IF NOT EXISTS idx_cw_claim_cards_document
    ON citeweave.claim_cards(document_id);

CREATE INDEX IF NOT EXISTS idx_cw_claim_cards_citation
    ON citeweave.claim_cards(citation_id);

CREATE INDEX IF NOT EXISTS idx_cw_claim_cards_type
    ON citeweave.claim_cards(claim_type);

CREATE INDEX IF NOT EXISTS idx_cw_external_evidence_claim
    ON citeweave.external_evidence_sources(claim_id);

CREATE INDEX IF NOT EXISTS idx_cw_llm_claim_reviews_claim
    ON citeweave.llm_claim_reviews(claim_id);


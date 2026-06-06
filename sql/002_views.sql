CREATE OR REPLACE VIEW citeweave.v_claim_cards_enriched AS
SELECT
    cc.claim_id,
    cc.document_id,
    d.title,
    d.year,
    d.publication_title,
    d.field,
    d.topic,
    d.direction,
    cc.chunk_id,
    cc.citation_id,
    cm.mention_text,
    cm.normalized_key,
    cm.page_number,
    cm.sentence_text,
    cm.context_before,
    cm.context_after,
    cc.cited_author_text,
    cc.claim_type,
    cc.claim_text,
    cc.evidence_text,
    cc.confidence,
    cc.metadata->>'stance' AS stance,
    cc.metadata->'cited_years' AS cited_years,
    COALESCE((cc.metadata->>'requires_human_review')::boolean, true) AS requires_human_review,
    cc.metadata
FROM citeweave.claim_cards cc
JOIN citeweave.documents d ON d.document_id = cc.document_id
LEFT JOIN citeweave.citation_mentions cm ON cm.citation_id = cc.citation_id;

CREATE OR REPLACE VIEW citeweave.v_citation_provenance_status AS
WITH ranked_sources AS (
    SELECT
        ees.*,
        row_number() OVER (
            PARTITION BY ees.claim_id
            ORDER BY
                CASE ees.provenance_level
                    WHEN 'secondary_citation_verified_fulltext' THEN 4
                    WHEN 'secondary_citation_verified_abstract' THEN 3
                    WHEN 'secondary_citation_metadata_match' THEN 2
                    ELSE 1
                END DESC,
                ees.match_confidence DESC NULLS LAST,
                ees.checked_at DESC
        ) AS rn
    FROM citeweave.external_evidence_sources ees
)
SELECT
    cc.claim_id,
    cc.document_id,
    COALESCE(rs.provenance_level, 'secondary_citation_unverified') AS best_provenance_level,
    rs.provider AS best_provider,
    rs.matched_title AS best_matched_title,
    rs.doi AS best_doi,
    rs.url AS best_url,
    rs.fulltext_available AS best_fulltext_available,
    rs.match_confidence AS best_match_confidence,
    rs.source_id AS best_source_id,
    count(ees.source_id) AS source_count,
    max(ees.checked_at) AS last_checked_at,
    CASE
        WHEN rs.source_id IS NULL THEN 'external_verification_needed'
        WHEN rs.provenance_level IN ('secondary_citation_verified_abstract', 'secondary_citation_verified_fulltext') THEN 'verified'
        ELSE 'metadata_match_needs_review'
    END AS status
FROM citeweave.claim_cards cc
LEFT JOIN ranked_sources rs ON rs.claim_id = cc.claim_id AND rs.rn = 1
LEFT JOIN citeweave.external_evidence_sources ees ON ees.claim_id = cc.claim_id
GROUP BY
    cc.claim_id,
    cc.document_id,
    rs.source_id,
    rs.provider,
    rs.matched_title,
    rs.doi,
    rs.url,
    rs.fulltext_available,
    rs.match_confidence,
    rs.provenance_level;

CREATE OR REPLACE VIEW citeweave.v_claim_cards_llm_candidates AS
SELECT
    c.*,
    COALESCE(cps.best_provenance_level, 'secondary_citation_unverified') AS best_provenance_level,
    cps.best_provider,
    cps.best_match_confidence,
    cps.status AS provenance_status,
    CASE WHEN c.requires_human_review THEN 40 ELSE 0 END
    + CASE WHEN c.confidence < 0.70 THEN 20 ELSE 0 END
    + CASE WHEN c.cited_author_text IS NOT NULL
             AND COALESCE(cps.best_provenance_level, 'secondary_citation_unverified') IN
                 ('secondary_citation_unverified', 'secondary_citation_metadata_match')
           THEN 20 ELSE 0 END
    + CASE WHEN length(c.claim_text) < 80 OR length(c.claim_text) > 700 THEN 10 ELSE 0 END
    + CASE WHEN c.claim_type IN ('background', 'definition') THEN 5 ELSE 0 END
    AS llm_review_priority
FROM citeweave.v_claim_cards_enriched c
LEFT JOIN citeweave.v_citation_provenance_status cps ON cps.claim_id = c.claim_id;

CREATE OR REPLACE VIEW citeweave.v_claim_cards_with_llm_review AS
WITH latest_review AS (
    SELECT
        r.*,
        row_number() OVER (
            PARTITION BY COALESCE(r.claim_id, r.review_id)
            ORDER BY r.created_at DESC, r.review_id
        ) AS rn
    FROM citeweave.llm_claim_reviews r
)
SELECT
    c.*,
    lr.review_id AS latest_llm_review_id,
    lr.run_id AS latest_llm_run_id,
    lr.action AS latest_llm_action,
    lr.revised_claim_text,
    lr.revised_claim_type,
    lr.revised_stance,
    lr.evidence_quote AS llm_evidence_quote,
    lr.reasoning AS llm_reasoning,
    lr.confidence AS llm_confidence,
    lr.needs_human_review AS llm_needs_human_review,
    lr.quality_flags AS llm_quality_flags,
    lr.created_at AS llm_reviewed_at
FROM citeweave.v_claim_cards_llm_candidates c
LEFT JOIN latest_review lr ON lr.claim_id = c.claim_id AND lr.rn = 1;


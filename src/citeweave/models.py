from __future__ import annotations

from typing import Literal

from pydantic import BaseModel, Field


ClaimAction = Literal["keep", "revise", "split", "merge", "discard", "needs_human_review"]


class LLMReviewOutput(BaseModel):
    action: ClaimAction
    revised_claim_text: str | None = None
    revised_claim_type: str | None = None
    revised_stance: str | None = None
    cited_author_text: str | None = None
    cited_years: list[str] = Field(default_factory=list)
    evidence_quote: str | None = None
    evidence_page: int | None = None
    reasoning: str
    confidence: float = Field(ge=0, le=1)
    needs_human_review: bool = True
    quality_flags: list[str] = Field(default_factory=list)


class LLMReviewTask(BaseModel):
    task_id: str
    run_id: str
    prompt_version: str
    system_instruction: str
    input: dict
    output_schema: dict


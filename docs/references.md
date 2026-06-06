# References and Design Influences

CiteWeave RAG is not a fork of the projects below. It is an academic-writing-oriented template influenced by their ideas.

## Foundational RAG

Lewis, P., Perez, E., Piktus, A., Petroni, F., Karpukhin, V., Goyal, N., Kuttler, H., Lewis, M., Yih, W., Rocktaschel, T., Riedel, S., & Kiela, D. (2020). *Retrieval-Augmented Generation for Knowledge-Intensive NLP Tasks*. NeurIPS 2020. arXiv:2005.11401.  
https://arxiv.org/abs/2005.11401

Design influence: separates model memory from explicit non-parametric memory and emphasizes provenance and knowledge updating as important problems.

## RAG Surveys and Taxonomies

Fan, W., Ding, Y., Ning, L., Wang, S., Li, H., Yin, D., Chua, T.-S., & Li, Q. (2024). *A Survey on RAG Meeting LLMs: Towards Retrieval-Augmented Large Language Models*. arXiv:2405.06211.  
https://arxiv.org/abs/2405.06211

Design influence: frames RA-LLMs through architecture, training strategies, and applications.

Zhao, P., Zhang, H., Yu, Q., Wang, Z., Geng, Y., Fu, F., Yang, L., Zhang, W., & Cui, B. (2024). *Retrieval-Augmented Generation for AI-Generated Content: A Survey*. arXiv:2402.19473.  
https://arxiv.org/abs/2402.19473  
Repository: https://github.com/hymie122/RAG-Survey

Design influence: provides a taxonomy for RAG foundations, enhancements, and applications.

HuggingAGI. *AwesomeRAGPapers*.  
https://github.com/HuggingAGI/AwesomeRAGPapers

Design influence: tracks RAG trends including GraphRAG, Self-RAG, LightRAG, KAG, HybridRAG, and Agentic RAG.

## Multimodal and Document-Centric RAG

Guo, Z., et al. (2025). *RAG-Anything: All-in-One RAG Framework*. arXiv:2510.12323.  
https://arxiv.org/abs/2510.12323  
Repository: https://github.com/HKUDS/RAG-Anything

Design influence: real documents contain heterogeneous content such as text, images, tables, equations, and charts; academic RAG should preserve structural and multimodal cues.

## Graph and Structured Retrieval

Microsoft GraphRAG.  
https://github.com/microsoft/graphrag

Design influence: graph structure and community-level summaries can complement chunk-level vector retrieval.

LightRAG.  
https://github.com/HKUDS/LightRAG

Design influence: lightweight graph-enhanced retrieval can improve efficiency and context integration.

OpenSPG KAG.  
https://github.com/OpenSPG/KAG

Design influence: professional-domain RAG benefits from combining knowledge graph structure with retrieval and generation.

## Self-Checking and Agentic Retrieval

Asai, A., et al. *Self-RAG: Learning to Retrieve, Generate, and Critique through Self-Reflection*.  
https://openreview.net/forum?id=hSyW5go0v8

Design influence: generation should include critique and reflection, not only retrieval.

Agentic RAG survey and related papers listed in AwesomeRAGPapers.  
https://github.com/HuggingAGI/AwesomeRAGPapers

Design influence: writing workflows benefit from planning, tool use, verification, and iterative repair.

## CiteWeave's Position

CiteWeave focuses on a narrower but stricter problem:

```text
academic literature -> citation-grounded claim cards -> provenance-aware writing
```

Its main contribution as a template is not another general RAG framework, but a research-writing control layer for:

- distinguishing primary and secondary evidence;
- exporting claim cards to Codex / Claude for structured review;
- keeping LLM revisions non-destructive;
- making literature review paragraphs auditable.


# 参考文献与设计来源

CiteWeave RAG 不是下面项目的 fork，而是一个面向学术写作的开源模板，吸收了它们的思想。

## RAG 基础

Lewis, P., Perez, E., Piktus, A., Petroni, F., Karpukhin, V., Goyal, N., Kuttler, H., Lewis, M., Yih, W., Rocktaschel, T., Riedel, S., & Kiela, D. (2020). *Retrieval-Augmented Generation for Knowledge-Intensive NLP Tasks*. NeurIPS 2020. arXiv:2005.11401.  
https://arxiv.org/abs/2005.11401

设计启发：把语言模型内部参数知识与外部非参数记忆结合起来，并把 provenance 和知识更新作为关键问题。

## RAG 综述与分类

Fan, W., Ding, Y., Ning, L., Wang, S., Li, H., Yin, D., Chua, T.-S., & Li, Q. (2024). *A Survey on RAG Meeting LLMs: Towards Retrieval-Augmented Large Language Models*. arXiv:2405.06211.  
https://arxiv.org/abs/2405.06211

设计启发：从架构、训练策略和应用三个视角理解 RA-LLMs。

Zhao, P., Zhang, H., Yu, Q., Wang, Z., Geng, Y., Fu, F., Yang, L., Zhang, W., & Cui, B. (2024). *Retrieval-Augmented Generation for AI-Generated Content: A Survey*. arXiv:2402.19473.  
https://arxiv.org/abs/2402.19473  
项目： https://github.com/hymie122/RAG-Survey

设计启发：把 RAG 组织为 foundations、enhancements 和 applications。

HuggingAGI. *AwesomeRAGPapers*.  
https://github.com/HuggingAGI/AwesomeRAGPapers

设计启发：跟踪 GraphRAG、Self-RAG、LightRAG、KAG、HybridRAG 和 Agentic RAG 等方向。

## 多模态与文档中心 RAG

Guo, Z., et al. (2025). *RAG-Anything: All-in-One RAG Framework*. arXiv:2510.12323.  
https://arxiv.org/abs/2510.12323  
项目： https://github.com/HKUDS/RAG-Anything

设计启发：真实学术文档不是纯文本，还包含表格、公式、图片、图表、版面结构和跨模态线索。

## 图结构与结构化检索

Microsoft GraphRAG.  
https://github.com/microsoft/graphrag

设计启发：图结构和社区级摘要可以补充 chunk 级向量检索。

LightRAG.  
https://github.com/HKUDS/LightRAG

设计启发：轻量图增强检索可以提升效率与上下文整合。

OpenSPG KAG.  
https://github.com/OpenSPG/KAG

设计启发：专业领域 RAG 需要结合知识图谱结构、检索和生成。

## 自检与 Agentic Retrieval

Asai, A., et al. *Self-RAG: Learning to Retrieve, Generate, and Critique through Self-Reflection*.  
https://openreview.net/forum?id=hSyW5go0v8

设计启发：生成过程应该包含批判、反思和自我检查，而不是只有检索。

AwesomeRAGPapers 中列出的 Agentic RAG 相关论文。  
https://github.com/HuggingAGI/AwesomeRAGPapers

设计启发：写作工作流需要规划、工具调用、外部验证和迭代修复。

## CiteWeave 的定位

CiteWeave 聚焦一个更窄但更严格的问题：

```text
学术文献 -> citation-grounded claim cards -> provenance-aware writing
```

它作为模板的主要价值，不是再做一个泛用 RAG 框架，而是提供研究写作控制层：

- 区分一手证据和二手引用；
- 把 claim cards 导出给 Codex / Claude 做结构化审核；
- 让 LLM 修订保持非破坏性；
- 让文献综述段落可以被审计。


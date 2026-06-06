# 架构说明

CiteWeave RAG 的核心思想是：证据存储、检索、LLM 辅助解释和论文写作必须分层。

## 1. 设计原则

### 先证据，后生成

数据库是事实来源。LLM 是审核者、综合者和写作助手，不是隐藏知识库。

### 以 citation context 为原子单元

学术观点经常绑定在正文引用附近。因此 CiteWeave 把 `citation_mentions` 和前后文作为 raw chunks 与 claim cards 之间的核心层。

### 区分一手证据和二手引用

很多综述会引用一篇论文，而这篇论文又引用了其他文献。CiteWeave 区分：

- 一手证据：当前论文自己的论点或发现；
- 二手引用：当前论文转述其他作者的观点；
- 已外部补证的二手引用：已经通过元数据、摘要或全文核对过被引文献。

### LLM 输出非破坏性

LLM 审核结果写入 `llm_claim_reviews`，不会直接覆盖 `claim_cards`。如果后续要提升为正式 claim，需要再加人工确认的 promotion 步骤。

## 2. 数据层

```text
documents
  -> chunks
  -> citation_mentions
  -> claim_cards
  -> external_evidence_sources
  -> llm_claim_reviews
```

### `documents`

文献元数据：题名、年份、期刊、DOI、摘要、领域、主题、方向。

### `chunks`

PDF 解析后的文本块。正式系统中应包含版面信息、页码范围、章节标题、表格/图片标签和 parser provenance。

### `citation_mentions`

正文引用句及其前后文。它是从 PDF 解析走向引用定位观点抽取的桥梁。

### `claim_cards`

可检索的结构化观点：

- 观点文本；
- 观点类型；
- 被引作者；
- 证据文本；
- 置信度；
- stance 和人工复核标记。

### `external_evidence_sources`

记录 OpenAlex、Crossref、Tavily、Semantic Scholar、Unpaywall、出版商页面或学校数据库的外部补证结果。

### `llm_claim_reviews`

记录 Codex / Claude / LLM 的审核结果：

- keep；
- revise；
- split；
- merge；
- discard；
- needs human review。

## 3. 检索策略

CiteWeave 不绑定单一检索算法。成熟部署可以结合：

- dense vector retrieval；
- keyword / trigram search；
- 领域、主题、方向、年份、期刊过滤；
- theory、population、method、outcome 等知识图谱信号；
- reranking；
- provenance-aware filtering。

它和普通 RAG demo 的区别是：检索结果应该是 evidence package，而不是纯文本片段。

## 4. LLM 审核契约

导出的 JSONL 会给模型：

- 文献元数据；
- 引用位置；
- 引用句和前后文；
- 当前 claim card；
- provenance 状态；
- 严格输出 schema。

模型不能根据外部记忆补内容。如果上下文不足，应返回 `needs_human_review`。

## 5. 写作流程

```text
研究问题
  -> evidence pack
  -> 段落草稿
  -> claim-to-reference alignment audit
  -> provenance repair queue
  -> 写入论文正文
```

论文中每个实质性断言，都应该能追溯到 `claim_id`、检索证据和 provenance 状态。

## 6. 与普通 RAG 的区别

普通 RAG：

```text
query -> chunks -> LLM answer
```

CiteWeave：

```text
query -> scoped evidence pack -> claim cards -> provenance -> LLM review -> auditable writing
```

它会比最小聊天机器人更慢，但更适合文献综述、博士论文、系统综述和讨论章节。


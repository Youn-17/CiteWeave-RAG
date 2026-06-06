# CiteWeave RAG

面向文献综述和讨论写作的“引用可追溯”学术 RAG。

CiteWeave RAG 是一个开源模板，用来构建本地研究知识库：它把文献片段、正文引用、观点卡片、外部引用补证、轻量知识图谱和 LLM 辅助审核连接起来。目标不是让模型凭记忆写综述，而是让 Codex、Claude Code 或其他写作智能体基于可追溯证据写作。

英文文档见：[README.md](README.md)

![CiteWeave RAG 架构](docs/assets/citeweave-architecture.svg)

## 为什么需要这个项目

普通 RAG 通常只是“检索文本 -> 塞给 LLM”。但学术写作需要更严格的问题：

- 这个观点来自哪篇论文？
- 是这篇论文自己的论点，还是它转述其他文献的二手引用？
- 支撑它的是哪一页、哪一句 citation context？
- 被引用的原始文献是否已经外部补证？
- LLM 有没有夸大、误归因、合并多个观点？

CiteWeave 把这些问题设计成数据库对象和审核流程。

## 核心流程

```text
PDF / Zotero / 文献元数据
  -> chunks 与 citation contexts
  -> embedding 与混合检索
  -> claim cards
  -> 外部 citation provenance
  -> LLM claim review
  -> 知识图谱信号
  -> 给 Codex / Claude / 写作 agent 的 evidence pack
```

## 设计来源

本项目吸收了以下方向的思想：

- Lewis 等人 2020 年提出的 RAG：把参数化语言模型和非参数化外部记忆结合起来，服务知识密集型任务。
- RAG survey：从架构、训练策略、应用、基础方法、增强方法和评估等角度梳理 RAG。
- RAG-Anything 和多模态 RAG：学术 PDF 不只有文本，还有表格、公式、图片、图注和版面结构。
- GraphRAG、LightRAG、KAG 等图增强思路：向量检索之外，还需要实体、关系和主题结构。
- Self-RAG 与 Agentic RAG：写作系统应该有自我检查、批判和外部验证循环。

参考文献与项目链接见：[docs/references.zh-CN.md](docs/references.zh-CN.md)。

![引用证据分级](docs/assets/provenance-ladder.svg)

## 功能

- 学术 RAG PostgreSQL schema。
- 基于 citation context 的 `claim_cards`。
- 二手引用 provenance 表。
- 不覆盖原始 claim 的 LLM 审核层。
- 可交给 Codex / Claude Code 的 JSONL 审核批次。
- 面向综述和讨论写作的 evidence-first 架构。
- 脱敏合成示例，不包含私有 PDF、API key 或版权论文原文。

## 不包含什么

公开仓库不会包含：

- 私有 PDF。
- Zotero SQLite 数据库。
- API key。
- 完整私有向量库。
- 版权论文全文。
- 用户本机绝对路径。

`examples/` 目录只放合成样例和一个 mock 2048 维向量，用于接口测试。

真实公开论文示例见 `examples/real_papers/`。默认提供 manifest 和下载脚本，而不是直接提交 PDF；这样可以避免在未确认每篇论文再分发许可前，把出版社或 arXiv PDF 直接放进公开仓库。

## 安装

```bash
git clone https://github.com/your-org/CiteWeave-RAG.git
cd CiteWeave-RAG
python -m venv .venv
source .venv/bin/activate
python -m pip install -e ".[dev]"
cp .env.example .env
```

配置数据库：

```bash
export CITEWEAVE_DATABASE_URL="postgresql://postgres:postgres@localhost:5432/citeweave_rag"
```

初始化数据库：

```bash
citeweave init-db
```

## 导出 LLM 审核批次

当你已经导入文献、chunks、citation mentions 和 claim cards 后：

```bash
citeweave export-llm-batch \
  --direction "生成式 AI 与 ChatGPT 教育应用" \
  --limit 50 \
  --output exports/llm_claim_review/chatgpt_review.jsonl
```

验证 JSONL：

```bash
citeweave validate-jsonl exports/llm_claim_review/chatgpt_review.jsonl --kind task
```

LLM 需要判断：

```text
keep | revise | split | merge | discard | needs_human_review
```

LLM 只能使用给定 citation context，不允许编造原文内容。

![Codex 与 Claude 写作闭环](docs/assets/writing-loop.svg)

## 推荐工作流

1. 从 Zotero、BibTeX、文件夹 manifest 或其他目录导入文献元数据。
2. 用 MinerU、Docling、GROBID 或 PyMuPDF 解析 PDF。
3. 生成 chunks 和 citation contexts。
4. 使用你选择的 embedding provider 向量化。
5. 从 citation contexts 抽取 claim cards。
6. 对关键二手引用使用 OpenAlex、Crossref、Semantic Scholar、Tavily、Unpaywall 或出版商页面补证。
7. 导出高优先级 claim cards 给 Codex / Claude 审核。
8. 生成文献综述或讨论写作 evidence pack。
9. 正式写入论文前，审计每一个带引用的关键断言。

## 目录结构

```text
src/citeweave/       Python CLI 和数据模型
sql/                 PostgreSQL schema 和 views
docs/                架构与参考文献
examples/            合成示例数据
.github/workflows/   CI 烟测
```

## 研究诚信原则

CiteWeave 把 LLM 输出视为“可审计的审核层”，不是事实本身。

进入论文正文前，一个关键观点至少应具备：

- `claim_id`
- `document_id`
- `citation_id` 或直接 chunk 证据
- 可用页码
- evidence quote
- provenance status
- 对二手引用、弱匹配或 LLM 修订 claim 的人工确认

## 许可证

Apache-2.0。

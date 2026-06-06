# GitHub 发布检查清单

公开仓库前请检查：

- [ ] 搜索密钥：`rg -n "sk-|api[_-]?key|token|password|BEGIN .*PRIVATE" .`
- [ ] 确认 `.env` 被忽略。
- [ ] 确认没有 PDF 被提交。
- [ ] 确认 examples 是合成数据或公开授权数据。
- [ ] 把 `https://github.com/your-org/CiteWeave-RAG` 替换成最终仓库地址。
- [ ] 确认使用 Apache-2.0，或改成其他许可证。
- [ ] 添加仓库 topics：`rag`、`academic-writing`、`literature-review`、`citation`、`provenance`、`knowledge-graph`。
- [ ] README 和 examples 检查后再创建第一个 release tag。


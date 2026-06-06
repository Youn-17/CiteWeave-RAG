# 真实论文示例

这个目录提供一种可复现但更安全的真实论文示例方式。

默认情况下，CiteWeave **不直接提交 PDF 文件**。`manifest.jsonl` 记录公开论文 URL，下载脚本会把 PDF 下载到 `examples/real_papers/pdfs/` 供本地使用。

## 本地下载

```bash
python examples/real_papers/scripts/download_papers.py
```

下载的 PDF 默认被 git 忽略，除非你主动修改 `.gitignore`。

## 为什么默认不提交 PDF

公开可访问不等于允许再分发。arXiv 或出版社 PDF 的许可证可能不同。提交 PDF 前需要确认：

- PDF 许可证允许再分发；
- 与仓库许可证兼容；
- 没有第三方版权内容冲突。

## 向量示例

`vectors/` 目录放 2048 维 embedding 的元数据和小 preview，不包含从版权 PDF 生成的完整私有向量。


# GitHub Publish Checklist

Before making the repository public:

- [ ] Search for secrets: `rg -n "sk-|api[_-]?key|token|password|BEGIN .*PRIVATE" .`
- [ ] Confirm `.env` is ignored.
- [ ] Confirm no PDFs are tracked.
- [ ] Confirm examples are synthetic or openly licensed.
- [ ] Replace `https://github.com/your-org/CiteWeave-RAG` with the final repository URL.
- [ ] Decide whether to keep Apache-2.0 or switch to another license.
- [ ] Add repository topics: `rag`, `academic-writing`, `literature-review`, `citation`, `provenance`, `knowledge-graph`.
- [ ] Create a first release tag after the README and examples are checked.


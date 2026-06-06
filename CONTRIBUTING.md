# Contributing

Thank you for considering a contribution to CiteWeave RAG.

## Scope

Good contributions include:

- parser adapters for PDF and structured documents;
- citation-context extraction rules;
- claim-card extraction and review schemas;
- provenance providers;
- retrieval evaluation fixtures;
- documentation and examples.

Please do not contribute:

- copyrighted paper text without permission;
- private Zotero databases;
- API keys or credentials;
- model outputs that cannot be traced to evidence;
- benchmarks containing private student or participant data.

## Development

```bash
python -m venv .venv
source .venv/bin/activate
python -m pip install -e ".[dev]"
python -m compileall src
citeweave --help
```

## Pull Request Checklist

- [ ] No secrets or private data.
- [ ] No copyrighted full text unless explicitly licensed.
- [ ] New schema changes are additive or include migration notes.
- [ ] LLM outputs are treated as review artifacts, not ground truth.
- [ ] Documentation is updated in English and Chinese when user-facing behavior changes.


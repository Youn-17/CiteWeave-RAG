# Real Paper Examples

This directory provides a reproducible way to work with real public papers while keeping the GitHub repository legally safe.

By default, CiteWeave does **not** commit PDF files. The manifest lists public URLs and the script downloads them into `examples/real_papers/pdfs/` for local use.

## Download Locally

```bash
python examples/real_papers/scripts/download_papers.py
```

Downloaded PDFs are ignored by git unless you intentionally change `.gitignore`.

## Why PDFs Are Not Committed by Default

Publicly accessible does not always mean redistributable. arXiv and publisher PDFs may have different licenses. Before committing a PDF, verify:

- the PDF license allows redistribution;
- the repository license is compatible;
- no third-party copyrighted content creates a conflict.

## Vector Examples

The `vectors/` directory contains metadata and small previews for 2048-dimensional embedding examples. It does not contain private vectors derived from copyrighted PDFs.


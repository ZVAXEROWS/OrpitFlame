# Data and knowledge base

This is the active data root. The `research/` folder contains the source audit and lossless incoming table exports; the application reads the prepared artifacts here.

```
data/
  manifest.json                source PDFs and investigation IDs
  investigations.json          reviewed study catalog
  raw/                         original PDFs (never edited)
    same/<PSI-ID>/             verified original SAME XLS/XLSX/PDF files
  processed/
    datasets.json              six tables, raw string values, exact source rows and asset metadata
    import-verification.json   actual ingestion snapshot and pending file counts
    knowledge.json             sentence-aware chunks, page/word regions, figure references
    pages/<document>/<n>.json   page dimensions, text blocks, word offsets and rectangles
    figures/*.png              original page previews containing detected figure captions
  indexes/
    model/                     local all-MiniLM-L6-v2 SentenceTransformer
    minilm.json                normalized 384D vectors, IDs, model identity and corpus hash
  cache/pages/                 on-demand original PDF page renders
```

## Initial preparation

Create a Python 3.12 environment and install CPU PyTorch, then `scripts/requirements.txt`:

```bash
uv venv --python 3.12 .runtime/knowledge-venv
uv pip install --python .runtime/knowledge-venv/bin/python torch --index-url https://download.pytorch.org/whl/cpu
uv pip install --python .runtime/knowledge-venv/bin/python -r scripts/requirements.txt
.runtime/knowledge-venv/bin/python scripts/import_datasets.py
.runtime/knowledge-venv/bin/python scripts/build_embeddings.py
```

The first embedding build downloads `sentence-transformers/all-MiniLM-L6-v2`, saves it locally, prepares tokenizer-aware sentence chunks, and embeds the complete current corpus. No Gemini key is used. Subsequent builds can use `--offline`.

For document/page extraction without embeddings: `python3 scripts/build_knowledge.py`. This invalidates old vectors; the API reports BM25 fallback until embeddings are rebuilt. Restart the API after changing the corpus.

## Imported research package

FLEX, BASS, BASS-II, SPICE, SAME and SAME-R contribute 1111 losslessly retained CSV/JSON rows (1077 after flagged duplicate removal). Rows are chunked by field groups and retain dataset ID and original CSV row number. Approximate/censored values remain strings. Only the separate 12-row FLEX sample has visual numeric review.

Download the large public SAME archive separately; it was excluded from the uploaded Git package:

```bash
python3 scripts/fetch_same_assets.py
.runtime/knowledge-venv/bin/python scripts/import_datasets.py
.runtime/knowledge-venv/bin/python scripts/build_embeddings.py --offline
```

The downloader verifies expected bytes and SHA-256. Failed or pending downloads stay unavailable; historical manifest claims do not establish local availability. Four selected zero-byte entries are explicitly excluded. The importer records available workbook sheet names, dimensions and sampled text headers, without executing formulas. It does not flatten numerical aerosol time series into text or claim they are trained. Runtime dataset downloads resolve fixed asset IDs inside `data/raw`, not user-supplied paths.

## Adding future datasets

1. Put original PDFs in `raw/` and add their explicit metadata to `manifest.json`. Document IDs must be unique URL-safe names; filenames must be plain basenames. Add/update study records in `investigations.json` when adding new investigations.
2. Run the embedding preparation command above and restart the API.
3. Inspect the extracted passages and figure-page previews before using new scientific results in the demo. Scanned documents need OCR before indexing; extraction does not invent text for scans.

The archived audited reports bootstrap from `research/sources/` if their raw copies are absent. New sources do not need a bootstrapSource.

Figures are caption-backed **original page previews**, potentially containing multiple panels; they are not automatically validated isolated crops. Gemini receives the original page image for attached figures. Figure IDs, captions, document identity and page are retained. Text retrieval links figure pages via captions and their parent page; this is text/caption retrieval, not an image-embedding model.

All-MiniLM-L6-v2 is an English model. Search quality is evaluated in English; multilingual retrieval is not claimed.

BM25 postings are built in memory at API startup. Dense vectors persist locally. RRF combines ranked lists; cosine similarity is not a confidence probability or safety score. No external vector database is needed at this corpus size.

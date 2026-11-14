# OrbitFlame implementation

Updated: 13 November 2026 (Africa/Cairo).

## Product flow

Research question → hybrid-ranked investigations → choose and compare two or three papers → Groq explanation → inspect exact original page and figures → save paper or highlight → revisit browser history and collections.

## Architecture

| Layer | Implementation |
|---|---|
| UI | Flutter Web with BLoC and repository interfaces; NASA-FLAME Figma assets and Inter typography |
| Local collection | SharedPreferences browser storage; paper snapshots, exact highlight locations, search/paper history |
| API | ASP.NET Core 10, input validation, generation rate limit, page/figure serving |
| Preparation | PyMuPDF word/page extraction; sentence and heading boundaries; MiniLM tokenizer budget |
| Lexical retrieval | BM25 over real report passages and reviewed catalog metadata |
| Semantic retrieval | Local SentenceTransformer all-MiniLM-L6-v2, normalized 384D vectors; persistent local query worker |
| Fusion | Reciprocal rank fusion, near-duplicate suppression, best evidence aggregation per study |
| Generation | Groq GPT-OSS-120B by default; validated structured citations and original figure-page previews; Gemini optional |
| Provenance | Source hashes, page/word rectangles, original PDF access and figure metadata |

No Gemini embedding model, external vector service, trained fire prediction model, or user-account service is used.

## UI behavior

- Downward scroll or a search query enters results focus mode; upward user scroll restores the overview.
- Sidebar expansion narrows and reflows the content rather than covering it.
- Search badge counts only comparison selections (zero through three).
- Saved Papers and Highlights appear in the main menu with bookmark/text icons; Help below GENERAL explains the project and demo limits; Settings remains a display-only placeholder.
- Saved Papers bookmarks whole studies. Highlights save a selected passage or page and its source location.
- Top highlight cards show newest first; the white card shows the total and scrollable remainder, without a seven-item cap.
- History records opened papers and executed searches. Local storage survives reload on the same browser/device.
- Comparison selections can be changed atomically in a picker on the comparison page. Selection changes invalidate stale explanations.

## Data integration

Follow data/README.md. Add incoming original PDFs under data/raw with explicit manifest/catalog records, rebuild the local embedding index, and restart the API. Existing reports bootstrap from the archived audited sources. Models and generated page images are ignored by Git.

## Explicit limits

- The catalog has six studies, twelve indexed PDFs and six source tables. SAME/SAME-R add smoke and detection evidence. Full original workbook downloads continue separately; only verified local assets are offered. Conditions tables and searchable headers do not constitute trained detector-performance models.
- MiniLM is an English text model. No Arabic or image-vector retrieval quality is claimed.
- Figure previews preserve original complete pages, including vector graphics and context. Automatic caption/reference linking needs source review and is not equivalent to verified isolated figure crops.
- Citation membership validation is implemented; scientific entailment still needs review.
- No predictive model, cross-device sync, arbitrary uploads, or pooled causal experiment analysis is included.

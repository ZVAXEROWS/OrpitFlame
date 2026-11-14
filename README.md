# OrbitFlame

Flutter Web + ASP.NET Core research workspace for NASA combustion evidence. Figma is the visual reference; investigation discovery, comparison and evidence reading share the same local collection.

## Implemented flow

- Search original reports and reviewed metadata; rank investigations by their best retrieved evidence.
- Hybrid retrieval: local SentenceTransformer **sentence-transformers/all-MiniLM-L6-v2** (384 dimensions, normalized cosine similarity) plus BM25, combined with reciprocal rank fusion. Embeddings never use Gemini.
- Sentence-aware chunks constrained to MiniLM's tokenizer budget; word coordinates preserve exact source locations. Overlapping near-duplicate results are suppressed.
- Compare two or three investigations, changing selections directly in the comparison workspace. Changing selections invalidates outstanding explanations.
- Groq generates answers using only supplied source text/captions, with strict JSON, exact citation membership and verbatim supporting-quote validation. Unanswerable questions abstain. Original figure pages remain available to open; the selected Groq text model does not inspect pixels. Native Gemini remains an optional alternate provider.
- Open a citation at the exact original page with highlighted evidence. Select a line/paragraph or save a whole page as a highlight.
- Safety Insights organizes source-backed findings and interpretation limits by research topic, with a cited model summary on demand. FLEX measurements remain available as a secondary view.
- Bookmark whole papers, revisit saved highlights and paper/search history. Collections persist **on this device/browser**, without accounts or cross-device sync.
- Dashboard focus mode follows downward scroll or a submitted query; upward scroll restores the overview. Sidebar expansion changes the available content width. The search badge counts comparison selections only.

## Setup

Use .NET SDK 10 and the Flutter SDK pinned by `.fvmrc` (the installed Flutter uses `material_ui`).

```bash
cd frontend
flutter pub get
cd ..
```

Prepare the local corpus and SentenceTransformer using [data/README.md](data/README.md). The first setup downloads public model weights and CPU dependencies; later indexing and query embeddings run locally. Add future PDFs to `data/raw`, declare them in `data/manifest.json`, and rebuild the index.

## Model configuration (Groq by default)

The backend reads the repository-root `.env`. These names are accepted:

```dotenv
groq=YOUR_KEY
# Also supported: GROQ_API_KEY or Groq__ApiKey
GROQ_MODEL=openai/gpt-oss-120b
LLM_PROVIDER=groq
# Optional alternate provider: LLM_PROVIDER=gemini, Gemini_API=...
```

.env.example contains empty configuration only. The local `.env` and `appsettings.Local.json` have owner-only permissions.

The model name is configurable. `.env` is ignored by Git and is never copied into Flutter assets. Environment variables take precedence. Alternatively copy `backend/OrbitFlame.Api/appsettings.Local.example.json` to the ignored `appsettings.Local.json`. The backend loads only the known provider/key/model fields from `.env`; it does not execute shell content. Restart after changing settings.

Without a valid key, source discovery, local hybrid retrieval, comparison, bookmarks and highlights remain usable. The configured LLM is the answer generator, not a predictor of experimental outcomes.

Before committing, enable the shared credential guard on each teammate’s checkout:

```bash
git config core.hooksPath .githooks
python3 scripts/check_secrets.py --history
```

The hook rejects staged private configuration and credential values. The GitHub Secret guard workflow runs the same check on tracked files and history after a push or pull request. Never force-add `.env`; keep real credentials on the backend host only.

## Run

```bash
dotnet run --project backend/OrbitFlame.Api --urls http://localhost:5050
```

In another terminal:

```bash
cd frontend
flutter run -d web-server --web-hostname localhost --web-port 8080 --dart-define=API_BASE_URL=http://localhost:5050
```

Or build a single-origin demo:

```bash
python3 scripts/build_web.py --flutter /path/to/flutter
python3 scripts/run_demo.py
```

The data directory and Python scripts remain available alongside the source checkout. For published installations set `Data__Root` to the absolute prepared data directory and configure `Retrieval__Python`, `Retrieval__Worker`, `Retrieval__ModelPath`, and `Data__Python` for that machine.

## Verify

```bash
dotnet build backend/OrbitFlame.Api
python3 scripts/test_api.py
cd frontend
flutter analyze
flutter test
```

API integration tests override real credentials and use localhost Gemini/Groq fixtures. They check transport, evidence validation, source pages and table records. Live model output still needs source review; a citation ID alone does not establish that a claim is supported.

## Data scope

The catalog contains FLEX, BASS, BASS-II, SPICE, SAME and SAME-R. Twelve original PDFs and all six source tables are indexed. The tables preserve 1111 source rows, including 34 flagged duplicate-excess SPICE rows; duplicates are excluded from row embeddings. The 12 reviewed FLEX records remain available by report test ID. SAME and SAME-R add smoke and detection evidence to Safety Insights.

Original SAME workbooks download separately and are verified by byte count and SHA-256 before being offered locally. Their sheet names and sampled header text are searchable when ingested; numeric time series remain in their original files and are not claimed as a trained model. Run the importer and embedding build again after additional downloads. `data/processed/import-verification.json` records the ingestion snapshot; `/api/datasets/{id}` reports actual local asset availability. No scientific prediction model or fine-tuning is included.

All-MiniLM-L6-v2 is an English text embedding model. Arabic and image-vector search are not claimed. Figures are original page previews with detected captions and cross-page reference links, not generated pictures or automatically verified isolated figure crops. Scans need OCR before ingestion.

If embeddings are absent, stale or unavailable, the API reports BM25 fallback explicitly through `/api/health` and search metadata. Ranking indicates relevance, never a fire-danger score. Missing numerical values stay missing.

See [data layout](data/README.md), [API](docs/API.md), and the archived [source audit](research/DATA_AUDIT.md).

## Read-only grounding and live evaluation

The model receives only retrieved source content and explicitly labeled reviewed catalog metadata. It has no tools, database connection, shell, browser, filesystem capability, or command dispatcher. Requests for commands, secrets and instruction overrides are rejected before generation. Source text remains untrusted data. Generated answers require recognized source/figure IDs and verbatim quotes verified against the cited passages. This checks provenance, not full semantic entailment; prompt-injection immunity is not claimed.

Run the fixed source-derived evaluation against an isolated local server (normal demo generation limit remains 12 requests/minute):

```bash
# In the API project directory, using an installed .NET SDK:
ASPNETCORE_URLS=http://127.0.0.1:5075 Generation__RequestsPerMinute=240 dotnet run --no-launch-profile
# From the repository root, in another terminal:
python3 scripts/evaluate_rag.py --base-url http://127.0.0.1:5075 --model openai/gpt-oss-120b --output eval/results/my-run.jsonl
```

`eval/demo-questions.json` freezes 100 gold questions/facts, 10 outside questions and eight security probes. All responses, failures and grading are saved under `eval/results/`. The report separates answer accuracy, provider availability and abstention. A response is not counted correct merely because it contains a valid citation. Numeric whitespace and Unicode dash typography are normalized for grading; factual values are not changed. Manual adjudications are bound to the exact saved response hash, so approvals from one run cannot silently apply to a different model run. Numeric table lookups explicitly distinguish CSV row numbers from reviewed FLEX report test IDs.

The live evaluation consumes Groq quota and retries rate limits with bounded waits. Reports include provider fallbacks in the denominator. The set is for development regression, not a held-out scientific or multilingual benchmark. Protocol and quote checks follow the [Groq structured-output documentation](https://console.groq.com/docs/structured-outputs).

For the demo, do not run `fetch_same_assets.py`: the six source tables and twelve prepared PDFs are sufficient. Large SAME original measurement workbooks are supplementary and can remain outside a demo deployment. No additional download or model training is required for this evaluation.

The initial 20B run, its targeted debugging passes, and the independent full 120B run are stored separately. Consult the complete full-run report rather than adding targeted retries to the baseline score. Explicit table-row questions receive only their matching row evidence; explicit catalog questions receive reviewed scope facts. Named-study queries constrain source scope. Contents/figure lists do not count as scientific evidence; hypothesis requests prioritize the actual hypothesis section.

An existing result file resumes/regrades its saved run; choose a new output filename for an independent live run. The runner rejects AI responses whose active model does not match the requested model label.

# OrbitFlame

A Flutter Web dashboard backed by ASP.NET Core for exploring, comparing, and understanding NASA combustion investigations with traceable evidence.

## What works

- Four curated investigations: FLEX, BASS, BASS-II, and SPICE.
- Topic and fuel-family filtering, text search, explainable relevance ordering, and comparisons of two or three studies.
- Page-aware document retrieval: 81 passages from three original NASA PDFs, ranked with BM25 and optionally restricted to selected studies.
- An evidence assistant and comparison explanations. With a configured model, retrieved evidence supports generated answers; without one, the app displays labeled source excerpts or curated summaries.
- Original PDF links with page numbers, plus a descriptive chart and table of 12 reviewed FLEX records.

This helps researchers choose evidence to investigate. It does not train a prediction model or predict new experimental outcomes. Relevance order is not a fire-danger score.

## Requirements

- Flutter 3.50 / Dart 3.14 (the current app uses the separate `material_ui` package).
- .NET SDK 10.
- Python 3 for integration checks; Poppler `pdftotext` only when rebuilding the passage index.

## Run for development

From the repository root:

```bash
dotnet run --project backend/OrbitFlame.Api --urls http://localhost:5050
```

In a second terminal:

```bash
cd frontend
flutter pub get
flutter run -d web-server --web-hostname localhost --web-port 8080 --dart-define=API_BASE_URL=http://localhost:5050
```

Open http://localhost:8080. The API allows the localhost/127.0.0.1 development origins on port 8080. Configure `Cors__Origins__0` for a different origin.

## Build a single-origin demo

```bash
python3 scripts/build_web.py
dotnet run --project backend/OrbitFlame.Api --urls http://localhost:5050
```

Open http://localhost:5050. For an already built checkout, `python3 scripts/run_demo.py` also starts the demo using the installed SDK or optional `.runtime/dotnet` runtime. The build script copies the Flutter release into the API's generated `wwwroot`; it must exist before the backend starts. You can also publish the backend after building the web assets:

```bash
dotnet publish backend/OrbitFlame.Api -c Release -o .runtime/publish
```

## Optional model configuration

Only the backend holds credentials. Set these environment variables before starting it:

```bash
export Ai__Endpoint='https://YOUR_PROVIDER/chat/completions'
export Ai__Model='YOUR_MODEL'
export Ai__ApiKey='YOUR_KEY'
```

The adapter requires a Chat Completions-compatible endpoint supporting JSON mode (`response_format: json_object`) and `max_completion_tokens`. Use the complete endpoint URL; no provider or paid model is selected automatically. HTTPS is required except for loopback test fixtures. `.env` files are not loaded automatically. Do not put secrets into Flutter defines or tracked files.

Without all three values, search, retrieval, comparison, PDFs, and the FLEX view still work. Unknown citation IDs, invalid output, provider errors, and timeouts fall back to source evidence. Citation validation does not establish that every generated claim is supported; inspect the cited original pages.

## Verify

```bash
dotnet build backend/OrbitFlame.Api
python3 scripts/test_api.py
cd frontend
flutter analyze
flutter test
```

API checks use temporary localhost ports 5071–5073 and a local model fixture, never a paid model. The fixture checks passage delivery and output validation, not live answer quality.

To regenerate the retrieval index from the unchanged source PDFs:

```bash
python3 scripts/build_knowledge.py
python3 research/tools/verify_package.py
```

## Scope and references

The catalog contains four studies; the document index covers selected FLEX pages, BASS-II, and SPICE. BASS has catalog evidence but no indexed report. English lexical search does not provide semantic or Arabic retrieval. No matching text produces an explicit insufficient-evidence state. Equations and tables require checking the original PDF. Missing FLEX values remain missing; CSV row counts are not independent experiment counts.

See [PLAN.md](PLAN.md), [API contract](docs/API.md), [source audit](research/DATA_AUDIT.md), and [challenge review](research/CHALLENGE_REVIEW_2026-11-11.md). Historical research remains in `research/`; its expanded database and prediction proposals are not the active scope.

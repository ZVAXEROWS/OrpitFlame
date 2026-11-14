# OrbitFlame API

All responses use camelCase JSON. Development default: `http://localhost:5050`. No authentication is implemented for this local hackathon demo.

| Method and route | Behavior |
|---|---|
| `GET /api/health` | Startup and catalog status |
| `GET /api/meta` | Topics, audit dates, coverage gaps |
| `GET /api/investigations` | Query: `topic`, `fuelFamily`, `q`, `material`, `variable` |
| `GET /api/investigations/{id}` | Study and evidence, or 404 |
| `POST /api/compare` | Deterministic comparison for two or three unique study IDs |
| `POST /api/explain` | Comparison explanation with retrieved/curated evidence |
| `POST /api/ask` | Retrieve evidence and optionally generate an answer |
| `GET /api/documents` | Indexed document metadata and passage count |
| `GET /api/documents/{id}/file` | Original PDF, with HTTP range support |
| `GET /api/datasets` | Six source-table summaries |
| `GET /api/datasets/{id}` | Complete raw string rows, source-row numbers and verified asset availability |
| `GET /api/datasets/{id}/assets/{assetId}` | Verified original file for fixed IDs; unavailable or unknown returns 404 |
| `GET /api/experiments/flex` | Twelve reviewed records and scope note |

## Comparison request

```json
{"investigationIds":["PSI-25","PSI-69"],"researchTopic":"material_flammability"}
```

The same body is accepted by `/api/explain`. Study IDs are PSI-69 (FLEX), PSI-26 (BASS), PSI-25 (BASS-II), PSI-107 (SPICE), PSI-102 (SAME), and PSI-101 (SAME-R).

## Question request

```json
{"question":"What caused fuel needle contamination in FLEX?","investigationIds":["PSI-69"]}
```

Questions must contain 8–1000 characters. An empty study selection searches all indexed reports; at most three unique known IDs are accepted.

## Explanation response

```json
{
  "mode":"retrieved",
  "status":"No model connection is configured. Retrieval and source evidence remain available.",
  "sections":[{"heading":"Report and page","text":"Source excerpt...","evidenceIds":["flex:p22:c1"]}],
  "sources":[{"id":"flex:p22:c1","title":"Report title","url":"https://ntrs.nasa.gov/...","location":"PDF page 22","text":"Source excerpt...","documentId":"flex","pdfPage":22}]
}
```

The values above illustrate the shape, not a claimed retrieval result. Modes: `ai_rag` (generated), `retrieved` (source excerpts), `curated` (catalog comparison summary), and `insufficient_evidence` (no matching passages). Use `/api/documents/{documentId}/file#page={pdfPage}` for indexed PDF citations; catalog sources use their NASA URL.

Invalid selections/filters produce 400; missing routes/documents produce 404. Explanation routes share a per-IP limit of 12 requests per minute and return 429 beyond it. Request bodies are limited to 16 KB. The client should keep discovery and comparison usable when generation is unavailable.

## Hybrid retrieval and exact locations

`GET /api/health` and investigation search responses include `retrieval`: `mode`, `embeddingStatus`, `embeddingModel`, vector dimensions and indexed passage count. A non-ready local model/index falls back to BM25 explicitly. `q` now retrieves report evidence and ranks study results from their strongest hits, rather than substring filtering the catalog. `matches` includes the supporting passages and their locations.

- `GET /api/documents/{id}/pages/{page}`: original page dimensions, text blocks, normalized word offsets, bounding rectangles and figure metadata. Missing/invalid pages return 404.
- `GET /api/documents/{id}/pages/{page}/image`: cached original PDF page render; rendering failure returns 503 with a useful error.
- `GET /api/figures/{id}/image`: original page preview for a known figure ID only.

Evidence includes `regions` (`x`, `y`, `width`, `height` in PDF page units) and `figures`. Regions use a top-left origin. Figure metadata includes `documentId`, `pdfPage`, caption, original-page bounds and review status. These previews can contain multiple panels; they are not invented or automatically verified isolated crops.

Gemini sections may include `figureIds`. Every referenced figure must have been attached to the Gemini request and belong to a cited evidence item. Citation validation checks identifier membership, not scientific entailment.

Questions naming reviewed FLEX test IDs also retrieve structured source records. Null values remain null. Unstructured arithmetic is intentionally not performed by the LLM.

User bookmarks, highlights and history are stored in the browser, not in these API endpoints. Highlights preserve the selected text, document, page and original page coordinates.

Table evidence includes `datasetId` and `sourceRow`; original workbook evidence includes `datasetId` and `assetId`. Rows preserve source strings, including missing and approximate/censored values. Workbook schema excerpts are labeled separately from extracted measurements. Private `.env`, appsettings JSON, and `.git` paths return 404.

## Grounded model boundary

Groq is selected automatically when its backend-only key is configured; `LLM_PROVIDER` can select explicitly. Groq uses strict JSON with `answerable` and per-section `supports: [{evidenceId, quote}]`. Unknown source/figure IDs, invented quotes, malformed output and tool calls are rejected. An explicit unanswerable result returns `insufficient_evidence`, empty sections and no invented answer. Provider or validation failures return clearly labeled source excerpts, not an AI answer.

Prompt/credential/command probes are refused before retrieval/generation. The API exposes no model execution tools. Generated text cannot become SQL, shell commands, filesystem paths or executable actions. Original figures are served by known IDs only; the selected Groq model sees text/captions, not pixels.

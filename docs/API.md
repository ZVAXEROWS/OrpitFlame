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
| `GET /api/experiments/flex` | Twelve reviewed records and scope note |

## Comparison request

```json
{"investigationIds":["PSI-25","PSI-69"],"researchTopic":"material_flammability"}
```

The same body is accepted by `/api/explain`. Study IDs are PSI-69 (FLEX), PSI-26 (BASS), PSI-25 (BASS-II), and PSI-107 (SPICE).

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

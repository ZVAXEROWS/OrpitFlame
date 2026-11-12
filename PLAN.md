# OrbitFlame implementation plan

Updated: 12 November 2026. Active scope: a hackathon demo using Flutter and ASP.NET Core.

## Product journey

**Choose a research need → find relevant investigations → compare two or three → ask about the evidence → inspect original sources.**

OrbitFlame supports evidence discovery and interpretation. It does not train a scientific prediction model. The challenge does not mandate RAG by name; the user's requested document-backed assistant makes document retrieval part of this implementation.

## Implemented architecture

| Layer | Implementation |
|---|---|
| Client | Responsive Flutter Web; explorer, comparison, evidence assistant, source library, FLEX sample |
| API | ASP.NET Core 10; catalog, filtering/ranking, comparisons, document serving, generation adapter |
| Catalog | Four reviewed studies in `data/investigations.json` |
| Retrieval | Page-aware passages in `data/knowledge.json`; BM25 lexical ranking, optional study scope |
| Generation | Configurable Chat Completions-compatible model, JSON output with known citation IDs |
| Offline preparation | Python and Poppler; original PDFs remain unchanged and SHA-256 checked at startup |
| Measurements | Twelve reviewed FLEX rows; descriptive plot, explicit units and missingness |

No database or vector service is required for this small corpus. BM25 retrieves actual document passages; supplying them to the configured model forms the RAG pipeline. Embeddings can replace or complement lexical retrieval after measuring retrieval failures.

```mermaid
flowchart LR
    U[Flutter research question] --> A[ASP.NET Core API]
    C[Curated catalog] --> A
    P[NASA PDFs] --> I[Offline page-aware extraction]
    I --> B[BM25 passage retrieval]
    A --> B
    B --> M[Configured language model]
    M --> V[Output and citation ID validation]
    V --> U
    B --> F[Source excerpt fallback]
    F --> U
```

## Behavior and limits

- Relevance ranking applies filters, then topic match, variable interests, and a stable alphabetical tie-break. It is not a fire-danger score.
- Comparisons separate research objectives, described measurements, downloaded CSV fields, and known limitations.
- Three reports provide 81 indexed passages. FLEX indexes selected narrative pages; BASS has catalog metadata but no indexed report.
- English questions retrieve English passages; no-match queries abstain. Fire detection has an explicit catalog coverage gap.
- Model credentials remain on the backend. Missing configuration or invalid responses retain source access and labeled fallback output.
- Citation checks validate identifiers and output structure, not scientific entailment. Live model explanations need review against their sources.
- No accounts, trained predictions, general compatibility engine, full experiment database, or mobile packaging in this demo.

## Repository layout

```text
frontend/lib/                 Flutter UI, models, HTTP client, theme
backend/OrbitFlame.Api/        Contracts, catalog/research/retrieval/explanation services
scripts/                      Passage builder, web build, API integration checks
data/                         Reviewed catalog and generated passage index
research/                     Original PDFs, audits, reviewed sample, historical research
docs/                         API and verification notes
```

## Acceptance checks

1. Four source-backed study cards load through the API.
2. Material-flammability prioritizes BASS/BASS-II; detection shows the coverage gap.
3. Selection permits two or three studies and renders the backend comparison.
4. Questions retrieve real report text with the correct PDF-page links and study scope.
5. No-hit, missing-model, malformed-model, and invalid-citation cases remain useful and honest.
6. The FLEX view preserves the twelve reviewed values, units, missingness, and source location.
7. Release assets run through the same .NET origin after a restart.

## Demo story

Choose material flammability, compare BASS-II and FLEX, explain their different configurations, ask an English question about FLEX fuel needle contamination, and open the cited original PDF page. The outcome is a traceable choice of evidence to investigate next.

## Remaining integration

Builds, API checks, Flutter analysis and widget tests, browser comparison, retrieval, and PDF citation opening have passed. See [the verification record](docs/VERIFICATION.md). A real provider key is required to evaluate live generated answers; local fixtures only test the adapter contract. Recheck the official Resources tab when the announced 13 November release becomes available.

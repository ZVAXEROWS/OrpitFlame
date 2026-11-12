# OrbitFlame verification

Recorded: 12 November 2026, Africa/Cairo.

**Story:** A researcher chooses a topic in Flutter, loads the .NET-ranked NASA catalog, compares selected investigations, asks a document question, and opens its original PDF page.

| Boundary | Result | Evidence |
|---|---|---|
| Backend build | Passed | .NET 10.0.404: zero warnings and errors |
| Catalog and comparison | Passed | API integration checks; BASS/BASS-II lead material-flammability ranking; invalid selections return 400 |
| Document retrieval | Passed | FLEX contamination question returns actual PDF pages 22/23; selected-study scope and no-hit abstention checked |
| Model adapter | Passed with local fixture | Retrieved passages delivered in request; invented citations and null sections fall back to excerpts |
| Flutter static analysis | Passed | No issues found |
| Flutter widget journeys | Passed | Two tests: select/compare real catalog studies; explicit detection gap at 420-pixel width |
| Flutter release | Passed | Production web build staged into API `wwwroot` |
| Browser → comparison | Passed | BASS-II + FLEX rendered with objectives, materials, variables, CSV fields, counts, and interpretation limits |
| Browser → retrieval → UI | Passed | Preset contamination question displayed five report excerpts with page citations and the missing-model status |
| Citation → original | Passed | Clicking FLEX p22 opened `/api/documents/flex/file#page=22`; PDF bytes checked by API tests |
| Responsive navigation and FLEX view | Passed | Narrow-layout drawer navigated to the real 12-row table and descriptive plot; missing values remain Not listed |
| Browser console | Passed for tested journey | No warning/error entries returned by browser log inspection |
| Research provenance | Passed | Existing package verification: reviewed sample, source checksums, catalog evidence, historical report integrity |

## Fixes made during verification

- Constrained sidebar branding and statistics text to available widths.
- Expanded the fuel dropdown to prevent label overflow.
- Added a dark desktop sidebar background for text contrast; verified in the final browser build.
- Fingerprinted executable asset URLs to prevent stale browser bundles after rebuilding.
- Disabled the optional WASM dry run for this JavaScript web release; final build completed in 24.1 seconds.
- Rejected stale explanation responses after selection changes.
- Handled empty-body HTTP 429 responses with a useful client message.
- Bounded provider response reading before JSON parsing.

## Limits

No live paid language model was called. No real model credential was configured. The local fixture verifies transport and output-validation behavior, not factual answer quality. The app therefore displays retrieved excerpts or curated comparison summaries in the current demo. A configured provider and manual source review are required to evaluate generated answers.

BM25 retrieval is English lexical matching over 81 passages from three reports, including selected FLEX pages. BASS has catalog evidence but no indexed PDF. This is a limited corpus, not a complete NASA research index. The test suite does not establish scientific predictive validity.

The generated binaries and optional local tools are ignored by Git. Rebuilding from source requires the SDKs described in README.md.

[Retrieval evidence screenshot](evidence/retrieval.png)

[Final workspace screenshot](evidence/workspace.png)

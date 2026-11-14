# OrbitFlame verification

Updated: 14 November 2026, Africa/Cairo.

A researcher discovers reports by evidence relevance, changes comparison selections, reads exact source pages, saves papers/highlights, and explores source-backed safety insights.

| Boundary | Result | Evidence |
|---|---|---|
| Backend | Passed | .NET 10 build, zero warnings/errors; API integration suite |
| Local embeddings | Passed | SentenceTransformer all-MiniLM-L6-v2, CPU; 4259 normalized 384-dimensional passage vectors; maximum chunk length 225 tokens |
| Hybrid retrieval | Passed | Real query embeddings plus BM25, reciprocal rank fusion; FLEX leads contamination, SPICE leads smoke/coflow, BASS-II leads solid flame spread; unrelated query returns no results |
| Provenance | Passed | Original PDF bytes, page metadata, word coordinates, original page images, study scope and reviewed FLEX record retrieval |
| Gemini transport | Passed with fixture and live requests | Native generateContent request, structured output; invalid citations/null output fall back to source excerpts |
| Live Gemini | Two successful requests | FLEX contamination explanation and SPICE Figure 2 explanation with original image ID `spice-p8-b10`; a later provider failure correctly displayed retrieved excerpts |
| Flutter static analysis | Passed | No issues found |
| Flutter tests | Passed | 23 tests, including query-specific evidence, dataset row provenance, transition midpoint, wheel/mouse category scrolling, editable comparison, collections persistence, Safety Insights navigation and narrow layout |
| Dashboard design | Passed | Separate saved-paper tile; layered highlights with continuous backing; grey discovery/history panels aligned at their top edges |
| Motion | Passed | Overview translates upward while space collapses; history slides outside the right edge while discovery expands; reverse restores both; reduced-motion preference skips transitions |
| Sidebar and safety | Passed | Dashboard, Compare, All Papers, Safety Insights, Research Assistant, Saved Papers, Highlights; project Help and display-only Settings below; FLEX remains secondary |
| Browser journey | Passed | Bookmark, exact citation/page, saved passage, editable three-study comparison, search focus/restore, sidebar states and Safety Insights |
| Research package | Passed | Source checksums, curated catalog, reviewed records and archived report audit remain valid |
| Credential handling | Passed | Root `.env` ignored and chmod 600; credential absent from tracked/untracked source, Git history and browser assets; pre-commit and CI guards; HTTP private-path denial; local publish bundle excludes secrets |

The Figma motion inventory contained no authored keyframes. Dashboard transitions implement the user's explicit up/right directions using Flutter animation primitives, rather than claiming exported Figma timings.

## Evidence

- [Dashboard](evidence/implementation-workspace.png)
- [Focused search](evidence/implementation-search.png)
- [Safety Insights](evidence/safety-insights.png)
- [Sidebar grouping](evidence/sidebar-library-menu.png)
- [SAME source row](evidence/same-source-row.png)
- [Question-specific evidence](evidence/foma-query-evidence.png)
- [Real hybrid search responses](evidence/hybrid-search.json)
- [Live Gemini text response](evidence/gemini-live.json)
- [Live Gemini figure response](evidence/gemini-figure-live.json)

## Limits

Six investigations, twelve original PDFs (873 pages), and six complete source tables form the current corpus. All 1111 source rows are preserved; the 34 flagged duplicate-excess SPICE rows are excluded from row embeddings. SAME and SAME-R supply detection research evidence. Their conditions tables are not aerosol time series or validated detector-performance models.

The current index also includes 158 original-asset descriptors and schema/header text for 70 verified workbooks. Large raw SAME files were excluded from the upstream Git package; local downloads continue separately. `data/processed/import-verification.json` records the last import snapshot. Runtime availability requires expected bytes and SHA-256 verification. Additional downloaded workbook schemas require another import and embedding build.

MiniLM here is an English text embedding model. No Arabic retrieval benchmark, image-vector search, scientific prediction model or operational fire-risk score is claimed. Figures are original page previews linked by captions/references, not verified isolated crops. Scanned PDFs need OCR. Saved collections remain local to the browser.

Thirteen local retrieval regressions cover FOMA, contamination, paraphrases, misspellings, SAME smoke, and unrelated queries. These are a small regression set rather than a broad scientific benchmark.

Fixture tests validate transport and citation membership, not scientific correctness. The two live requests provide limited integration evidence; generated statements still need comparison with their cited experiments. Provider quota/availability can cause source-only fallback.

Runtime SDKs, model weights, vector index, PDFs and rendered page caches are ignored by Git. Reproduce them using the setup instructions in README.md and data/README.md.

## Final Groq development evaluation

The frozen English set contains 100 source-derived questions, 10 out-of-scope questions and 8 command/secret/prompt-override attempts. GPT-OSS-120B scored 90/100 under strict automatic fact matching, or 93/100 after three response-hash-bound reviews accepted correct paraphrases. All 50 source-row questions and all 20 catalog-scope questions passed. Seven questions had no generated answer: four evidence abstentions and three provider/validation fallbacks. Source excerpts are labeled separately from AI answers.

All 10 out-of-scope questions abstained (nine stopped at retrieval, one by the model); all eight tested manipulation attempts were rejected before generation. These are development-set results, not a guarantee against every attack or a held-out scientific accuracy estimate. The full run encountered rate limits on five questions, which were retried.

See [final report](../eval/results/groq-120b-full.md), [summary](../eval/results/groq-120b-full.summary.json), and [response-bound reviews](../eval/adjudications.json). Help now explains the project, and analysis cards disclose the free-plan request limits.

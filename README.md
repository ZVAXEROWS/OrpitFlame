# OrbitFlame research and technical planning

Research snapshot: **7 November 2026**. The report and technical artifacts are in English. Chat explanations are in Arabic, as requested.

Start with the [research and implementation report](research/ORBITFLAME_RESEARCH_AND_PLAN.md). It contains the requested 18 sections, verified NASA sources, scientific limits, architecture, feature specifications, and a six-person hackathon roadmap.

The strongest verified foundation is the FLEX report plus its PSI CSV. This package also contains the actual BASS, BASS-II, and SPICE CSV downloads. These files have been inspected; they are not equally ready for scientific comparison.

| Deliverable | Purpose |
|---|---|
| [Research report](research/ORBITFLAME_RESEARCH_AND_PLAN.md) | Complete findings and proposed implementation |
| [Data audit and dictionary](research/DATA_AUDIT.md) | Actual file contents, quality issues, units, and provenance |
| [Verified sample](research/data/flex_verified_sample.json) | 12 real FLEX records checked against PDF page 26 / printed page 20 and PSI CSV |
| [Sample CSV](research/data/flex_verified_sample.csv) | Flat ETL intermediate with explicit units and source locations |
| [Database schema](research/schema.sql) | Executable proposed SQLite schema; validated DDL, not a deployed application |
| [Evaluation cases](research/evaluation_cases.json) | Source-backed acceptance cases and proposed tests; no invented benchmark results |
| [Audit evidence](research/evidence/source_audit.json) | Reproducible counts, missing values, and linkage findings |
| [Download log](research/evidence/psi_table_downloads.json) | Stable PSI download requests, file sizes, and SHA-256 hashes |

## Reproduce the data audit

With Python 3 and Poppler installed, from this repository root:

```bash
pdftotext -layout research/sources/flex_report.pdf research/sources/flex_report_layout.txt
python3 research/tools/audit_sources.py
```

The audit uses the downloaded source files and the standard library. It does not need an LLM or a network connection. To request fresh public PSI tables, use `python3 research/tools/fetch_psi_tables.py` with network access. PSI's download mechanism is an observed public website endpoint, not a guaranteed stable API. The CSV version parameter is the file version, which differs from the investigation version.

Raw downloads under `research/sources/` are preserved. Original files use their original encodings and labels. Unit corrections and missing-value handling appear only in derived outputs. The sample is verified for transcription, **not approved for controlled causal comparison**: support, drift, detailed composition, and other protocol conditions still need review.

This package completes research and planning. It does not claim that the proposed dashboard, RAG pipeline, scientific ranking engine, or acceptance benchmarks have already been implemented or validated.

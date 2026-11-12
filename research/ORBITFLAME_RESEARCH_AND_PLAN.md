# OrbitFlame: current project direction

The active implementation is described in [PLAN.md](../PLAN.md); setup is in [README.md](../README.md).

The product is a Flutter Web dashboard with an ASP.NET Core backend for finding, ranking, comparing, and understanding NASA combustion investigations. The implementation includes document RAG: page-aware BM25 retrieval over three NASA PDFs, an optional configured language model, and explicit source-excerpt fallback. The four-study catalog and twelve-record FLEX view remain separate from retrieved narrative evidence.

Original NASA downloads, source audits, and historical research remain useful. The historical expanded database, prediction, and experiment-matching proposals are references, not the active hackathon scope.

# OrbitFlame container deployment

Production API: https://orbitflame.vercel.app. Project `orbitflame` is deployed in the authenticated `domindo` Vercel team. The submitted frontend remains https://orbitflame.carefreehoop8.chatgpt.site and uses this API through its runtime configuration. The local API was stopped to verify independence.

The root Dockerfile uses Vercel's Container runtime to retain the existing ASP.NET Core API and local Python SentenceTransformer worker. It serves the compiled Flutter frontend and API from one origin. This is independent of the laptop and does not proxy through the temporary tunnel.

## Build contents

- .NET 10 API compiled in a build stage.
- The evaluated knowledge bytes, 4,259-vector MiniLM index, and exact extracted page coordinates. The index SHA256 is checked against the knowledge file; no index or model training is performed during deployment.
- Original NASA PDFs copied from available audited source files or downloaded from their manifest URLs with SHA256 checks.
- Figure-page previews rendered from those original PDFs using the indexed page/figure associations.
- Pretrained all-MiniLM-L6-v2 weights downloaded during the image build for local query embeddings.
- CPU Python dependencies and the compiled Flutter release, including the current project-description PDF and public evaluation evidence.

`deployment/assets/` contains secret-free prepared release assets. Refresh `web.tar.gz` after a frontend rebuild or PDF update; refresh `index-pages.tar.gz` only when the evaluated corpus changes. Do not insert `.env`, local configuration, or model API credentials into an archive. The Docker context uses an explicit allowlist; build output, SDK caches, local settings, and secret files are excluded.

## Runtime settings

The Dockerfile sets data, worker, model, writable `/tmp` cache paths, and reads the hosting platform's `PORT`. Configure `Groq__ApiKey` as a private, server-only hosting environment variable before testing an AI answer. Never set it in `vercel.json`, Docker build arguments, source code, or Flutter assets. Normal generation rate limits remain in place.

The serverless container can scale down and cold-start later; its domain remains stable. Cache files are disposable. The original model/data are baked into the image, so a cold start must not rebuild embeddings or download the NASA archive.

## Required live checks

Verify public access without Vercel Authentication, API health and `embeddingStatus=ready`, semantic ranking, a Groq answer with validated citations, original source-page and figure rendering, and the public PDF URL. Verify that the chosen Vercel plan/Container runtime accepts the image and that source PDF downloads comply with the platform's response-size/range behavior. Large original files need special attention under Function response limits; an API health response alone does not prove the full document flow.

The PDF and submission links use the fixed Sites frontend URL. Keep that address unchanged when updating the backend. `vercel.json` redirects the two original PDFs above the response-size allowance directly to NASA; source-page images remain served by the API.

## Verification completed locally

Backend compilation and API regression checks pass after making the page cache configurable. Build preparation was exercised against the complete local prepared corpus: original PDF hashes, corpus/index consistency, page data, generated original figure previews, and the web/PDF bundle passed. The hosted image builds succeeded. Public checks passed for semantic query embeddings, a cited Groq answer, figure rendering, and CORS; the local API was then stopped for the independence check. The deployment is public and does not require Vercel sign-in.

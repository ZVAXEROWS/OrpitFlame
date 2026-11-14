# Demo delivery profile

The hackathon demo uses six source tables and twelve PDFs. The large downloaded SAME measurement workbook archive is supplementary; it is not required for the question-answer evaluation or to demonstrate the original figure-page viewer.

Required prepared data:

- `data/investigations.json` and `research/data/flex_verified_sample.json`.
- `data/processed/knowledge.json`, `datasets.json`, `pages/` and `figures/`.
- The twelve original PDF files named by `data/manifest.json`, under `data/raw/`.
- `data/indexes/minilm.json` and the local `data/indexes/model/`.
- Python runtime with the CPU dependencies in `scripts/requirements.txt`, plus the query worker and page renderer scripts.
- The compiled API and Flutter `wwwroot` release.

Exclude `.env`, local settings, `.git`, SDK caches, evaluation-server processes, `data/cache/`, and `data/raw/same/` from a delivery artifact. The host receives its Groq credential through a private environment variable. Do not rebuild embeddings or fetch the raw archive simply to launch the prepared demo.

Omitting workbooks is supported: dataset availability is checked dynamically, unavailable assets remain linked to their original NASA source instead of offering broken local downloads. The source tables and indexed report passages continue to work.

Use the normal generation rate limit (12 requests per IP per minute). The isolated evaluation override must not be used for public hosting. Model execution capabilities do not exist; generated answers remain data. Configure the chosen public hostname and allowed frontend origin before hosting. Saved collections remain browser-local and there are no user accounts.

On 14 November 2026, the supplied https://orbitflame.runasp.net/ displayed the hosting placeholder and /api/health returned 404. The application was not verified as deployed. Choose a host that supports the .NET API, a persistent local Python worker and the prepared data/model volume; a static frontend host alone is insufficient. Review the final live evaluation report before claiming readiness.

## Prepared release layout and host settings

The secret-free handoff archive has `app/` (published API + Flutter), `data/` (prepared corpus/model), and `scripts/` (Python helpers). Keep `data/` and `scripts/` outside the public web root; point IIS at `app/`, not at the archive root. Install the .NET 10 Hosting Bundle and a compatible Python runtime with CPU PyTorch and `scripts/requirements.txt`. Shared hosting must permit a persistent child Python process. If the host cannot do that, this release cannot provide the evaluated local semantic retrieval there; do not silently present keyword-only fallback as the tested hybrid system.

Set privately in the hosting configuration, using absolute server paths:

- `AllowedHosts=orbitflame.runasp.net`
- `Data__Root=<absolute path to data>`
- `Retrieval__Python=<absolute path to python executable>`
- `Data__Python=<same python executable>`
- `Retrieval__Worker=<absolute path to scripts/embedding_worker.py>`
- `Retrieval__ModelPath=<absolute path to data/indexes/model>`
- `Groq__ApiKey=<set privately; never commit>`
- `Groq__Model=openai/gpt-oss-120b` and `Llm__Provider=groq`

The app uses same-origin API requests. No API key belongs in Flutter or public assets. Leave the normal generation limit at 12 requests per IP per minute. Grant the process read access to data/model and write access to the page-render cache. Verify `/api/health`, a semantic question, an original PDF page, a figure, and an AI answer before calling deployment complete.

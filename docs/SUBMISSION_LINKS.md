# Submission handoff - 14 November 2026

- Frontend: https://orbitflame.carefreehoop8.chatgpt.site/
- Project description PDF: https://orbitflame.carefreehoop8.chatgpt.site/submission/orbitflame-project-description.pdf
- Public evaluation report: https://orbitflame.carefreehoop8.chatgpt.site/submission/evaluation.html
- Independent backend: https://orbitflame.vercel.app
- Local final PDF: `output/pdf/OrbitFlame_Project_Description.pdf` (10 English pages; dedicated Research Assistant and Safety Insights pages).
- Demo slides and official NASA team/project-page URL: supplied separately by the team.

## Availability

The frontend and submission files use Sites hosting; the independent ASP.NET/Python backend runs on Vercel. The API, model, and data no longer depend on a running laptop or a temporary tunnel. The submitted frontend address is unchanged. Its runtime `api-config.json` and compiled fallback both select `https://orbitflame.vercel.app`.

The remote backend was checked for six studies, 4,259/4,259 indexed passages, ready MiniLM query embeddings, semantic FOMA retrieval, a Groq answer with validated citations, original figure rendering, and browser POST CORS. The local API was stopped for the independence check. Large source PDFs redirect directly to their original NASA downloads to respect hosted response-size limits. Free LLM provider limits still apply. No provider credentials were copied to public assets, and repository privacy was not changed.

The earlier MonsterASP host still served a placeholder when checked; it is not the active API origin.

## Carrying the documentation to a permanent host

For the separately hosted frontend, copy `output/submission/public/` into its `dist/submission/`. For single-origin ASP.NET hosting, copy the same files into the API's `wwwroot/submission/`. These files contain public NASA-source evidence, test questions, answer records, and response-bound reviews, not credentials. See `deployment/frontend-site/README.md` and `docs/DEMO_DELIVERY.md` for the build/runtime requirements.

# Submission handoff - 14 November 2026

- Frontend: https://orbitflame.carefreehoop8.chatgpt.site/
- Project description PDF: https://orbitflame.carefreehoop8.chatgpt.site/submission/orbitflame-project-description.pdf
- Public evaluation report: https://orbitflame.carefreehoop8.chatgpt.site/submission/evaluation.html
- Configured backend: https://orbitflame.runasp.net
- Local final PDF: `output/pdf/OrbitFlame_Project_Description.pdf` (10 English pages; dedicated Research Assistant and Safety Insights pages).
- Demo slides and official NASA team/project-page URL: supplied separately by the team.

## Availability

The frontend and submission files use Sites hosting, independently of the local computer. This is not a Vercel deployment. The frontend was compiled with `API_BASE_URL=https://orbitflame.runasp.net`.

At the deployment check, the backend origin still served the MonsterASP default placeholder, and `/api/health` returned HTTP 404. The complete research/AI workflow is therefore not yet verified on the public backend. Backend publication, data/embeddings availability, provider settings, and CORS must be confirmed. `backend/OrbitFlame.Api/appsettings.Production.json` permits the public API hostname and the frontend origin; it must be included in the backend deployment. No provider credentials were copied to public assets. Repository privacy was not changed.

## Carrying the documentation to a permanent host

For the separately hosted frontend, copy `output/submission/public/` into its `dist/submission/`. For single-origin ASP.NET hosting, copy the same files into the API's `wwwroot/submission/`. These files contain public NASA-source evidence, test questions, answer records, and response-bound reviews, not credentials. See `deployment/frontend-site/README.md` and `docs/DEMO_DELIVERY.md` for the build/runtime requirements.

# Submission handoff - 14 November 2026

- Frontend: https://orbitflame.carefreehoop8.chatgpt.site/
- Project description PDF: https://orbitflame.carefreehoop8.chatgpt.site/submission/orbitflame-project-description.pdf
- Public evaluation report: https://orbitflame.carefreehoop8.chatgpt.site/submission/evaluation.html
- Current temporary backend: https://fare-sent-workstation-shows.trycloudflare.com
- Permanent-backend fallback (not yet available): https://orbitflame.runasp.net
- Local final PDF: `output/pdf/OrbitFlame_Project_Description.pdf` (10 English pages; dedicated Research Assistant and Safety Insights pages).
- Demo slides and official NASA team/project-page URL: supplied separately by the team.

## Availability

The frontend and submission files use Sites hosting, independently of the local computer. This is not a Vercel deployment. The frontend supports `RUNTIME_API_CONFIG=true` and loads `api-config.json` from its own host to select the HTTPS API origin. The temporary backend uses a Cloudflare Quick Tunnel and therefore needs the local computer, API process, connector, and internet connection to remain online. The fixed frontend URL survives a backend change, but full research/AI features do not survive the temporary backend stopping.

At the deployment check, the MonsterASP origin still served its default placeholder, and `/api/health` returned HTTP 404. The local replacement was verified with 4,259/4,259 indexed passages, ready MiniLM query embeddings, a FOMA semantic query, and a Groq answer with validated citations. `backend/OrbitFlame.Api/appsettings.Production.json` permits the public API hostname and the frontend origin; it must be included in a later independent backend deployment. No provider credentials were copied to public assets. Repository privacy was not changed.

## Carrying the documentation to a permanent host

For the separately hosted frontend, copy `output/submission/public/` into its `dist/submission/`. For single-origin ASP.NET hosting, copy the same files into the API's `wwwroot/submission/`. These files contain public NASA-source evidence, test questions, answer records, and response-bound reviews, not credentials. See `deployment/frontend-site/README.md` and `docs/DEMO_DELIVERY.md` for the build/runtime requirements.

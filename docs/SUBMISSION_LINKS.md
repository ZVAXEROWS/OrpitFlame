# Submission handoff - 14 November 2026

- Interactive project: https://width-continued-finishing-perfume.trycloudflare.com/
- Project description PDF: https://width-continued-finishing-perfume.trycloudflare.com/submission/orbitflame-project-description.pdf
- Public evaluation report: https://width-continued-finishing-perfume.trycloudflare.com/submission/evaluation.html
- Local final PDF: `output/pdf/OrbitFlame_Project_Description.pdf` (10 English pages; dedicated Research Assistant and Safety Insights pages).
- Demo slides and official NASA team/project-page URL: supplied separately by the team.

## Availability

These links use a temporary Cloudflare Quick Tunnel forwarding only the project HTTP server. They are not permanent production hosting. Keep the computer awake, internet connected, API process and tunnel process running. Stopping/restarting the tunnel can invalidate the hostname. There is no uptime guarantee. The runasp.net hostname could not be deployed because no hosting credentials or publish profile were available.

Cloudflare tunnel log: `/tmp/orbitflame-tunnel.log`; local project uses port 5050. No provider credentials were copied to public assets. The GitHub repository was private when checked; its access policy was left unchanged.

## Carrying the documentation to a permanent host

After building Flutter, copy the contents of `output/submission/public/` into the published API's `wwwroot/submission/`. Keep the PDF public. These files contain public NASA-source evidence, test questions, answer records, and response-bound reviews, not credentials. See `docs/DEMO_DELIVERY.md` for the runtime/data requirements. Update the public project/PDF links everywhere when permanent hosting is ready.

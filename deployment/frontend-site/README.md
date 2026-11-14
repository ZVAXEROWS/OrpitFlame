# OrbitFlame frontend

Public frontend: https://orbitflame.carefreehoop8.chatgpt.site/

Current temporary backend origin: see `api-config.json`.
The configured permanent-backend fallback is https://orbitflame.runasp.net.
That host still serves its default placeholder as of the last check.
The temporary backend depends on the local API, Cloudflare connector, computer,
and internet connection staying online. The frontend address stays unchanged.

Build the Flutter frontend with `API_BASE_URL` set to the backend origin:

```sh
cd frontend
../.runtime/flutter/bin/flutter build web --release --dart-define=API_BASE_URL=https://orbitflame.runasp.net --dart-define=RUNTIME_API_CONFIG=true --no-pub
```

Stage `frontend/build/web/` as this site's `dist/` and copy
`output/submission/public/` into `dist/submission/`, and this directory's
`api-config.json` into `dist/api-config.json`. The optional runtime config accepts
an HTTPS API origin only, is loaded once per client, and falls back to the compiled
origin if unavailable. Update and republish it when the backend moves; the public
frontend address does not change. Publish through the existing
Sites project identified in `.openai/hosting.json`. Do not create another Site.
The site source is uploaded separately from the application repository; no
private environment settings belong in either `dist/` or the public PDF.

The backend must expose `/api/health`, `/api/investigations`, and the remaining
application routes. Deploy `appsettings.Production.json` with the backend to
allow its public hostname and this frontend's CORS origin. The backend must
also include its knowledge files, embeddings worker/model, and private provider
configuration. A frontend deployment does not deploy those backend resources.

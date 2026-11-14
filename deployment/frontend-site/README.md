# OrbitFlame frontend

Public frontend: https://orbitflame.carefreehoop8.chatgpt.site/

Backend origin: https://orbitflame.runasp.net

Build the Flutter frontend with `API_BASE_URL` set to the backend origin:

```sh
cd frontend
../.runtime/flutter/bin/flutter build web --release --dart-define=API_BASE_URL=https://orbitflame.runasp.net --no-pub
```

Stage `frontend/build/web/` as this site's `dist/` and copy
`output/submission/public/` into `dist/submission/`. Publish through the existing
Sites project identified in `.openai/hosting.json`. Do not create another Site.
The site source is uploaded separately from the application repository; no
private environment settings belong in either `dist/` or the public PDF.

The backend must expose `/api/health`, `/api/investigations`, and the remaining
application routes. Deploy `appsettings.Production.json` with the backend to
allow its public hostname and this frontend's CORS origin. The backend must
also include its knowledge files, embeddings worker/model, and private provider
configuration. A frontend deployment does not deploy those backend resources.

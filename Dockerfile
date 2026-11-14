FROM mcr.microsoft.com/dotnet/sdk:10.0-noble AS api-build
WORKDIR /src
COPY backend/ backend/
COPY data/investigations.json data/investigations.json
COPY research/data/flex_verified_sample.json research/data/flex_verified_sample.json
RUN dotnet publish backend/OrbitFlame.Api -c Release -o /out --nologo

FROM mcr.microsoft.com/dotnet/aspnet:10.0-noble
USER root
RUN apt-get update && apt-get install -y --no-install-recommends python3 python3-venv libgomp1 ca-certificates && rm -rf /var/lib/apt/lists/*
RUN python3 -m venv /opt/knowledge
COPY deployment/requirements.txt /tmp/requirements.txt
RUN /opt/knowledge/bin/pip install --no-cache-dir torch==2.15.0+cpu --index-url https://download.pytorch.org/whl/cpu && /opt/knowledge/bin/pip install --no-cache-dir -r /tmp/requirements.txt
WORKDIR /app
COPY --from=api-build /out/ api/
COPY data/manifest.json data/manifest.json
COPY data/processed/knowledge.json data/processed/knowledge.json
COPY data/processed/datasets.json data/processed/datasets.json
COPY research/sources/ research/sources/
COPY scripts/embedding_worker.py scripts/render_page.py scripts/
COPY deployment/ deployment/
RUN /opt/knowledge/bin/python deployment/prepare.py
COPY output/pdf/OrbitFlame_Project_Description.pdf api/wwwroot/submission/orbitflame-project-description.pdf
ENV Data__Root=/app/data \
    Data__Python=/opt/knowledge/bin/python \
    Data__CacheRoot=/tmp/orbitflame-cache \
    Retrieval__Python=/opt/knowledge/bin/python \
    Retrieval__Worker=/app/scripts/embedding_worker.py \
    Retrieval__ModelPath=/app/data/indexes/model \
    Groq__Model=openai/gpt-oss-120b \
    Llm__Provider=groq \
    AllowedHosts="orbitflame.vercel.app;*.vercel.app" \
    HF_HUB_OFFLINE=1 \
    TOKENIZERS_PARALLELISM=false \
    HF_HOME=/tmp/huggingface \
    DOTNET_CLI_TELEMETRY_OPTOUT=1 \
    PORT=8080
WORKDIR /app/api
EXPOSE 8080
USER app
ENTRYPOINT ["/opt/knowledge/bin/python", "/app/deployment/start.py"]

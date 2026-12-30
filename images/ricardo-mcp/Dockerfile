ARG UPSTREAM_REPO=reazndev/ricardo-mcp
ARG UPSTREAM_REF=main

FROM node:22-slim AS source
ARG UPSTREAM_REPO
ARG UPSTREAM_REF
RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates wget \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /src
ARG GITHUB_TOKEN=""
RUN if [ -n "$GITHUB_TOKEN" ]; then \
      wget -q --header="Authorization: Bearer $GITHUB_TOKEN" --tries=3 --retry-connrefused \
        "https://api.github.com/repos/${UPSTREAM_REPO}/tarball/${UPSTREAM_REF}" -O /tmp/upstream.tar.gz; \
    else \
      wget -q --tries=3 --retry-connrefused \
        "https://api.github.com/repos/${UPSTREAM_REPO}/tarball/${UPSTREAM_REF}" -O /tmp/upstream.tar.gz; \
    fi \
    && tar -xzf /tmp/upstream.tar.gz -C /src --strip-components=1 \
    && rm /tmp/upstream.tar.gz \
    && npm ci --omit=dev

FROM node:22-slim
ARG UPSTREAM_REPO
ARG UPSTREAM_REF
LABEL org.opencontainers.image.source="https://github.com/${UPSTREAM_REPO}"
LABEL org.opencontainers.image.revision="${UPSTREAM_REF}"

WORKDIR /app
COPY --from=source /src/src ./src
COPY --from=source /src/node_modules ./node_modules
COPY --from=source /src/package.json ./

ENV RICARDO_BIND=0.0.0.0
EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=5s --start-period=5s --retries=3 \
    CMD node -e "fetch('http://127.0.0.1:3000/healthz').then(r=>process.exit(r.status===204?0:1)).catch(()=>process.exit(1))"
CMD ["node", "src/http.ts"]

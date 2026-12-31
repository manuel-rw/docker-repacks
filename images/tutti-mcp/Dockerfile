ARG UPSTREAM_REPO=domwoe/tutti-mcp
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
    && npm ci \
    && npm run build

FROM node:22-slim
ARG UPSTREAM_REPO
ARG UPSTREAM_REF
LABEL org.opencontainers.image.source="https://github.com/${UPSTREAM_REPO}"
LABEL org.opencontainers.image.revision="${UPSTREAM_REF}"

WORKDIR /app
COPY --from=source /src/dist ./dist
COPY --from=source /src/node_modules ./node_modules
COPY --from=source /src/package.json ./
RUN npm install --no-save --omit=dev --global supergateway@4.5.0

ENV TUTTI_MCP_PORT=8000
EXPOSE 8000

COPY images/tutti-mcp/mcp-filter.js /app/mcp-filter.js
COPY images/tutti-mcp/entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]

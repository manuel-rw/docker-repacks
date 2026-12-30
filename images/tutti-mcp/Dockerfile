ARG UPSTREAM_REPO=domwoe/tutti-mcp
ARG UPSTREAM_REF=main

FROM node:22-slim AS source
ARG UPSTREAM_REPO
ARG UPSTREAM_REF
RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates wget \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /src
RUN wget -q "https://github.com/${UPSTREAM_REPO}/archive/${UPSTREAM_REF}.tar.gz" -O /tmp/upstream.tar.gz \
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
RUN npm install --no-save --omit=dev supergateway@4.5.0

ENV TUTTI_MCP_PORT=8000
EXPOSE 8000
CMD ["sh", "-c", ': "${TUTTI_MCP_TOKEN:?set TUTTI_MCP_TOKEN to a random secret}" && exec supergateway --stdio "node /app/dist/mcp.js" --port "$TUTTI_MCP_PORT" --outputTransport streamableHttp --apiKey "$TUTTI_MCP_TOKEN"']

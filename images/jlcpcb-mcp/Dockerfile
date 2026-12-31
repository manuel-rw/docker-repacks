ARG UPSTREAM_REPO=mageoch/JLCPCB-MCP-Server
ARG UPSTREAM_REF=main

FROM python:3.12-slim-bookworm AS source
ARG UPSTREAM_REPO
ARG UPSTREAM_REF
ARG GITHUB_TOKEN=""
RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates wget \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /src
RUN if [ -n "$GITHUB_TOKEN" ]; then \
      wget -q --header="Authorization: Bearer $GITHUB_TOKEN" --tries=3 --retry-connrefused \
        "https://api.github.com/repos/${UPSTREAM_REPO}/tarball/${UPSTREAM_REF}" -O /tmp/upstream.tar.gz; \
    else \
      wget -q --tries=3 --retry-connrefused \
        "https://api.github.com/repos/${UPSTREAM_REPO}/tarball/${UPSTREAM_REF}" -O /tmp/upstream.tar.gz; \
    fi \
    && tar -xzf /tmp/upstream.tar.gz -C /src --strip-components=1 \
    && rm /tmp/upstream.tar.gz \
    && sed -i 's|_LOG_FILE = Path(__file__).parent.parent / "data" / "jlcpcb_mcp.log"|_LOG_FILE = Path(os.environ.get("JLCPCB_LOG_DIR", "/data")) / "jlcpcb_mcp.log"|' /src/jlcpcb_mcp/server.py

FROM node:22-slim AS supergateway
RUN npm install --omit=dev --global supergateway@4.5.0

FROM python:3.12-slim-bookworm
ARG UPSTREAM_REPO
ARG UPSTREAM_REF
LABEL org.opencontainers.image.source="https://github.com/${UPSTREAM_REPO}"
LABEL org.opencontainers.image.revision="${UPSTREAM_REF}"

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PIP_NO_CACHE_DIR=1

WORKDIR /app
RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates libstdc++6 \
    && rm -rf /var/lib/apt/lists/*

COPY --from=supergateway /usr/local/bin/node /usr/local/bin/node
COPY --from=supergateway /usr/local/lib/node_modules/supergateway /usr/local/lib/node_modules/supergateway

COPY --from=ghcr.io/astral-sh/uv:latest /uv /usr/local/bin/uv
COPY --from=source /src/pyproject.toml /src/uv.lock ./
RUN uv export --locked --no-dev --no-emit-project --no-cache -o /tmp/requirements.txt \
    && pip install --require-hashes -r /tmp/requirements.txt \
    && rm /tmp/requirements.txt

COPY --from=source /src/README.md ./
COPY --from=source /src/jlcpcb_mcp ./jlcpcb_mcp
RUN pip install --no-deps . && pip check

RUN useradd --system --uid 10001 --create-home --shell /usr/sbin/nologin mcp \
    && mkdir -p /data \
    && chown mcp:mcp /data

ENV JLCPCB_DB_PATH=/data/lcsc_parts.db \
    JLCPCB_LOG_DIR=/data
VOLUME ["/data"]

COPY images/jlcpcb-mcp/mcp-filter.js /app/mcp-filter.js
COPY images/jlcpcb-mcp/entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

USER mcp
EXPOSE 8000
# supergateway answers 401 without a token; anything else means it is down.
HEALTHCHECK --interval=30s --timeout=10s --start-period=45s --retries=3 \
    CMD python -c "import urllib.request,urllib.error,sys; exec('try:\n    urllib.request.urlopen(\"http://127.0.0.1:8000/mcp\", timeout=5)\n    sys.exit(0)\nexcept urllib.error.HTTPError as e:\n    sys.exit(0 if e.code == 401 else 1)\nexcept Exception:\n    sys.exit(1)')"

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]

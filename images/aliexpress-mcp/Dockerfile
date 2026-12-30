ARG UPSTREAM_REPO=jnslmk/aliexpress-mcp
ARG UPSTREAM_REF=main

FROM python:3.12-slim-bookworm AS source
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
    && rm /tmp/upstream.tar.gz

FROM python:3.12-slim-bookworm AS obscura
# Official v0.2.6 render-enabled stealth release (commit 8534b401898ed17b62f69bdc3d5eb186bffb0d60).
# The SHAs below are the upstream-published SHA-256 checksums of the release
# tarballs; they pin the downloaded browser binary and fail the build if it changes.
RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates curl \
    && rm -rf /var/lib/apt/lists/* \
    && case "$(dpkg --print-architecture)" in \
         amd64) arch=x86_64; sha=ac8057374ec1b5cabb78ea2d08b2ed890d21d156a42b1ac23357fd049edc08c5 ;; \
         arm64) arch=aarch64; sha=403b4c8e3bcf777748a870fbb32c9281e997a6c30c5f8377c17305287fc3811f ;; \
         *) echo "Unsupported Obscura architecture" >&2; exit 1 ;; \
       esac \
    && curl --fail --location --proto '=https' --tlsv1.2 \
         "https://github.com/h4ckf0r0day/obscura/releases/download/v0.2.6/obscura-${arch}-linux-stealth.tar.gz" \
         --output /tmp/obscura.tar.gz \
    && echo "$sha  /tmp/obscura.tar.gz" | sha256sum --check --strict \
    && mkdir /opt/obscura \
    && tar -xzf /tmp/obscura.tar.gz -C /opt/obscura obscura obscura-worker \
    && chmod 755 /opt/obscura/obscura /opt/obscura/obscura-worker \
    && rm /tmp/obscura.tar.gz

FROM node:22-slim AS supergateway
RUN npm install --omit=dev --global supergateway@4.5.0

FROM python:3.12-slim-bookworm
ARG UPSTREAM_REPO
ARG UPSTREAM_REF
LABEL org.opencontainers.image.source="https://github.com/${UPSTREAM_REPO}"
LABEL org.opencontainers.image.revision="${UPSTREAM_REF}"

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PIP_NO_CACHE_DIR=1 \
    AE_REGION=DE \
    AE_CURRENCY=EUR \
    AE_LOCALE=de_DE

WORKDIR /app

# Obscura needs libstdc++ (also covers the copied Node.js binary).
RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates libstdc++6 \
    && rm -rf /var/lib/apt/lists/*

COPY --from=obscura /opt/obscura /opt/obscura
COPY --from=supergateway /usr/local/bin/node /usr/local/bin/node
COPY --from=supergateway /usr/local/lib/node_modules/supergateway /usr/local/lib/node_modules/supergateway

COPY --from=ghcr.io/astral-sh/uv:latest /uv /usr/local/bin/uv
COPY --from=source /src/pyproject.toml /src/uv.lock ./
RUN uv export --locked --no-dev --no-emit-project --no-cache -o /tmp/requirements.txt \
    && pip install --require-hashes -r /tmp/requirements.txt \
    && rm /tmp/requirements.txt

COPY --from=source /src/README.md ./
COPY --from=source /src/aliexpress_mcp ./aliexpress_mcp
RUN pip install --no-deps . && pip check

RUN useradd --system --uid 10001 --create-home --shell /usr/sbin/nologin mcp

COPY images/aliexpress-mcp/entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

USER mcp
EXPOSE 8000
# supergateway answers 401 without a token; anything else means it is down.
HEALTHCHECK --interval=30s --timeout=10s --start-period=45s --retries=3 \
    CMD python -c "import urllib.request,urllib.error,sys; exec('try:\n    urllib.request.urlopen(\"http://127.0.0.1:8000/mcp\", timeout=5)\n    sys.exit(0)\nexcept urllib.error.HTTPError as e:\n    sys.exit(0 if e.code == 401 else 1)\nexcept Exception:\n    sys.exit(1)')"

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]

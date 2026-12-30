ARG UPSTREAM_REPO=WB2024/Essentia-to-Metadata
ARG UPSTREAM_REF=main

FROM python:3.10-slim AS source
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

FROM python:3.10-slim
ARG UPSTREAM_REPO
ARG UPSTREAM_REF
LABEL org.opencontainers.image.source="https://github.com/${UPSTREAM_REPO}"
LABEL org.opencontainers.image.revision="${UPSTREAM_REF}"

RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential \
        libfftw3-dev \
        libavcodec-dev \
        libavformat-dev \
        libavutil-dev \
        libswresample-dev \
        libsamplerate0-dev \
        libtag1-dev \
        libchromaprint-dev \
        libyaml-dev \
        wget \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY --from=ghcr.io/astral-sh/uv:latest /uv /usr/local/bin/uv

COPY --from=source /src/requirements.txt ./
COPY --from=source /src/download_models.sh ./
COPY --from=source /src/tag_music.py /src/docker-entrypoint.py ./

RUN uv pip install --system --no-cache essentia-tensorflow \
    && grep -v '^essentia-tensorflow' requirements.txt > /tmp/requirements.txt \
    && uv pip install --system --no-cache -r /tmp/requirements.txt

ENV HOME=/app
RUN sed -i 's/\r$//' download_models.sh && bash download_models.sh

ENV TF_CPP_MIN_LOG_LEVEL=3
ENV MODEL_DIR=/app/essentia_models

VOLUME ["/music"]

COPY images/essentia-to-metadata/entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]

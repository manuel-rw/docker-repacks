#!/usr/bin/env bash
# Long-running MCP server: wraps the upstream stdio server with supergateway
# to expose Streamable HTTP with bearer-token auth. Extra CLI args passed to
# `docker run` are appended as-is.
set -euo pipefail

: "${TUTTI_MCP_TOKEN:?set TUTTI_MCP_TOKEN to a random secret (openssl rand -hex 32)}"

exec supergateway \
  --stdio "node /app/mcp-filter.js node /app/dist/mcp.js" \
  --port "${TUTTI_MCP_PORT:-8000}" \
  --outputTransport streamableHttp \
  --stateful \
  --apiKey "$TUTTI_MCP_TOKEN" \
  "$@"

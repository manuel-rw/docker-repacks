#!/usr/bin/env bash
# Long-running MCP server: upstream aliexpress-mcp runs in stdio mode and is
# wrapped by supergateway to expose Streamable HTTP with bearer-token auth.
set -euo pipefail

: "${ALIEXPRESS_MCP_TOKEN:?set ALIEXPRESS_MCP_TOKEN to a random secret (openssl rand -hex 32)}"

export MCP_TRANSPORT=stdio

exec node /usr/local/lib/node_modules/supergateway/dist/index.js \
  --stdio "aliexpress-mcp" \
  --port "${ALIEXPRESS_MCP_PORT:-8000}" \
  --outputTransport streamableHttp \
  --apiKey "$ALIEXPRESS_MCP_TOKEN"

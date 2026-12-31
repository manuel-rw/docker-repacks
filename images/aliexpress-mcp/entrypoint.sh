#!/usr/bin/env bash
# Long-running MCP server: upstream aliexpress-mcp runs in stdio mode and is
# wrapped by supergateway to expose Streamable HTTP with bearer-token auth.
set -euo pipefail

: "${ALIEXPRESS_MCP_TOKEN:?set ALIEXPRESS_MCP_TOKEN to a random secret (openssl rand -hex 32)}"

export MCP_TRANSPORT=stdio

# Upstream market defaults; override any of them (or any other AE_*/MCP_* var
# from the upstream .env.example) via docker run -e / compose environment.
export AE_REGION="${AE_REGION:-DE}"
export AE_CURRENCY="${AE_CURRENCY:-EUR}"
export AE_LOCALE="${AE_LOCALE:-de_DE}"

exec node /usr/local/lib/node_modules/supergateway/dist/index.js \
  --stdio "node /app/mcp-filter.js aliexpress-mcp" \
  --port "${ALIEXPRESS_MCP_PORT:-8000}" \
  --outputTransport streamableHttp \
  --stateful \
  --apiKey "$ALIEXPRESS_MCP_TOKEN"

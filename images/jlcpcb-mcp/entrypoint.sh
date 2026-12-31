#!/usr/bin/env bash
# Long-running MCP server: upstream jlcpcb-mcp runs in stdio mode (FastMCP
# default) and is wrapped by supergateway to expose Streamable HTTP with
# bearer-token auth.
set -euo pipefail

: "${JLCPCB_MCP_TOKEN:?set JLCPCB_MCP_TOKEN to a random secret (openssl rand -hex 32)}"
: "${JLCPCB_APP_ID:?set JLCPCB_APP_ID from the JLCPCB developer portal}"
: "${JLCPCB_API_KEY:?set JLCPCB_API_KEY from the JLCPCB developer portal}"
: "${JLCPCB_API_SECRET:?set JLCPCB_API_SECRET from the JLCPCB developer portal}"

exec node /usr/local/lib/node_modules/supergateway/dist/index.js \
  --stdio "node /app/mcp-filter.js jlcpcb-mcp" \
  --port "${JLCPCB_MCP_PORT:-8000}" \
  --outputTransport streamableHttp \
  --stateful \
  --apiKey "$JLCPCB_MCP_TOKEN"

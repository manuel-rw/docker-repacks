#!/usr/bin/env bash
# Long-running MCP server: upstream aliexpress-mcp (streamable HTTP, no auth)
# runs on loopback :8001 behind the bearer-token gate in gate.py on :8000.
set -euo pipefail

: "${ALIEXPRESS_MCP_TOKEN:?set ALIEXPRESS_MCP_TOKEN to a random secret (openssl rand -hex 32)}"

export MCP_TRANSPORT=http
export MCP_HOST=127.0.0.1
export MCP_PORT=8001

aliexpress-mcp &
server_pid=$!
trap 'kill "$server_pid" 2>/dev/null || true' TERM INT

python /app/gate.py

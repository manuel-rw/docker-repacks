# jlcpcb-mcp

Repack of [mageoch/JLCPCB-MCP-Server](https://github.com/mageoch/JLCPCB-MCP-Server), an MCP server for searching JLCPCB/LCSC components via the official JLCPCB API. The upstream server is stdio-only (FastMCP default), so this image wraps it with [supergateway](https://www.npmjs.com/package/supergateway) to expose Streamable HTTP with bearer-token auth — same pattern as `tutti-mcp` and `aliexpress-mcp`.

## Run

```bash
docker run -d --name jlcpcb-mcp \
  -p 127.0.0.1:8000:8000 \
  -v jlcpcb-data:/data \
  -e JLCPCB_MCP_TOKEN="$(openssl rand -hex 32)" \
  -e JLCPCB_APP_ID=... -e JLCPCB_API_KEY=... -e JLCPCB_API_SECRET=... \
  ghcr.io/manuel-rw/docker-repacks/jlcpcb-mcp:latest
```

## Environment

| Variable | Required | Description |
| --- | --- | --- |
| `JLCPCB_MCP_TOKEN` | yes | Bearer token MCP clients must send. Generate with `openssl rand -hex 32`. The container refuses to start without it. |
| `JLCPCB_APP_ID` / `JLCPCB_API_KEY` / `JLCPCB_API_SECRET` | yes | JLCPCB developer-portal credentials used by the upstream API client. The container refuses to start without them. |
| `JLCPCB_MCP_PORT` | no | Listen port inside the container (default `8000`). |
| `JLCPCB_DB_PATH` | no | SQLite cache path (default `/data/lcsc_parts.db`, persisted via the `/data` volume). |
| `JLCPCB_LOG_DIR` | no | Log directory (default `/data`, writable volume). The image patches upstream so the log file no longer defaults to the read-only site-packages dir. |
| `JLCPCB_CACHE_TTL_HOURS` / `JLCPCB_MEMBERSHIP_TTL_HOURS` | no | Upstream cache TTLs (defaults `6` / `24`). |

## MCP endpoint

Connect MCP clients to `http://<host>:8000/mcp` with header `Authorization: Bearer $JLCPCB_MCP_TOKEN` (or the `?apiKey=` query parameter). Publish the port on loopback only and put an HTTPS reverse proxy in front for remote access.

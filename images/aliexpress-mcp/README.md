# aliexpress-mcp

Repack of [jnslmk/aliexpress-mcp](https://github.com/jnslmk/aliexpress-mcp), a self-hosted MCP server for AliExpress product search (no AliExpress API key needed). The upstream server is run in stdio mode and wrapped with [supergateway](https://www.npmjs.com/package/supergateway) to expose Streamable HTTP with bearer-token auth — same pattern as `tutti-mcp`.

## Run

```bash
docker run -d --name aliexpress-mcp \
  -p 127.0.0.1:8000:8000 \
  -e ALIEXPRESS_MCP_TOKEN="$(openssl rand -hex 32)" \
  ghcr.io/manuel-rw/docker-repacks/aliexpress-mcp:latest
```

## Environment

| Variable | Required | Description |
| --- | --- | --- |
| `ALIEXPRESS_MCP_TOKEN` | yes | Bearer token clients must send. Generate with `openssl rand -hex 32`. The container refuses to start without it. |
| `ALIEXPRESS_MCP_PORT` | no | Listen port inside the container (default `8000`). |
| `AE_REGION` / `AE_CURRENCY` / `AE_LOCALE` | no | Target market. Defaults `DE` / `EUR` / `de_DE`, set in the entrypoint — override via compose `environment:`. |
| `AE_BROWSER_ENABLED` | no | Browser transport for product detail (default `true`, uses the pinned Obscura binary bundled in the image). Set `false` for a browser-less run. |

All other upstream env vars from its `.env.example` (`AE_IMPERSONATE`, `AE_BROWSER_TIMEOUT_MS`, `AE_TIMEZONE`, `AE_VIEWPORT_*`, `LOG_LEVEL`, ...) pass through to the server unchanged when set via `docker run -e` / compose `environment:`.

## MCP endpoint

Connect MCP clients to `http://<host>:8000/mcp` with header `Authorization: Bearer $ALIEXPRESS_MCP_TOKEN` (or the `?apiKey=` query parameter). Publish the port on loopback only and put an HTTPS reverse proxy in front for remote access.

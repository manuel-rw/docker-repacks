# aliexpress-mcp

Repack of [jnslmk/aliexpress-mcp](https://github.com/jnslmk/aliexpress-mcp), a self-hosted MCP server for AliExpress product search (no AliExpress API key needed). Upstream speaks streamable HTTP on `:8000/mcp` but has no authentication, so this image runs the server on loopback `:8001` behind `gate.py`, a bearer-token gate on `:8000`.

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
| `AE_REGION` / `AE_CURRENCY` / `AE_LOCALE` | no | Target market (default `DE` / `EUR` / `de_DE`). |
| `AE_BROWSER_ENABLED` | no | Browser transport for product detail (default `true`, uses the pinned Obscura binary bundled in the image). Set `false` for a browser-less, smaller-footprint run. |

## MCP endpoint

Connect MCP clients to `http://<host>:8000/mcp` with header `Authorization: Bearer $ALIEXPRESS_MCP_TOKEN`. Publish the port on loopback only and put an HTTPS reverse proxy in front for remote access; forward only `/mcp` and preserve the `Authorization` header. `GET /healthz` is unauthenticated and used by the image healthcheck — keep it internal.

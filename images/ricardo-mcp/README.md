# ricardo-mcp

Repack of [reazndev/ricardo-mcp](https://github.com/reazndev/ricardo-mcp), a read-only MCP server for searching ricardo.ch listings. Upstream ships its own Streamable HTTP server with bearer-token auth, so this image runs it directly on Node.js 22.18+ (native TypeScript support).

## Run

```bash
docker run -d --name ricardo-mcp \
  -p 127.0.0.1:3000:3000 \
  -e RICARDO_MCP_TOKEN="$(openssl rand -hex 32)" \
  ghcr.io/manuel-rw/docker-repacks/ricardo-mcp:latest
```

## Environment

| Variable | Required | Description |
| --- | --- | --- |
| `RICARDO_MCP_TOKEN` | yes | Bearer token clients must send, 32-256 chars (`[A-Za-z0-9_-]`). Generate with `openssl rand -hex 32`. The container refuses to start without a valid token. |
| `RICARDO_BIND` | no | Bind address (default `0.0.0.0` in this image; upstream default is `127.0.0.1`). |

## MCP endpoint

Connect MCP clients to `http://<host>:3000/mcp` with header `Authorization: Bearer $RICARDO_MCP_TOKEN`. Publish the port on loopback only and put an HTTPS reverse proxy in front for remote access; forward only `/mcp` and preserve the `Authorization` header. `GET /healthz` is unauthenticated and used by the image healthcheck — keep it internal.

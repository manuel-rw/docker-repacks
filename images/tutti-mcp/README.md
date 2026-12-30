# tutti-mcp

Repack of [domwoe/tutti-mcp](https://github.com/domwoe/tutti-mcp), a read-only MCP server for searching tutti.ch Swiss classifieds. The upstream server speaks stdio only, so this image wraps it with [supergateway](https://www.npmjs.com/package/supergateway) to expose Streamable HTTP with bearer-token auth.

## Run

```bash
docker run -d --name tutti-mcp \
  -p 127.0.0.1:8000:8000 \
  -e TUTTI_MCP_TOKEN="$(openssl rand -hex 32)" \
  ghcr.io/manuel-rw/docker-repacks/tutti-mcp:latest
```

## Environment

| Variable | Required | Description |
| --- | --- | --- |
| `TUTTI_MCP_TOKEN` | yes | Bearer token clients must send. Generate with `openssl rand -hex 32`. |
| `TUTTI_MCP_PORT` | no | Listen port inside the container (default `8000`). |

## MCP endpoint

Connect MCP clients to `http://<host>:8000/mcp` with header `Authorization: Bearer $TUTTI_MCP_TOKEN` (or the `?apiKey=` query parameter). Publish the port on loopback only and put an HTTPS reverse proxy in front for remote access.

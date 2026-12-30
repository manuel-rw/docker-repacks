"""Bearer-token gate in front of the upstream aliexpress-mcp HTTP server.

The upstream server has no auth, so it binds to loopback inside the container
and this gate on :8000 requires `Authorization: Bearer $ALIEXPRESS_MCP_TOKEN`
for everything except the unauthenticated GET /healthz probe.
"""

import hmac
import os
import urllib.error
import urllib.request
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

TOKEN = os.environ.get("ALIEXPRESS_MCP_TOKEN", "")
UPSTREAM = os.environ.get("ALIEXPRESS_UPSTREAM", "http://127.0.0.1:8001")
HOP_BY_HOP = {"connection", "keep-alive", "transfer-encoding", "content-length", "host"}


class Gate(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    def _authorized(self):
        supplied = self.headers.get("Authorization", "")
        return hmac.compare_digest(supplied, "Bearer " + TOKEN)

    def _deny(self, status, message, extra_headers=None):
        payload = ('{"error": "%s"}' % message).encode()
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(payload)))
        for name, value in (extra_headers or {}).items():
            self.send_header(name, value)
        self.end_headers()
        self.wfile.write(payload)

    def _proxy(self):
        if self.path == "/healthz" and self.command == "GET":
            pass
        elif not self._authorized():
            self._deny(401, "A valid bearer token is required.",
                       {"WWW-Authenticate": 'Bearer realm="aliexpress-mcp"'})
            return
        length = int(self.headers.get("Content-Length") or 0)
        body = self.rfile.read(length) if length else None
        req = urllib.request.Request(UPSTREAM + self.path, data=body, method=self.command)
        for name, value in self.headers.items():
            if name.lower() not in HOP_BY_HOP:
                req.add_header(name, value)
        try:
            with urllib.request.urlopen(req, timeout=60) as resp:
                payload = resp.read()
                self.send_response(resp.status)
                for name, value in resp.headers.items():
                    if name.lower() not in HOP_BY_HOP:
                        self.send_header(name, value)
                self.send_header("Content-Length", str(len(payload)))
                self.end_headers()
                self.wfile.write(payload)
        except urllib.error.HTTPError as exc:
            payload = exc.read()
            self.send_response(exc.code)
            self.send_header("Content-Type", exc.headers.get("Content-Type", "application/json"))
            self.send_header("Content-Length", str(len(payload)))
            self.end_headers()
            self.wfile.write(payload)
        except Exception:
            self._deny(502, "Bad gateway")

    do_GET = do_POST = do_PUT = do_PATCH = do_DELETE = _proxy

    def log_message(self, *args):
        pass


if __name__ == "__main__":
    if not TOKEN:
        raise SystemExit("ALIEXPRESS_MCP_TOKEN is required")
    ThreadingHTTPServer(("0.0.0.0", 8000), Gate).serve_forever()

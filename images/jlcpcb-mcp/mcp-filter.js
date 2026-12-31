#!/usr/bin/env node
// Stdio shim between supergateway and the MCP child process.
//
// supergateway 4.5.0 in --stateful mode forwards every client JSON-RPC method
// to the child, including 2026-07-28 methods like server/discover that
// legacy servers (FastMCP) reject with validation errors. This shim answers
// non-standard methods itself with -32601 "Method not found" (so clients fall
// back to legacy MCP) and only forwards standard MCP methods/notifications.

import { spawn } from 'node:child_process';

const ALLOWED_METHODS = new Set([
  'initialize',
  'ping',
  'tools/list',
  'tools/call',
  'resources/list',
  'resources/read',
  'resources/subscribe',
  'resources/unsubscribe',
  'prompts/list',
  'prompts/get',
  'logging/setLevel',
  'completion/complete',
  'roots/list',
  'sampling/createMessage',
  'elicitation/create',
]);

const isAllowed = (method) =>
  ALLOWED_METHODS.has(method) || method.startsWith('notifications/');

const cmd = process.argv.slice(2);
if (cmd.length === 0) {
  console.error('usage: mcp-filter.js <command> [args...]');
  process.exit(2);
}
const child = spawn(cmd[0], cmd.slice(1), { stdio: ['pipe', 'pipe', 'inherit'] });

let buf = '';
process.stdin.on('data', (chunk) => {
  buf += chunk;
  let idx;
  while ((idx = buf.indexOf('\n')) >= 0) {
    const line = buf.slice(0, idx).trim();
    buf = buf.slice(idx + 1);
    if (!line) continue;
    let msg;
    try {
      msg = JSON.parse(line);
    } catch {
      child.stdin.write(line + '\n');
      continue;
    }
    if (msg && typeof msg.method === 'string' && !isAllowed(msg.method)) {
      if ('id' in msg) {
        process.stdout.write(
          JSON.stringify({
            jsonrpc: '2.0',
            id: msg.id,
            error: { code: -32601, message: `Method not found: ${msg.method}` },
          }) + '\n',
        );
      }
      // notifications get no response; drop them
    } else {
      child.stdin.write(JSON.stringify(msg) + '\n');
    }
  }
});

child.stdout.on('data', (chunk) => process.stdout.write(chunk));
process.stdin.on('end', () => child.stdin.end());
child.on('exit', (code, signal) => process.exit(code ?? (signal ? 1 : 0)));

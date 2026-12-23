# Changelog

## 0.3.0

Read against the MCP specification and JSON-RPC 2.0:

- Speaks 2026-07-28: requests that carry their version in `_meta`, and `server/discover`.
- `initialize` answers the version the client asks for (2024-11-05 to 2025-11-25) instead of
  always the same one. `PROTOCOL_VERSION` is now the newest; `LEGACY_VERSION` is the newest with
  a handshake.
- Refuses a `null` or fractional `id`, a missing `jsonrpc`, parameters that aren't an object and
  made-up cursors. Responses are no longer answered. Batches are.
- A schema written on several lines no longer breaks the line framing.

## 0.2.0

- `client_config`: the settings Claude Code, OpenCode and Cursor need to start a server.

## 0.1.0

First version: stdio server with tools.

# Changelog

## 0.4.6

For Blood 0.0.26. It does the same as 0.4.5, which is the one for Blood 0.0.23.

## 0.4.5

For Blood 0.0.23. It does the same as 0.4.4, which is the one for Blood 0.0.19.

## 0.4.4

- A message that is too long gets an error as its answer. Before, the server ended without a word.

## 0.4.3

For Blood 0.0.23. It does the same as 0.4.2, which is the one for Blood 0.0.19.

## 0.4.2

- The README says what stdio and HTTP mean here, and what is left to you. The code is the same.

## 0.4.1

- `serve` and `handle` acknowledge `subscriptions/listen`. They left the client waiting.

## 0.4.0

The rest of the 2026-07-28 specification for servers. `Tools`, `handle` and `serve` stay as they were.

- `serve_all` and `handle_all`, with resources, templates, prompts and completions.
- Tools that answer with images, audio, links, embedded resources and structured data, with titles,
  annotations, icons and output schemas.
- `subscriptions/listen` and `changed`, progress, lists in pages, and asking the client for input.
- `http_answer`: the Streamable HTTP transport, with its checks of `Origin` and of the headers.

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

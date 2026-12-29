<p align="center"><img src=".github/header.svg" alt="blood-mcp: Model Context Protocol servers, over stdio and HTTP" width="100%"></p>

# blood-mcp

[![CI](https://github.com/msalexms/blood-mcp/actions/workflows/test.yml/badge.svg?branch=main)](https://github.com/msalexms/blood-mcp/actions/workflows/test.yml) [![Release](https://img.shields.io/github/v/release/msalexms/blood-mcp?color=d3202f)](https://github.com/msalexms/blood-mcp/releases) ![Blood 0.0.23](https://img.shields.io/badge/Blood-0.0.23-d3202f) ![Platforms: Linux, Windows](https://img.shields.io/badge/platform-Linux%20%7C%20Windows-grey) [![Licence: MIT](https://img.shields.io/badge/licence-MIT-grey)](LICENSE)
[![BloodPkg](https://bloodpkg.org/badge/msalexms/blood-mcp.svg)](https://bloodpkg.org/pkg/msalexms/blood-mcp/)

**A [Model Context Protocol](https://modelcontextprotocol.io) server library for Blood, written from the specification.**

You write what the server offers; it speaks the protocol, over stdio or Streamable HTTP. It runs no
other program, links no C library and has no dependencies.

Requires Blood 0.0.23. With Blood 0.0.19, use [`v0.4.4`](https://github.com/msalexms/blood-mcp/tree/v0.4.4). Blood is pre-alpha, so expect this library to change with it.

## Features

- A text-tool server takes one layer and a call to `serve`.
- Tools that answer with text, images, audio, links, embedded resources or structured data.
- Resources, resource templates, prompts, completions, subscriptions, progress and paged lists.
- Asking the client for input, a model sample or its roots (`InputNeeded`).
- Current revision (2026-07-28) and the four earlier ones with an `initialize` handshake.
- `http_answer` for Streamable HTTP without the sockets, so it fits in any HTTP server.
- `client_config` prints the settings that make Claude Code, OpenCode or Cursor start your server.

## Install

In your `package.blood`:

```blood
deps: [
    Dep { name: "mcp", source: .Git { url: "https://github.com/msalexms/blood-mcp", tag: "v0.4.5" }, caps: [.Stdio] }
]
```

Then run `blood pkg lock`.

## Quick start

```blood
layer Mine(): mcp.Tools {
    fn list() -> Vec<mcp.Tool> {
        [mcp.Tool { name: "hello", description: "Greets", input_schema: "{\"type\":\"object\"}" }]
    }
    fn call(_name: str, _arguments: str) -> str fails { mcp.ToolError } {
        "hello"
    }
}

pub fn main() -> u8 {
    provide { std.sys.Host, Mine() } {
        try { mcp.serve("mine", "1.0.0")? } catch { std.sys.IoError { .. } => return 1 }
    }
    0
}
```

Arguments arrive as JSON text; read them with `std.json`.

## Guide

### Transports

MCP defines two ways for a client to reach a server, and both are written here:

- **stdio**: the client starts your program and they talk through its standard input and output.
- **Streamable HTTP**: `http_answer(request, about, origins)` takes the request your HTTP server read
  and gives the status, headers and body to send back. The socket is yours. A request with an `Origin`
  that isn't in `origins` gets 403. Listen on 127.0.0.1 unless you check who the client is.

### Beyond text tools

`serve` is the short way. For the rest, provide these services and call `serve_all(about)`:

| Service | What you write | If you don't offer it |
| --- | --- | --- |
| `Toolbox` | tools that answer with images, audio, files or data, or ask the client for input | `Toolbox.None()` |
| `Resources` | a list, templates and `read` | `Resources.None()` |
| `Prompts` | a list and `get` | `Prompts.None()` |
| `Completions` | values for an argument being typed | `Completions.None()` |
| `Session` | nothing: use `Session.Stdio()` | |

With your own `layer MyTools(): mcp.Toolbox` and `layer MyResources(): mcp.Resources`:

```blood
let about = mcp.About { name: "mine", version: "1.0.0", resources: true, changes: true }
provide { std.sys.Host, mcp.Session.Stdio(), MyTools(), MyResources(), mcp.Prompts.None(), mcp.Completions.None() } {
    try { mcp.serve_all(about)? } catch { std.sys.IoError { .. } => return 1 }
}
```

- `progress(ask, done, total, message)` tells the client how far a call has got.
- `changed(mcp.Change.Tools)` tells the clients that subscribed.
- `fail mcp.InputNeeded { requests, state }` asks the user or the model something; the client calls
  again with the answer in `ask.responses`. `state` comes back from the client, which could have
  changed it.
- `Resources.read` gets any URI the client sends: check it before you open anything.

## API

| Name | What it is |
| --- | --- |
| `serve(name, version)` | a stdio server with the tools of `Tools` |
| `serve_all(about)` | a stdio server with everything `About` declares |
| `handle`, `handle_all` | answer one message, for your own transport |
| `http_answer(request, about, origins)` | Streamable HTTP; `sse_event`, `notification` and `goodbye` for subscriptions |
| `About`, `Tool`, `Resource`, `Template`, `Prompt` | what the server is and offers |
| `Answer`, `Content`, `text`, `image`, `audio`, `blob` | what it answers with |
| `ToolError`, `Refused`, `Broken`, `InputNeeded` | what a call fails with |
| `progress`, `changed` | messages the server sends by itself |
| `client_config(client, name, command)` | settings for a client |

## Platforms

Linux and Windows. Every change is tested on Linux, with the example above over stdio.

## Standards

| Document | What is covered |
| --- | --- |
| [MCP 2026-07-28](https://modelcontextprotocol.io/specification/2026-07-28) | what a server does, over stdio and Streamable HTTP, but for what is below |
| MCP 2024-11-05, 2025-03-26, 2025-06-18, 2025-11-25 | the same after an `initialize` handshake, `ping`, `resources/subscribe` and batches. Over HTTP, Streamable HTTP from 2025-03-26 on, not the older HTTP+SSE |
| [JSON-RPC 2.0](https://www.jsonrpc.org/specification) | requests, notifications, batches and error codes |

Not covered:

- Logging, which 2026-07-28 deprecates and tells new servers not to adopt; authorization, which is
  for your HTTP server; and the optional extensions.
- For older clients, asking for input, and over HTTP sessions and the `GET` stream, which are optional.
- `inputSchema` and `outputSchema` are sent, not checked: a tool gets the arguments as they came, and
  should fail with a `ToolError` that says what is wrong with them.

## Limits

- Requests are answered one at a time, so by the time a cancellation is read there is nothing to
  cancel but subscriptions.
- Over stdio, a message longer than 4 MiB ends the server.
- A completion gives the client 100 values at most.

## Development

```sh
blood test
```

## Related

- [blood-agent](https://github.com/msalexms/blood-agent): its client side lets an MCP server drive the terminals of an app.

## Licence

MIT, see [LICENSE](LICENSE).

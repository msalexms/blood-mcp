# blood-mcp

A [Model Context Protocol](https://modelcontextprotocol.io) server library for
[Blood](https://github.com/anomalyco/blood), over stdio. You write the tools; it does the
handshake, `tools/list`, `tools/call`, errors and notifications.

```
Dep { name: "mcp", source: .Git { url: "https://github.com/OWNER/blood-mcp", tag: "v0.3.0" } }
```

```
layer mcp.Tools.Mine(): mcp.Tools {
    fn list() -> Vec<mcp.Tool> {
        [mcp.Tool { name: "hello", description: "Greets", input_schema: "{\"type\":\"object\"}" }]
    }
    fn call(_name: str, _arguments: str) -> str fails { mcp.ToolError } {
        "hello"
    }
}

pub fn main() -> u8 {
    provide { std.sys.Host, mcp.Tools.Mine() } {
        try { mcp.serve("mine", "1.0.0")? } catch { std.sys.IoError { .. } => return 1 }
    }
    0
}
```

Arguments arrive as JSON text; read them with `std.json`. Tools only: no resources or prompts.

`client_config(client, name, command)` gives the settings that make Claude Code, OpenCode or Cursor
start your server.

## Standards

| Document | What is covered |
| --- | --- |
| [MCP 2026-07-28](https://modelcontextprotocol.io/specification/2026-07-28) | stdio transport, per-request `_meta`, `server/discover`, `tools/list`, `tools/call` |
| MCP 2024-11-05, 2025-03-26, 2025-06-18, 2025-11-25 | the same tools after an `initialize` handshake, `ping`, and batches |
| [JSON-RPC 2.0](https://www.jsonrpc.org/specification) | requests, notifications, batches and error codes |

Not covered: the HTTP transport, resources, prompts, subscriptions, progress, cancellation (calls
run one at a time, so there is nothing to cancel by the time it is read) and asking the client for
more input. `inputSchema` is sent, not checked: your tool gets the arguments as they came and
should fail with a `ToolError` that says what is wrong with them.

`blood test` runs the tests. MIT license.

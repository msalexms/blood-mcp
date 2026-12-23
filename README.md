# blood-mcp

A [Model Context Protocol](https://modelcontextprotocol.io) server library for
[Blood](https://github.com/anomalyco/blood), over stdio. You write the tools; it does the
handshake, `tools/list`, `tools/call`, errors and notifications.

```
Dep { name: "mcp", source: .Git { url: "https://github.com/OWNER/blood-mcp", tag: "v0.2.0" } }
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

`blood test` runs the tests. MIT license.

# Builds the example of the README with this checkout, and talks to it as a client does.
set -euo pipefail
repo=$PWD
git tag -f "v$(grep -oP 'version: "\K[^"]+' package.blood)" > /dev/null
cd "$(mktemp -d)"

# block N: the N-th piece of Blood in the README.
block() { awk -v want="$1" '/^```blood/ {n++; on=1; next} /^```/ {on=0} on && n==want' "$repo/README.md"; }
{
    echo 'Package { name: "app", src: ".", entry: "app.main",'
    block 1 | sed "s|https://github.com/msalexms/blood-mcp|file://$repo|"
    echo '}'
} > package.blood
{ echo 'namespace app'; block 2; } > app.blood
blood pkg lock
blood build app.main -o app

timeout 20 ./app > out <<'IN'
{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18","capabilities":{},"clientInfo":{"name":"test","version":"1"}}}
{"jsonrpc":"2.0","method":"notifications/initialized"}
{"jsonrpc":"2.0","id":2,"method":"tools/list"}
{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"hello","arguments":{}}}
IN
cat out
jq -se 'length == 3
    and .[0].result.protocolVersion == "2025-06-18" and .[0].result.serverInfo.name == "mine"
    and .[1].result.tools[0].name == "hello"
    and .[2].result.content[0].text == "hello"' out

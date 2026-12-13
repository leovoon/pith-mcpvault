#!/bin/sh
# end-to-end check of the stdio protocol surface.
set -eu

BIN=${BIN:-./mcpvault}
VAULT=$(mktemp -d)
trap 'rm -rf "$VAULT"' EXIT
printf -- '---\ntitle: Smoke\n---\nhello\n' > "$VAULT/note.md"

{
    printf '%s\n' '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18","capabilities":{},"clientInfo":{"name":"smoke","version":"1"}}}'
    printf '%s\n' '{"jsonrpc":"2.0","id":2,"method":"ping"}'
    printf '%s\n' '{"jsonrpc":"2.0","id":3,"method":"tools/list"}'
} | "$BIN" "$VAULT" > /tmp/mcpvault-smoke.out

grep -q '"id":1' /tmp/mcpvault-smoke.out
grep -q '"protocolVersion"' /tmp/mcpvault-smoke.out
grep -q '"id":2' /tmp/mcpvault-smoke.out
grep -q '"tools"' /tmp/mcpvault-smoke.out
echo "smoke: ok (/tmp/mcpvault-smoke.out)"

# pith-mcpvault

A local MCP server that lets MCP clients read, search and edit notes in an
Obsidian vault, written in [Pith](https://pithlang.org). It works directly on
vault files, keeps every path inside the configured vault root, and preserves
the formatting of frontmatter lines it does not change.

This is a port of [MCPVault](https://github.com/bitbonsai/mcpvault) (the
TypeScript original): same stdio transport, same JSON-RPC surface, same tool
names.

## Build

```
make build          # pith build main.pith -o mcpvault
```

Pith ships as a native compiler; install it from
[pithlang.org](https://pithlang.org) first.

## Run

```
./mcpvault /path/to/your/vault
```

The vault root defaults to the working directory. `--read-only` hides every
mutating tool.

MCP client configuration (Claude Desktop, Claude Code, pi, ...):

```json
{
  "mcpServers": {
    "obsidian": {
      "command": "/path/to/pith-mcpvault/mcpvault",
      "args": ["/path/to/your/vault"]
    }
  }
}
```

## Development

```
make check          # pith package check
make test           # pith test, one module at a time
make lint           # pith package lint
make smoke          # build + protocol smoke test
```

## Layout

- `main.pith` - stdio loop, JSON-RPC dispatch, tool registry
- `src/protocol.pith` - JSON-RPC 2.0 envelope
- `src/transport.pith` - newline framing over stdin/stdout
- `src/tools.pith` - shared tool types
- `src/vault.pith` - path validation and note discovery
- `src/frontmatter.pith` - frontmatter split and line-preserving edits
- `src/notes_read.pith`, `src/notes_write.pith` - note tools
- `src/search.pith` - search with BM25 reranking
- `src/frontmatter_tools.pith` - frontmatter and tag tools
- `src/vault_tools.pith` - directory listing and wiki links
- `src/stats.pith` - vault statistics and batch reads

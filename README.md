# pith-mcpvault

A local [MCP](https://modelcontextprotocol.io) server that lets AI clients
read, search and edit notes in an Obsidian vault, written in
[Pith](https://pithlang.org).

It is a port of [MCPVault](https://github.com/bitbonsai/mcpvault): same stdio
transport, same JSON-RPC surface, same tool names. The difference is the
runtime. The original runs on Node; this one compiles to one native binary
with no dependency tree.

On a 50-note vault, measured with the same handshake and a `search_notes`
call:

| | startup | idle RSS | after search |
|---|---|---|---|
| Node MCPVault | 81-129 ms | 76.8-77.1 MB | 81.1-81.6 MB |
| pith-mcpvault | 1-5 ms | 2.6 MB | 2.9-3.0 MB |

## Features

- Works directly on vault files. Obsidian does not need to be running.
- Every path is validated against the vault root: absolute paths, `..`
  escapes, hidden entries, `.obsidian`, `.git` and `node_modules` are refused.
- Frontmatter edits touch only the lines they change, so the rest of the YAML
  keeps its original formatting.
- Errors are values, and every handler returns a tool result instead of
  crashing the server.
- `--read-only` hides every mutating tool.

## Tools

| Tool | What it does |
|---|---|
| `read_note` | Read a note with its frontmatter and body |
| `get_note_outline` | Headings with level and line number |
| `read_note_lines` | Read a 1-based line range |
| `read_multiple_notes` | Batch read up to 10 notes |
| `write_note` | Write, append or prepend, optionally merging frontmatter |
| `patch_note` | Replace an exact string, optionally all matches |
| `delete_note` | Delete after path confirmation, to trash or permanently |
| `move_note` | Move or rename a note |
| `move_file` | Move or rename any vault file, binary safe |
| `search_notes` | Multi-word search with BM25 ranking |
| `get_frontmatter` | Read frontmatter as a JSON object |
| `update_frontmatter` | Merge into or replace the frontmatter block |
| `manage_tags` | List, add or remove tags |
| `list_all_tags` | Every tag in the vault with counts |
| `list_directory` | List one directory, split into dirs and files |
| `wiki_link` | Resolve `[[Note]]` to a path, with alternatives |
| `get_notes_info` | Size, mtime and frontmatter presence per path |
| `get_vault_stats` | Note, folder and byte totals plus recent files |

## Build

Install the Pith toolchain from [pithlang.org](https://pithlang.org), then:

```
make build          # pith build main.pith -o mcpvault
```

## Run

```
./mcpvault /path/to/your/vault
```

The vault root defaults to the working directory. Flags:

- `--read-only` - expose only the read tools.

## Use it from an MCP client

Claude Desktop, Claude Code, pi and other stdio MCP clients take the binary
path directly:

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
./scripts/integration.sh   # exercise all 18 tools over stdio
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
- `docs/PORTING.md` - notes on the Pith APIs and conventions used here

## Compatibility notes

- `prettyPrint` is accepted but output stays compact.
- Frontmatter is mapped at the top level; nested YAML maps come back as raw
  text where they appear.
- `modified` timestamps are Unix milliseconds, matching MCPVault.
- `trashMode: system` uses `~/.Trash`, which is macOS-specific.

## License

MIT. MCPVault is MIT too; see its repository for the original.

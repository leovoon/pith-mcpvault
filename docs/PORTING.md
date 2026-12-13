# Porting notes

Shared context for every tool-group module in `src/`. Read this before you
start.

## What this project is

A port of [MCPVault](https://github.com/bitbonsai/mcpvault) to Pith: a local
MCP server over stdio that reads, searches and edits an Obsidian vault. The
transport, dispatch and shared helpers are already in place. Each tool-group
module only adds tools.

## Toolchain

Pith 0.2.17 is installed at `~/.pith`. Put it on PATH in every shell:

    export PATH="$HOME/.pith/bin:$PATH"

Useful commands: `pith check <file>`, `pith test <file>`, `pith doc search
"query"`, `pith package check`.

## Core API (already implemented, do not edit)

`src/tools.pith`

    pub struct ToolResult:
        pub text: String
        pub is_error: Bool

    pub struct Tool:
        pub name: String
        pub description: String
        pub schema: String          # JSON schema text for the arguments
        pub handler: fn(String, Int) -> ToolResult

    pub fn text(value: String) -> ToolResult
    pub fn fail_result(value: String) -> ToolResult
    pub fn index_of(items: List[Tool], name: String) -> Int

`src/vault.pith`

    pub struct VaultError:
        pub message: String

    pub fn clean_root(root: String) -> String
    pub fn resolve(root: String, rel: String) -> String!VaultError
    pub fn relative(root: String, abs_path: String) -> String
    pub fn is_note(path: String) -> Bool
    pub fn is_hidden_path(rel: String) -> Bool
    pub fn walk_notes(root: String) -> List[String]     # vault-relative
    pub fn walk_files(root: String) -> List[String]     # vault-relative

`src/frontmatter.pith`

    pub struct Split:
        pub has: Bool
        pub raw: String     # the block including its --- fences
        pub body: String    # everything after the block

    pub fn split(text: String) -> Split
    pub fn field(raw: String, key: String) -> String
    pub fn list_field(raw: String, key: String) -> List[String]
    pub fn has_field(raw: String, key: String) -> Bool
    pub fn set_field(raw: String, key: String, value: String) -> String
    pub fn merge(raw: String, fields: Int) -> String   # fields is a json object

## Handler contract

    fn handle_something(root: String, args: Int) -> tools.ToolResult

`root` is the absolute vault root. `args` is the JSON handle of the
arguments object, or `-1` when the call sent none. Handlers run inside the
request's JSON scope, so parsed nodes stay valid for the whole handler.

Guard the arguments first:

    if args < 0 or json.type_of(args) != "object":
        return tools.fail_result("missing arguments")

Always go through `vault.resolve(root, rel)` for a path, and turn its error
into a tool result:

    resolved := vault.resolve(root, rel)
    if resolved.is_err:
        return tools.fail_result(resolved.err.message)
    path := resolved.ok

## Module skeleton

    import std.json as json
    import std.fs as fs
    import tools as tools
    import vault as vault

    pub fn tools() -> List[tools.Tool]:
        return [
            tools.Tool("tool_name", "What it does.", tool_name_schema(), handle_tool_name),
        ]

    fn tool_name_schema() -> String:
        return "{\"type\":\"object\",\"properties\":{\"path\":{\"type\":\"string\"}},\"required\":[\"path\"]}"

    fn handle_tool_name(root: String, args: Int) -> tools.ToolResult:
        ...

Imports inside `src/` are relative to that directory: `import tools as
tools`, not `import src.tools`.

## Pith language quirks

- Reassigned locals need `mut`: `mut id := -1`.
- Constants are `pub NAME := value` (there is no `const` keyword).
- `String.split("\n")` drops trailing empty strings; restore them when you
  must preserve a file's final newline.
- String helpers are free functions in `std.strings`: `strings.trim_left(s)`,
  `strings.trim_prefix(s, p)`, `strings.trim_suffix(s, p)`, `strings.lines(s)`.
- Result: `.ok`, `.err`, `.is_err`. Option: `== none`, `!= none`,
  `unwrap_or(default)`.
- There is no `\r` escape in string literals.
- `fs.write_atomic(path, data)` writes a file atomically.
- `fs.walk(root)` returns `List[Entry]` with `path`, `name`, `is_dir`, `size`.

## Rules

- Edit only the one file assigned to you. Never touch `main.pith`,
  `lib.pith`, `pith.toml`, or another module.
- Match MCPVault's tool names and argument names exactly.
- Keep tool output as text: JSON-encoded objects for structured results, a
  short message for mutations.
- Add tests in your own file for pure helpers.
- Run `pith check <file>` and `pith test <file>` until both are clean.

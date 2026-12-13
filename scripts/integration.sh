#!/bin/sh
# exercise every MCPVault tool through the stdio server.
set -eu

BIN=${BIN:-./mcpvault}
VAULT=$(mktemp -d)
OUT=$(mktemp)
trap 'rm -rf "$VAULT" "$OUT"' EXIT

mkdir -p "$VAULT/Projects"
cat > "$VAULT/note.md" <<'EOF'
---
title: Project Ideas
tags: [projects, brainstorming]
status: draft
---
# Project Ideas

## AI Tools
- MCP server for Obsidian
- Voice note transcription

## Web Apps
- Task management system
EOF
cat > "$VAULT/Projects/alpha.md" <<'EOF'
---
title: Alpha
---
alpha body with machine learning notes
EOF
cat > "$VAULT/Projects/beta.md" <<'EOF'
---
title: Beta
---
beta body mentioning machine learning twice: machine learning
EOF

call() {
    id=$1
    name=$2
    args=$3
    printf '%s\n' "{\"jsonrpc\":\"2.0\",\"id\":$id,\"method\":\"tools/call\",\"params\":{\"name\":\"$name\",\"arguments\":$args}}"
}

{
    printf '%s\n' '{"jsonrpc":"2.0","id":0,"method":"initialize","params":{"protocolVersion":"2025-06-18","capabilities":{},"clientInfo":{"name":"it","version":"1"}}}'
    call 1 read_note '{"path":"note.md"}'
    call 2 get_note_outline '{"path":"note.md"}'
    call 3 read_note_lines '{"path":"note.md","start":1,"end":3}'
    call 4 list_directory '{"path":"Projects"}'
    call 5 search_notes '{"query":"machine learning"}'
    call 6 get_frontmatter '{"path":"note.md"}'
    call 7 get_notes_info '{"paths":["note.md","missing.md"]}'
    call 8 get_vault_stats '{"recentCount":2}'
    call 9 read_multiple_notes '{"paths":["note.md","missing.md"]}'
    call 10 list_all_tags '{}'
    call 11 wiki_link '{"name":"[[alpha]]"}'
    call 12 manage_tags '{"path":"note.md","operation":"add","tags":["urgent"]}'
    call 13 update_frontmatter '{"path":"note.md","frontmatter":{"status":"done"}}'
    call 14 write_note '{"path":"Projects/gamma.md","content":"gamma body","frontmatter":{"title":"Gamma"}}'
    call 15 patch_note '{"path":"Projects/gamma.md","oldString":"gamma body","newString":"gamma body edited"}'
    call 16 move_note '{"oldPath":"Projects/gamma.md","newPath":"Projects/gamma2.md"}'
    call 17 move_file '{"oldPath":"Projects/beta.md","newPath":"Projects/beta2.md","confirmOldPath":"Projects/beta.md","confirmNewPath":"Projects/beta2.md"}'
    call 18 delete_note '{"path":"Projects/gamma2.md","confirmPath":"Projects/gamma2.md","trashMode":"local"}'
} | "$BIN" "$VAULT" > "$OUT"

fail=0
expect() {
    id=$1
    pattern=$2
    if grep "\"id\":$id," "$OUT" | grep -q "$pattern"; then
        echo "ok   id=$id $pattern"
    else
        echo "FAIL id=$id $pattern"
        grep "\"id\":$id," "$OUT" | head -2
        fail=1
    fi
}

expect 0 '"protocolVersion"'
expect 1 '"fm"'
expect 2 '"level"'
expect 3 '"line"'
expect 4 '"dirs"'
expect 5 '"p":"Projects/beta.md"'
expect 6 '"title"'
expect 7 '"hasFrontmatter"'
expect 8 '"notes"'
expect 9 '"ok"'
expect 10 '"count"'
expect 11 '"path"'
expect 12 '"success":true'
expect 13 'Successfully updated frontmatter'
expect 14 'Successfully wrote note'
expect 15 '"matchCount":1'
expect 16 'Successfully moved note'
expect 17 'Successfully moved file'
expect 18 'Successfully moved note to vault trash'

[ "$fail" -eq 0 ] || exit 1
echo "integration: ok"

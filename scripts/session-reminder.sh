#!/bin/bash
# Auto-session logger trigger
VAULT="$HOME/Documents/Obsidian Vault"
LATEST=$(ls -t "$VAULT/01 - Session Logs/"/*.md 2>/dev/null | grep -v "Template" | head -1)

if [ -n "$LATEST" ]; then
    echo "=== LAST SESSION CONTEXT ==="
    basename "$LATEST"
    grep -A 20 "What We Did" "$LATEST" || cat "$LATEST"
else
    echo "No previous sessions found."
fi

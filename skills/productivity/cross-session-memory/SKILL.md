---
name: cross-session-memory
description: Retrieve and maintain persistent memory across sessions using Obsidian vault.
---

# Cross-Session Memory Retrieval

## When to Use
- User says "what did we do last time", "remember", "previous session"
- Starting a new task that references past work
- Need to check project status or next actions

## Retrieval Steps

### 1. Get Last Session Context
Run the session reminder script:
```bash
bash ~/.hermes/scripts/session-reminder.sh
```

Or manually read the latest log:
```bash
LATEST=$(ls -t ~/Documents/Obsidian\ Vault/01\ -\ Session\ Logs/*.md 2>/dev/null | grep -v "Template" | head -1)
cat "$LATEST"
```

### 2. Get Project Context
If user mentions a project, read its note:
```bash
cat ~/Documents/Obsidian\ Vault/02\ -\ Projects/ProjectName/ProjectName.md
```
Available projects:
- VideoForge
- ExplainaPro

### 3. Get Master Dashboard
For overall status:
```bash
cat ~/Documents/Obsidian\ Vault/00\ -\ Master\ Index/Master\ Dashboard.md
```

## Logging Steps

At end of session or major milestone:

1. Create new session log from template:
```bash
VAULT="$HOME/Documents/Obsidian Vault"
cp "$VAULT/01 - Session Logs/Session Log Template.md" "$VAULT/01 - Session Logs/YYYY-MM-DD-HHMM.md"
```

2. Update relevant project note with new status/next actions

3. Update Master Dashboard "Last Updated" date

## Memory Tiers

| Tier | Storage | Speed | Use For |
|------|---------|-------|---------|
| 1 | Hermes Memory | Instant | Quick facts, preferences, defaults |
| 2 | Obsidian Vault | 1-2s | Project docs, session logs, decisions |
| 3 | Todo System | Instant | Active task queue |

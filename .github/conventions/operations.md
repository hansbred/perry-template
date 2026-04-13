# Operational Policies

Runtime configuration and maintenance rules. Loaded on demand.

## MCP Servers

MCP servers are configured in `.vscode/mcp.json`. Tools are only available if the server is running *before* the chat session starts. If a tool is missing, check MCP server status and restart the chat.

### MCP Server Scoping

Some MCP plugins install globally and load into all sessions. If a plugin's MCP server isn't relevant to your Perry sessions, you can disable it by emptying the `mcpServers` object in the plugin's `.mcp.json` file, then configure it project-level where needed.

## API Keys & Secrets

When helping set up integrations that require API keys:
1. **Always store keys in `.env`** — never hardcode them
2. **Create `.env` if needed** — copy from `.env.example`
3. **Update both files** — real value in `.env`, placeholder in `.env.example`

## Memory Maintenance

`state/memory.md` stores persistent observations about the user. Keep it relevant:
- **Add** when you notice patterns, preferences, or personal context worth remembering
- **Prune** items not referenced in ~4 weeks — ask before removing ("Still relevant, or should I drop it?")
- **Never remove** foundational items (communication style, core principles)

## Related

- [`customer-folders.md`](customer-folders.md) — customer content conventions
- [`session-logs.md`](session-logs.md) — session log format

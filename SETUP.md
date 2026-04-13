# Setup Guide

The fastest way to set up Perry is to run `#setup` — it walks you through everything conversationally.

This document is a quick reference for manual setup or for understanding what #setup does under the hood.

## Automated Setup

```
#setup
```

Perry asks about your name, role, goals, and preferences, then fills in all state files. Takes ~3 minutes.

## Manual Setup

If you prefer to fill things in yourself:

### 1. Profile (`state/profile.md`)

Replace the placeholders with your information:
- Name and role
- Domain focus
- Task management approach
- Core principles

### 2. Goals (`state/goals.md`)

Add your current goals — work and/or personal. Include a tracking table.

### 3. Character (`soul.md`)

Choose one:
- **Keep the defaults** — direct, no ceremony, pushback on weak ideas
- **Use Perry's example** — copy `.github/soul-example.md` into `.github/soul.md`
- **Define your own** — fill in the sections in `.github/soul.md`

### 4. Voice (`state/voice.md`) — Optional

Define your writing style for drafted messages. Or let Perry build this over time by observing your style.

### 5. MCP Servers (`.mcp.json`) — Optional

Add MCP servers for tool integrations. Default includes MS Learn docs. Add others as needed.

### 6. Inbox Integration — Optional

Set up automated file syncing to `inbox/`:
- Power Automate for email forwarding
- Calendar export to `inbox/calendar.json`
- See `inbox/README.md` for options

### 7. First Session

```
#start
```

Perry runs the startup script, gives you a briefing (if you ask), and you're working.

## What Gets Created

After setup, your `state/` directory contains:

| File | Purpose |
|------|---------|
| `profile.md` | Who you are, what you do |
| `goals.md` | What you're working toward |
| `memory.md` | Perry's observations about you (grows over time) |
| `current.md` | Active engagements and context (grows over time) |
| `voice.md` | Your writing style (grows over time) |
| `log.md` | Content shipping log |
| `todos.md` | Backlog items captured from sessions |

## Next Steps

- Work normally. Perry learns from every session.
- Use `#checkpoint` to save progress mid-session.
- Use `#end` to wrap up and persist context.
- After a few sessions, you'll notice Perry remembering context and connecting dots.

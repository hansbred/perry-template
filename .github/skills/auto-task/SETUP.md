# Auto-Task Skill — Setup Guide

Automatically creates Outlook Tasks (synced to Microsoft To Do) when Perry surfaces action items.

## What it does

Whenever Perry identifies actions from emails, summaries, meetings, or research, it automatically:
- Creates an Outlook Task with priority emoji (🔴 High, 🟡 Normal, 🟢 Low)
- Sets due dates when mentioned or inferable
- Optionally adds to `state/todos.md`

This is an opt-in skill controlled via `state/settings.json`.

## Files included

| File | Purpose |
|------|---------|
| `.github/skills/auto-task/SKILL.md` | Skill definition (Perry reads this) |

## Setup

1. **Copy** `.github/skills/auto-task/SKILL.md` into your Perry repo
2. **Add to skills index** — add this line to `.github/skills/README.md`:
   ```
   | [`auto-task`](auto-task/SKILL.md) | Auto-create Outlook tasks when actions are surfaced | work | Yes (when enabled) |
   ```
3. **Create settings file** — `state/settings.json`:
   ```json
   {
     "autoTask": {
       "enabled": true,
       "defaultPriority": "normal",
       "addToTodos": true
     }
   }
   ```
4. **Ensure Outlook task script exists** — `.github/scripts/outlook-create-task.ps1`

## Configuration

| Setting | Values | Default | Purpose |
|---------|--------|---------|---------|
| `enabled` | true/false | false | Master switch |
| `defaultPriority` | low/normal/high | normal | When priority can't be inferred |
| `addToTodos` | true/false | true | Also add to `state/todos.md` |

Set `enabled: false` to disable without removing the skill.

## Priority convention

| Emoji | Priority | When used |
|-------|----------|-----------|
| 🔴 | High | Overdue, customer-facing deadline, someone is waiting |
| 🟡 | Normal | Should be done this week, important but not urgent |
| 🟢 | Low | Nice to have, FYI, no deadline pressure |

## Dependencies

- **Required:** `.github/scripts/outlook-create-task.ps1` (Outlook COM automation)
- **Required:** Outlook running on Windows
- **Optional:** `state/todos.md` for dual tracking

# Background Scheduler — Setup Guide

A single background loop that runs periodic checks (email, calendar, etc.) with WPF toast notifications.

## What it does

- **One loop, many checks** — config-driven, no need for separate background processes
- **Email check** — scans Outlook for Perry-tagged emails (hourly by default)
- **Calendar check** — reads session log for upcoming meetings, fires toast notifications ~10 min before
- **WPF toast popups** — dark-themed, bottom-right corner, auto-close after 8 seconds
- **Hot-reloadable** — edit `state/scheduler.json` to add/change checks without restarting

## Files included

| File | Purpose |
|------|---------|
| `.github/scripts/scheduler.ps1` | Main scheduler loop with WPF toast function |
| `.github/scripts/checks/check-email.ps1` | Email check (wraps Outlook agent) |
| `.github/scripts/checks/check-calendar.ps1` | Calendar check with meeting notifications |
| `state/scheduler.json` | Configuration (checks, intervals) |

## Setup

1. **Copy the files** listed above into your Perry repo
2. **Update start skill** — replace the email poll loop in `.github/skills/start/SKILL.md` Step 0c with:
   ```powershell
   # Run as async (non-detached) — lives for the duration of the session
   $repoRoot = "<repo root>"
   & "$repoRoot\.github\scripts\scheduler.ps1" -RepoRoot $repoRoot
   ```
3. **Configure checks** — edit `state/scheduler.json`:
   ```json
   {
     "checks": [
       { "name": "email", "script": "check-email.ps1", "intervalMinutes": 60, "enabled": true },
       { "name": "calendar", "script": "check-calendar.ps1", "intervalMinutes": 5, "enabled": true }
     ]
   }
   ```

## Configuration

Each check in `scheduler.json`:

| Field | Purpose |
|-------|---------|
| `name` | Identifier (used for logging and notification state) |
| `script` | Filename in `.github/scripts/checks/` |
| `intervalMinutes` | How often to run |
| `enabled` | true/false toggle |

### Adding custom checks

Create a new `.ps1` file in `.github/scripts/checks/`. It receives `-RepoRoot` as a parameter. To trigger a toast notification, write a JSON file to `state/scheduler-notify-{name}.json`:

```json
[{ "title": "📌 My Check", "message": "Something happened" }]
```

The scheduler picks it up, shows the toast, and deletes the file.

## Platform compatibility

| Component | Windows | macOS |
|-----------|---------|-------|
| Scheduler loop | ✅ PowerShell 7 | ✅ PowerShell 7 |
| Check scripts | ✅ | ✅ (if no COM dependency) |
| WPF toast notifications | ✅ | ❌ Needs `osascript` wrapper |
| Email check (Outlook COM) | ✅ | ❌ Needs Graph API alternative |
| Calendar check | ✅ | ✅ (file I/O only) |

macOS support requires replacing the `Show-PerryToast` function with an `osascript` call and replacing the Outlook COM email check with a Graph API or file-based alternative.

## Dependencies

- **Required:** PowerShell 7
- **Required (email check):** Outlook running + `.github/scripts/outlook-agent.ps1`
- **Required (calendar check):** Session log with `## Scheduled` table
- **Optional:** BurntToast module (fallback toast method; WPF is primary)

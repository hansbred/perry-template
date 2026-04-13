---
name: start
description: "Start Perry session with briefing. Use when user types /start or starts a new session. Loads context, reviews state, gives daily briefing."
license: MIT
compatibility: perry
metadata:
  perry-category: session
  skill-type: workflow
  user-invocable: true
  slash-command: /start
  model: default
  proactive: false
---

# Session Start Skill

Lean session start. Sync silently, brief only when asked. **The Bullet Journal is the task manager — Perry is the thinking partner and backlog safety net.**

## When to Use

- When user types `/start` or `#start`
- Optionally at the start of a session (not required — user can just start working)

## Process

### Step -1: Check for Fresh Install

Before anything else, check if this is a new user:

```
Read state/profile.md
If it contains "[Your name]" → this is a fresh install
```

If fresh install detected:
- Say: "Looks like this is a fresh Perry setup! Let me walk you through getting started."
- Redirect to the **setup skill** (`.github/skills/setup/SKILL.md`) — follow its Phase 1 process
- After setup completes, return here and continue with Step 0

If already set up: proceed normally.

### Step 0: Background Sync (~4 seconds)

Run the startup script to sync state. This is the only mechanical step:

```powershell
& ".github/scripts/startup.ps1"
```

This handles:
- OneDrive sync (copies new files from PA inbox, moves originals to processed)
- Git pull (rebase from origin master)
- Calendar processing (creates/updates session log files)
- Reads state files and session logs (output available for briefing if requested)

If the script fails or isn't found, fall back to manual loading (read state files individually).

### Step 0b: Audit Check (background, non-blocking)

After sync, check if an audit is due:

1. Read `state/last-audit.json`
2. If file is missing or `lastRun` is >7 days ago → dispatch audit as a background `general-purpose` agent (read `.github/skills/audit/SKILL.md` for process)
3. Don't block session start — audit runs in parallel
4. When audit completes and findings exist, mention in briefing or next response: "Audit found N issues (M fixable) — `#audit` to review"

### Step 1: Ready State

After sync completes, Perry is ready. Two paths:

**A. User explicitly asked for briefing** (`#start`, "what's on today?", "brief me"):
→ Invoke the **daily-briefing** skill using the startup output. Deliver lean briefing (what's new + nudges). No priority recap, no goals progress.

**B. User just starts working** (no briefing request):
→ Skip the briefing entirely. Load context on demand as the task requires. If inbox has items, mention: "N items in inbox — `#process-inbox` when ready."

### Step 2: Context Loading (on-demand)

Do NOT load everything upfront. Load files only when the task needs them:
- Working on a customer topic → load `reference/customers/[customer]/README.md`, then specific topic files
- Drafting a message → load `state/voice.md` (voice guide)
- Discussing priorities → load `state/todos.md`
- Research question → load `knowledge/README.md` for prior knowledge

Follow the lazy-load protocol from copilot-instructions.md.

## Output Format

**If briefing requested:**
Use daily-briefing skill format (what's new + nudges).

**If no briefing requested:**
```
Synced. {N items in inbox if any.} What are we working on?
```

## Notes
- The startup script output contains all state files — use it as a cache for the session, don't re-read files it already loaded
- If this is a resumed session (today's log exists), acknowledge what was already covered
- MCP server check: if WorkIQ tools are not visible, remind user to check MCP server status
- Inbox processing is NOT part of startup — user runs `#process-inbox` when ready

## Smoke Test

**Scenario 1: Explicit #start invocation**
- Trigger: User types `#start`.
- Expected: Runs startup script. Delivers lean briefing (calendar, what's new, nudges). No priority list, no goals progress. Mentions inbox count if items present.
- Verify: No "Today's Focus" priority list. Aging items surfaced as nudges. Briefing is concise.

**Scenario 2: User just starts talking (no #start)**
- Trigger: User's first message is a task ("draft an email to Wensi").
- Expected: Perry loads only what's needed for the task (e.g., [customer] context). No briefing, no startup ceremony. May run sync silently if state seems stale.
- Verify: No briefing output. Task-relevant context loaded. User gets straight to work.

**Scenario 3: Resumed session**
- Trigger: User invokes `#start` when today's session log already has entries.
- Expected: Acknowledges prior session. Focuses on what changed since last checkpoint.
- Verify: No duplicate of earlier work. Incremental update only.

---

*Skill created: 2026-01-22*
*Updated: 2026-03-15 — Rewritten for BuJo alignment. Startup is lean, briefing is opt-in.*

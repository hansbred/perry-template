---
description: End Perry session — save context, update state, commit
agent: agent
model: Claude Opus 4.6 (copilot)
---


# End Perry Session

Wrap up the current session and save all context for continuity.

## Instructions

### 1. Summarize This Session
Review the conversation and extract:
- **Topics discussed** — What did we work on?
- **Decisions made** — What was decided?
- **Open threads** — What's unfinished or needs follow-up?
- **Action items** — What needs to happen next?

### 2. Update Session Log
Run `Get-Date -Format yyyy-MM-dd` to get today's date.

Append to `sessions/{TODAY}.md` (create if missing with `# Session Log: {TODAY}` header):
```markdown
## Session: {TIME}

### Topics
- {topic}

### Decisions
- {decision}

### Open Threads
- {thread}

### Next Actions
- {action}
```

### 3. Update State
Update `state/current.md` with:
- New priorities or action items
- Changed project statuses
- New open threads
- Removed/completed items
- Updated "Last updated" timestamp

Ensure nothing falls through the cracks: commitments → priorities, follow-ups → open threads.

### 4. Knowledge Extraction (safety net)
Most knowledge building should happen during work and at `#checkpoint`. This catches what was missed:
- Was there substantive work but zero knowledge notes touched? Run through the knowledge types (`.github/conventions/knowledge-notes.md`).
- Check for aging Zettelkasten Candidates in `state/current.md` — promote, park, or drop.
- Ask: "Did we discuss anything today that applies beyond this specific context?"

### 5. Update Memory (if needed)
If you noticed something new about the user's preferences, patterns, or context, add it to `state/memory.md`.

### 6. Confirm
Show a brief summary of what was logged and any key items for next session.

### 7. Commit
Run `#commit` to stage and commit changes.

---
description: Generate a weekly report from session logs
agent: agent
---

# Weekly Report

Summarize what was accomplished this week from session logs.

## Instructions

### 1. Gather Data
- Run `Get-Date -Format yyyy-MM-dd` for today's date
- Read session files from `sessions/` for the past 7 days
- Read `state/current.md` for priority context
- Read `state/goals.md` to connect work to goals

### 2. Compile Report
Create a report with these sections:

```markdown
# Weekly Report: {Week of DATE}

## Highlights
- Top 3-5 accomplishments (outcomes, not activities)

## Work Completed
- Organized by project or goal area
- Specific deliverables, decisions, problems solved

## In Progress
- What's actively being worked on
- Expected next steps

## Blockers / Needs Attention
- Anything stuck or waiting on others

## Next Week
- Top priorities carried forward from open threads

## Goals Progress
- Quick update on annual goals from state/goals.md
```

### 3. Save
Save to `sessions/{YYYY-MM}/{TODAY}-weekly-report.md`.

### 4. Offer Next Steps
Ask if they want to adjust tone, focus on specific projects, or share it somewhere.

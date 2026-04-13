---
name: daily-briefing
description: "Generate lean briefing focused on what's new and nudges. Used when user asks 'what's on today' or 'brief me'. Internal skill supporting the Perry skill."
license: MIT
compatibility: perry
metadata:
  perry-category: session
  skill-type: workflow
  user-invocable: false
  slash-command: null
  model: default
  proactive: false
---

# Daily Briefing Skill

Lean briefing: what's new since last session + don't-forget nudges. **Not a priority review — that's the Bullet Journal.**

## When to Use

- User asks "what's on today?", "brief me", or "daily briefing"
- Part of `start` skill when briefing is explicitly requested
- Never automatically — briefing is opt-in

## Process

### Step 1: Calendar Overview (if available)
- Today's events with times (filter out blocks, mail checks, lunch)
- Tomorrow's events (preview)
- Next 7 days: approaching deadlines only

### Step 2: What's New
- Unprocessed inbox items (count + brief description)
- Calendar changes since last session
- Any new items added to `state/todos.md` by previous sessions

### Step 2.5: Pending Reflections
Check if `state/reflections-pending.md` exists and has unchecked items:
- If yes: surface top items as nudges — "Reflection from {date} found: {summary}."
- Items older than 14 days → flag as stale: "This reflection item is aging — process or drop?"
- Don't expand full details — just enough to decide whether to act now or later

### Step 3: Don't Forget (Nudge Queue)
From `state/todos.md`:
- **Aging section** — items sitting 2+ weeks. "These are getting stale: [list]"
- **Approaching deadlines** — scan Customer Commitments and Project Items for date markers
- **Speaking pipeline** — CFS deadlines within 14 days (urgent if within 7)
- **Weekly review overdue** — if last review > 7 days ago, flag it

### Step 4: Relevant Knowledge
Read `knowledge/README.md`. Match today's meetings and active customer items against knowledge file descriptions. If matches exist, surface briefly: "Relevant knowledge for today: [file] (topic)."

Skip if nothing matches.

## Output Format

Keep concise. Structure as:
```
## {Day}, {Date}

**Today's meetings**: {filtered list}

**New since last session**: {inbox count, calendar changes}

**Don't forget**:
- {nudge 1}
- {nudge 2}

**Relevant knowledge**: {if any}
```

Offer to expand any section on request. Do NOT include: priority rankings, goals progress, focus suggestions, motivational framing.

---

*Skill created: 2026-01-22*
*Updated: 2026-03-15 — Rewritten for BuJo alignment. Briefing is opt-in, focused on what's new + nudges.*

## Smoke Test

**Scenario 1: Weekday briefing with calendar and aging items**
- Trigger: User asks "what's on today?" with `inbox/calendar.json` present and aging items in `state/todos.md`.
- Expected: Shows today's meetings. Lists inbox count. Surfaces aging items as nudges. Flags any deadlines within 14 days. Does NOT show priority list or goals progress.
- Verify: No priority ranking. No goals check. Aging items surfaced. Calendar filtered (no blocks/lunch).

**Scenario 2: No calendar, nothing new**
- Trigger: User asks "brief me" with no calendar data and no new inbox items.
- Expected: Gracefully notes no calendar/inbox. Still checks aging items and deadlines. Keeps it short.
- Verify: No error from missing data. Still surfaces nudges if any exist.

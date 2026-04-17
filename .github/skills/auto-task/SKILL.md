---
name: auto-task
description: "Auto-create Outlook tasks when action items are surfaced. Use whenever Perry identifies actions from emails, summaries, meetings, or research. Proactive: fires automatically when actions are detected, if enabled in state/settings.json."
license: MIT
compatibility: perry
metadata:
  perry-category: work
  skill-type: integration
  user-invocable: false
  slash-command: null
  model: default
  proactive: true
---

# Auto-Task — Action Items to Outlook Tasks

Automatically creates Outlook Tasks (synced to Microsoft To Do) whenever Perry surfaces action items. Other skills call this skill's process when they detect actions.

## When to Use

- **Proactive:** Any time Perry identifies action items from:
  - Email summaries (`#process-inbox`)
  - Meeting prep or follow-ups
  - Research results (`#research`)
  - Customer context reviews
  - Any conversation where the user needs to do something
- **Only when enabled:** Check `state/settings.json` → `autoTask.enabled`. If false or missing, skip.

## Configuration

`state/settings.json` (create if missing):

```json
{
  "autoTask": {
    "enabled": true,
    "defaultPriority": "normal",
    "addToTodos": true
  }
}
```

| Setting | Values | Default | Purpose |
|---------|--------|---------|---------|
| `enabled` | true/false | false | Master switch for auto-task creation |
| `defaultPriority` | low/normal/high | normal | When priority can't be inferred |
| `addToTodos` | true/false | true | Also add to `state/todos.md` |

## Process

### Step 1: Assess action items

When another skill (or conversation) surfaces action items, evaluate each one:

**Priority assessment:**
- 🔴 **High** — overdue, customer-facing deadline, explicit urgency, someone is waiting
- 🟡 **Normal** — should be done this week, important but not urgent
- 🟢 **Low** — nice to have, FYI, no deadline pressure

**Due date inference:**
- Explicit date mentioned → use it
- "Tomorrow", "this week", "ASAP" → calculate from today
- "Overdue" → due date = today
- No date → no due date (leave blank)

**Customer association:**
- If action relates to a customer → prefix subject with customer name
- If internal → prefix with category (e.g., "Internal:", "ABS Champs:")

### Step 2: Create Outlook Task

For each action item, call the task creation script:

```powershell
& ".github/scripts/outlook-create-task.ps1" `
    -Subject "{priority emoji} {customer/category}: {action}" `
    -Body "{context, source reference, links to relevant files}" `
    -DueDate "{YYYY-MM-DD or omit}"
```

**Priority emoji convention:**
- 🔴 = High
- 🟡 = Normal
- 🟢 = Low

### Step 3: Add to todos.md (if enabled)

If `addToTodos` is true, also add the action to the appropriate section in `state/todos.md`:
- Customer-related → "Customer / Project Items" or "This Week"
- Internal → "This Week" or "Unsorted"

### Step 4: Confirm

Brief output to user:
```
📋 Created {N} task(s): {emoji} {subject} (due {date})
```

Don't ask for confirmation before creating — the user enabled auto-task because they want it automatic. If they disagree with a task, they can delete it in To Do.

## Integration with Other Skills

### For skill authors
When your skill surfaces action items, check if auto-task is enabled and invoke:

```
1. Read state/settings.json → autoTask.enabled
2. If enabled: for each action item, follow the auto-task process (assess priority, create task, add to todos)
3. If disabled: just mention the actions in your output as usual
```

### Skills that should integrate
- `process-inbox` — emails often contain action items
- `draft-message` — replies may generate follow-up tasks
- `research` — findings may require action
- `clock` — meeting follow-ups when switching away
- `daily-briefing` — nudges could become tasks

## Setup / Dependencies

| Dependency | Required? | Fallback |
|------------|-----------|----------|
| `.github/scripts/outlook-create-task.ps1` | **Yes** | Skip task creation, just log to todos.md |
| `state/settings.json` | **Yes** | If missing, auto-task is disabled |
| `state/todos.md` | Optional | Skip todos.md update |
| Outlook COM | **Yes** | Script won't work without Outlook running |

### Install steps
1. Copy `.github/skills/auto-task/` folder
2. Create `state/settings.json` with `autoTask.enabled: true`
3. Ensure `outlook-create-task.ps1` exists and works

## Smoke Test

**Scenario 1: Email summary with actions**
- Trigger: `#process-inbox` surfaces 3 action items from customer emails
- Expected: 3 Outlook tasks created with appropriate priority and due dates. Tasks appear in To Do.
- Verify: Tasks in Outlook with Perry category. Priority emojis in subject.

**Scenario 2: Auto-task disabled**
- Trigger: Same scenario but `autoTask.enabled` is false
- Expected: Actions mentioned in output but no Outlook tasks created.
- Verify: No new tasks in Outlook.

**Scenario 3: Mixed priorities**
- Trigger: Summary surfaces 1 overdue item, 1 this-week item, 1 FYI item
- Expected: 🔴 High (due today), 🟡 Normal (due this week), 🟢 Low (no due date)
- Verify: Due dates and emojis match assessment.

---

*Skill created: 2026-04-16*

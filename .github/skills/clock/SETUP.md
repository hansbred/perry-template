# Clock Skill — Setup Guide

Time tracking for billable hours with calendar-aware meeting reminders.

## What it does

- `#clock {customer}` — start/switch timer for a customer
- `#clock meeting` / `#clock study` / `#clock admin` — non-customer categories
- `#clock stop` — stop current timer
- `#clock resume` — resume last timer with same customer + description
- `#timesheet` — end-of-day summary with durations rounded up to quarter hour
- **Calendar-aware:** reminds you before meetings, asks if you're joining, auto-switches clock

## Files included

| File | Purpose |
|------|---------|
| `.github/skills/clock/SKILL.md` | Skill definition (Perry reads this) |
| `.github/prompts/clock.prompt.md` | Enables `#clock` command |
| `.github/prompts/timesheet.prompt.md` | Enables `#timesheet` command |

## Setup

1. **Copy the files** listed above into your Perry repo
2. **Add to skills index** — add this line to `.github/skills/README.md`:
   ```
   | [`clock`](clock/SKILL.md) | `#clock {name}` — time tracking, `#timesheet` — daily summary | work | Yes (calendar reminders) |
   ```
3. **Add to copilot-instructions.md** — add these entries to the workflow table:
   ```
   | `#clock` | Track time per customer/category |
   | `#timesheet` | End-of-day time summary |
   ```
4. **Create timesheet directory:** `state/timesheet/` (auto-created on first use, but mkdir prevents errors)
5. **Add Calendar Awareness section** to `copilot-instructions.md` (see below)

## Configuration

### Calendar Awareness (recommended)

Add this section to your `copilot-instructions.md` to enable meeting reminders:

```markdown
## Calendar Awareness — Every Interaction (Critical)

**Timezone:** Detect the user's local timezone by running `[DateTimeOffset]::Now.Offset` in PowerShell.
The system `current_datetime` is UTC — always convert to local time.
When you need to know local time, run `Get-Date -Format "dddd HH:mm"`.

**On every interaction**, check today's session log for meetings within 30 minutes.
```

### Customer validation (optional)

If you have `state/outlook-categories.json` (from the Outlook agent), the clock skill validates customer names against `Cust:*` categories. Without it, Perry just asks if it doesn't recognize a name.

### Background scheduler (optional, recommended)

For proactive toast notifications before meetings, install the scheduler skill separately. Without it, meeting reminders only fire during active chat.

## Timesheet output format

```
| Customer/Category | Time | Duration | Description |
|-------------------|------|----------|-------------|
| Allego | 09:50–10:35 | 0:45 | Ad-hoc support |
| Kiwa (meeting) | 15:00–15:50 | 1:00 | FLOW sync |
| **Total** | | **1:45** | |
```

Durations are rounded up to the nearest quarter hour per line item.

## Dependencies

- **Required:** Perry template with skills system
- **Optional:** Outlook categories (`state/outlook-categories.json`) for customer validation
- **Optional:** Scheduler skill for proactive meeting toast notifications
- **Optional:** Session log `## Scheduled` table for calendar awareness

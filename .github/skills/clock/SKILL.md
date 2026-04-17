---
name: clock
description: "Time tracking for billable hours. #clock to start/switch timers, #timesheet for daily summary. Proactive: calendar-aware meeting reminders."
license: MIT
compatibility: perry
metadata:
  perry-category: work
  skill-type: workflow
  user-invocable: true
  slash-command: "#clock"
  model: default
  proactive: true
---

# Clock — Time Tracking

Tracks time per customer/category throughout the day so the user can book hours at end of day. Perry acts as a passive time tracker with calendar-aware reminders.

## Setup / Dependencies

This skill requires:

| Dependency | Required? | Purpose | Fallback if missing |
|------------|-----------|---------|---------------------|
| `copilot-instructions.md` — "Calendar Awareness" section | **Yes** | Meeting context and clock switching on interaction | No meeting-aware behavior |
| `.github/scripts/scheduler.ps1` + `checks/` | **Yes** | Background toast notifications for meetings + email | No proactive notifications |
| `state/scheduler.json` | **Yes** | Scheduler config (checks, intervals) | Scheduler won't start |
| `.github/prompts/clock.prompt.md` | **Yes** | Enables `#clock` command | User must invoke skill manually |
| `.github/prompts/timesheet.prompt.md` | **Yes** | Enables `#timesheet` command | User must ask for timesheet manually |
| `.github/skills/README.md` — index entry | Recommended | Discoverability | Skill works but isn't listed |
| `state/timesheet/` directory | Auto-created | Stores daily JSON files | Perry creates on first `#clock` |
| `state/outlook-categories.json` | Optional | Customer name validation | Perry asks instead of validating |
| Session log `## Scheduled` table | Optional | Calendar-aware reminders | No meeting reminders |
| BurntToast PowerShell module | Optional | Fallback toast method | WPF toasts used instead |

### Install steps (for new Perry instances)

1. Copy `.github/skills/clock/` folder
2. Copy `.github/scripts/scheduler.ps1` and `.github/scripts/checks/` folder
3. Copy `.github/prompts/clock.prompt.md` and `timesheet.prompt.md`
4. Copy `state/scheduler.json` (or create with desired checks/intervals)
5. Add the "Calendar Awareness" section to `copilot-instructions.md` (see current file for reference)
6. Add clock entry to `.github/skills/README.md` index
7. Create `state/timesheet/` directory
8. Optional: set up Outlook agent for customer list and calendar export

## When to Use

- User types `#clock {name}` — start/switch timer
- User types `#clock stop` — stop current timer
- User types `#timesheet` — end-of-day summary
- **Proactive:** On each interaction, check if a meeting is approaching and remind/switch

## Concepts

### Kinds
Every time entry has a `kind` and an optional `customer`:

| Kind | Customer? | Example |
|------|-----------|---------|
| `work` | Required | `#clock Allego` → deep work for Allego |
| `meeting` | Optional | `#clock meeting` (internal) or auto-switch to `meeting + Allego` |
| `study` | No | `#clock study` → MB-230 prep |
| `admin` | No | `#clock admin` → booking hours, email triage |
| `internal` | No | `#clock internal` → internal MS meetings |

### Non-customer kinds (whitelist)
These are the recognized non-customer categories: `meeting`, `study`, `admin`, `internal`, `break`.
Special commands: `stop` (stop timer), `resume` (resume last timer).

Anything not in this whitelist is treated as a **customer name** and validated against the known `Cust:*` categories from `state/outlook-categories.json`.

### Customer name validation
When user types `#clock {name}`:
1. Check if `{name}` is in the non-customer whitelist → use as kind
2. Check if `Cust:{name}` exists in `state/outlook-categories.json` (case-insensitive) → customer work
3. If neither matches → ask: "I don't recognize '{name}'. Is this a customer or a category like meeting/study/admin?"

## State File

One file per day: `state/timesheet/{YYYY-MM-DD}.json`

```json
{
  "date": "2026-04-15",
  "entries": [
    {
      "kind": "work",
      "customer": "Allego",
      "startedAt": "2026-04-15T09:35:00+02:00",
      "endedAt": "2026-04-15T13:50:00+02:00",
      "description": "Prep for renewal meeting, reviewed licensing emails",
      "source": "manual"
    }
  ],
  "active": {
    "kind": "meeting",
    "customer": "Allego",
    "startedAt": "2026-04-15T14:00:00+02:00",
    "description": null,
    "descriptionPending": true,
    "source": "calendar"
  }
}
```

Fields:
- `kind`: work | meeting | study | admin | internal | break
- `customer`: customer name or null (required when kind=work, optional for meeting)
- `startedAt` / `endedAt`: full ISO 8601 timestamps with timezone
- `description`: what was done (null if pending)
- `descriptionPending`: true if description needs to be filled in later
- `source`: `manual` (user typed #clock) or `calendar` (auto-switched from meeting)

## Process

### `#clock {name}` — Start/Switch Timer

#### Step 1: Stop current timer
If there's an `active` entry in today's timesheet:
1. Set `endedAt` to current time
2. If `descriptionPending` is true, ask: "What were you working on for {customer/kind}?" and fill in description
3. Move the completed entry to `entries[]`

#### Step 2: Validate and start new timer
1. Resolve `{name}` using the validation rules above
2. Create new `active` entry with `startedAt` = now

#### Step 3: Ask for goal
Ask: "What are you working on for {name}?"
- Accept a brief answer and store as `description`
- If user wants to skip: set `descriptionPending: true`

#### Step 4: Share customer context
If this is customer work:
1. Check `reference/customers/{name}/README.md` — if exists, load and summarize relevant info
2. Check recent session logs for mentions of this customer
3. Check inbox for recent emails from this customer
4. If context found: share a brief summary (3-5 lines max)
5. If no context: note "No existing context for {name} yet"

#### Step 5: Confirm
Output:
```
⏱️ Clock started: {name} ({kind}) at {HH:MM}
{context summary if any}
```

### `#clock stop` — Stop Timer

1. Close active entry with `endedAt` = now
2. If `descriptionPending`, ask for description
3. Output: `⏱️ Clock stopped at {HH:MM}. No active timer.`

### `#clock resume` — Resume Last Timer

1. If there's an active entry: "Timer already running for {name}. Nothing to resume."
2. Find the last entry in today's `entries[]` (most recent by `endedAt`)
3. If no entries exist: "Nothing to resume — use `#clock {name}` to start."
4. Start a new `active` entry with same `kind`, `customer`, and `description` as the last entry. Set `source: "manual"`, `startedAt` = now.
5. Output: `⏱️ Clock resumed: {customer/kind} at {HH:MM} — "{description}"`

### `#timesheet` — End-of-Day Summary

#### Step 1: Close active timer
If there's an active entry, ask: "Still working on {name}? I'll close the timer at now for the summary."

#### Step 2: Fill pending descriptions
For any entries with `descriptionPending: true`, ask for descriptions.

#### Step 3: Group and calculate
1. Read all entries from today's timesheet
2. Group entries by customer/category (merge consecutive same-customer entries if desired)
3. Calculate raw duration for each entry
4. **Round each line item UP to the nearest quarter hour** (15 min)
5. Calculate total

#### Step 4: Output
```markdown
## Timesheet — {Day}, {Date}

| Customer/Category | Time | Duration | Description |
|-------------------|------|----------|-------------|
| Allego | 09:35–13:50 | 4:15 | Prep for renewal meeting |
| Allego (meeting) | 14:00–14:30 | 0:30 | Renewal alignment |
| Kiwa (meeting) | 15:00–15:45 | 0:45 | FLOW monthly sync |
| Internal (meeting) | 16:00–17:00 | 1:00 | NL quarterly |
| **Total** | | **6:30** | |
```

Duration format: `H:MM` — hours and minutes, each line rounded up to quarter hour.

## Calendar-Aware Behavior

### Timezone (Critical)
Detect the user's local timezone dynamically:
```powershell
[DateTimeOffset]::Now.Offset  # e.g., 02:00:00 = UTC+2
```
The system `current_datetime` is UTC. Always convert to local time before comparing against meeting times in the session log. Do NOT hardcode a timezone — detect it at runtime so the skill works for any user.

### Background Scheduler (primary)
The Perry scheduler (`.github/scripts/scheduler.ps1`) handles proactive calendar monitoring:
- Checks calendar every 5 minutes via `check-calendar.ps1`
- Fires **WPF toast notifications** ~10 min before meetings (works even when user is heads-down)
- Filters out personal events (gym, drinks, lunch)
- Config: `state/scheduler.json`

The scheduler handles **notification**. Perry handles **context and clock switching** when the user responds.

### On interaction after a meeting notification
When the user comes back after a toast fired (or mentions a meeting):
1. Share relevant customer context for the meeting
2. Ask: "Are you joining this one?"
3. If yes → switch the clock (see auto-switch below)
4. If no → keep current timer, don't ask again

### On interaction when a meeting has already started
When a scheduled meeting start time has passed:
1. Close current active entry with `endedAt` = meeting start time (retroactive)
2. **Ask when the meeting actually ended** — never assume scheduled end time
3. Start new entry with `startedAt` = meeting start time, `source: "calendar"`
3. Try to identify customer from meeting title/attendees:
   - Match attendee names/domains against known customers
   - Match meeting title keywords against customer names
4. If customer identified: `kind: "meeting", customer: "{name}"`
5. If internal (large attendee list, no customer match): `kind: "internal"`
6. If unclear: ask "What's this meeting about? Is it for a specific customer?"
7. Set `descriptionPending: true` — fill in after meeting ends

#### Overlapping meetings
If two meetings overlap:
- Surface both and ask: "You have overlapping meetings — which one are you attending?"
- Don't auto-switch into the wrong one

### On session resume (crash recovery)
If Perry finds an `active` entry with no `endedAt` from a previous session:
1. Show: "Found an open timer from earlier: {customer/kind} started at {time}"
2. Offer options: close at last known interaction time / close at a specific time / close now

## Notes
- Never auto-clock personal events (gym, drinks, lunch, personal growth)
- Timesheet files accumulate in `state/timesheet/` — one per day, kept as history
- The `#clock` command should be snappy — context loading is nice-to-have, not blocking
- If customer context folder doesn't exist yet, that's fine — just note it and move on
- **Cross-midnight:** On first interaction after midnight, check if yesterday's timesheet has an `active` entry. If so, close it at 23:59 of the previous day and ask if user wants to continue the same timer in today's file.

## Smoke Test

**Scenario 1: Basic customer clock-in**
- Trigger: User types `#clock Allego`
- Expected: Validates against Cust: categories. Asks what user is working on. Loads customer context if available. Starts timer. Outputs confirmation with time.
- Verify: `state/timesheet/2026-04-15.json` created with active entry. Kind = work, customer = Allego.

**Scenario 2: Switch between customers**
- Trigger: User types `#clock Fagron` while Allego timer is running
- Expected: Stops Allego timer (asks for description if pending). Starts Fagron timer. Shares Fagron context.
- Verify: Allego entry moved to entries[] with endedAt. Fagron is now active.

**Scenario 3: Non-customer category**
- Trigger: User types `#clock study`
- Expected: Recognized as non-customer kind. No customer context loaded. Timer starts.
- Verify: Active entry has kind=study, customer=null.

**Scenario 4: Calendar auto-switch**
- Trigger: User interacts with Perry at 13:55, meeting "Allego renewal" at 14:00
- Expected: Reminder at 13:55 with meeting details. On next interaction after 14:00, timer auto-switches to meeting+Allego with startedAt=14:00.
- Verify: Previous entry closed at 14:00. New entry source=calendar.

**Scenario 5: Timesheet generation**
- Trigger: User types `#timesheet` at end of day
- Expected: Closes active timer. Fills pending descriptions. Outputs table with durations rounded up to quarter hour.
- Verify: All durations are multiples of 0:15. Total sums correctly.

**Scenario 6: Unknown name**
- Trigger: User types `#clock Contoso`
- Expected: Not in Cust: categories or whitelist. Asks user to clarify.
- Verify: No timer started until clarified.

**Scenario 7: Session resume with open timer**
- Trigger: Perry starts and finds active entry from earlier
- Expected: Surfaces the open timer and asks how to close it.
- Verify: User can specify end time. Entry properly closed.

---

*Skill created: 2026-04-15*

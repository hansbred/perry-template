---
name: audit
description: "Periodic structure and link integrity checks. Auto-triggers at startup (7-day gate) or manually via #audit. Detects drift, classifies fixability, presents findings for approval before fixing. Use when user types #audit or at session start when overdue."
license: MIT
compatibility: perry
metadata:
  perry-category: meta
  skill-type: workflow
  user-invocable: true
  slash-command: null
  model: default
  proactive: true
---

# Auditor Agent

Periodic auditor that catches convention drift before it compounds. Convention + audit > rigid enforcement. Like a librarian who re-shelves and flags misplaced books.

## When to Use

- User types `#audit` — run full audit immediately
- Session start (start skill) — check `state/last-audit.json`, run if >7 days since last audit
- After large restructuring (new customer folders, knowledge reorganization)

## Process

### Step 1: Run Detection Scripts

Run three scripts from the repo root and capture their output:

```powershell
# 1. System consistency (text output — read and parse)
& ".github/scripts/check-consistency.ps1" 2>&1

# 2. Customer folder structure (text output — read and parse)
python ".github/scripts/audit-customer-folders.py" 2>&1

# 3. New checks: links, atomicity, orphans, stale entries (JSON output)
& ".github/scripts/run-audit.ps1"
```

### Step 2: Synthesize Findings

Merge results from all three scripts into a unified findings list. Classify each:

| Category | What It Checks | Source Script |
|----------|---------------|---------------|
| Index integrity | README.md completeness for content folders | check-consistency.ps1 |
| Skills & prompts | SKILL.md exists, registered, valid frontmatter | check-consistency.ps1 |
| State file health | Freshness of current.md, goals.md | check-consistency.ps1 |
| Referenced files | Critical files exist (state/log.md) | check-consistency.ps1 |
| Session log format | YYYY-MM-DD.md naming, header format | check-consistency.ps1 |
| Customer structure | README sections, naming, maps, must-read size, links | audit-customer-folders.py |
| Bidirectional links | Related sections link both ways | run-audit.ps1 |
| Knowledge atomicity | Customer Applications section exists and populated | run-audit.ps1 |
| Orphaned files | .md files not listed in their folder's README | run-audit.ps1 |
| Stale README entries | README links to files that don't exist | run-audit.ps1 |

### Step 3: Present Report

Show a structured summary:

```markdown
## Audit Report — {date}

**Summary:** {total} findings — {errors} errors, {warnings} warnings, {fixable} auto-fixable

### Errors (fix required)
- {path}: {message}

### Warnings (auto-fixable)
- {path}: {message} → **Fix:** {what would be done}

### Info (no action needed)
- {path}: {message}

**Say "fix all" to apply auto-fixable changes, or pick specific items.**
```

### Step 4: Fix on Command

When user approves fixes (all or selected):

1. **add-to-readme**: Read the file, generate a one-line description, add to the folder's README.md in the appropriate section
2. **remove-stale-entry**: Remove the line referencing the nonexistent file from README.md
3. **add-backlink**: Add a markdown link in the target file's Related section pointing back to the source
4. **add-related-section**: Append a `## Related` section with the backlink
5. **add-customer-applications-section**: Append an empty `## Customer Applications` section to the knowledge note

After fixing, re-run detection to verify fixes. Report what was changed.

### Step 5: Update Audit State

Write results to `state/last-audit.json`:

```json
{
  "lastRun": "2026-03-25T19:00:00Z",
  "findingsTotal": 12,
  "errors": 2,
  "warnings": 8,
  "info": 2,
  "fixable": 6,
  "fixed": 0
}
```

After fixes are applied, update `fixed` count.

### Step 6: Log to Session

Append to today's session log:

```markdown
## Audit: {date}
### Findings
- {N} total: {errors} errors, {warnings} warnings
### Fixed
- {path} — {what was fixed}
### Needs Attention
- {path} — {what needs human judgment}
### Files Changed
- `{path}` — {what changed}
```

## Startup Integration

The start skill checks at startup:

1. Read `state/last-audit.json`
2. If file missing or `lastRun` is >7 days ago → dispatch this audit as a background agent
3. Briefing mentions: "Audit found N issues (M fixable) — `#audit` to review" if findings exist and are unresolved
4. Don't block session start — audit runs in background

## Output Format

Structured markdown report (Step 3 format) presented in chat. Full JSON in `state/last-audit.json`.

## Smoke Test

**Scenario 1: Manual audit — clean repo**
- Trigger: User types `#audit`
- Expected: Runs all three scripts. Reports findings (likely some warnings). Presents fixable items with proposed actions.
- Verify: JSON output from run-audit.ps1 parses correctly. Summary counts match detail. `state/last-audit.json` updated.

**Scenario 2: Deliberate drift**
- Trigger: Create an orphan file in `knowledge/` not listed in README. Remove a Related backlink. Run `#audit`.
- Expected: Detects orphan (orphaned-file category) and missing backlink (related-links category). Both marked fixable.
- Verify: "fix all" adds file to README with description and restores backlink.

**Scenario 3: Startup auto-trigger**
- Trigger: Delete `state/last-audit.json` or set lastRun to 8 days ago. Start session with `#start`.
- Expected: Audit dispatched as background agent. Briefing mentions findings when agent completes.
- Verify: `state/last-audit.json` updated with new timestamp. Session log has audit entry.

---

*Skill created: 2026-03-25*

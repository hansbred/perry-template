---
name: dev
description: "Perry development session — triage issues, implement improvements, test. Gates access to protected system paths (.github/, copilot-instructions.md)."
license: MIT
compatibility: perry
metadata:
  perry-category: meta
  skill-type: workflow
  user-invocable: true
  slash-command: /dev
  model: default
  proactive: false
---

# Dev Session Skill

Dedicated sessions for improving Perry. Separates system development from daily work.

## Why This Exists

1. **Discipline.** Improvement ideas surface during work but acting on them mid-session breaks flow and skips prioritization. Dev mode forces a feedback loop: collect signals during work → prioritize with fresh eyes → then change. Not impulse-driven.
2. **Percolation.** Ideas that feel urgent in the moment often aren't. Logging the *why* — what does this solve, what value does it bring — forces clarity at capture time. Revisiting that reasoning days later is the real test. If the reasoning still holds and the problem was felt again, it's worth building. If it faded, close the issue.

**Protected paths** (`.github/`, `copilot-instructions.md`) are gated behind this skill. Perry does not edit them in normal work sessions unless the user explicitly overrides.

## When to Use

- User types `#dev`
- Scheduled development time for system improvements
- Triaging accumulated improvement ideas

## Process

### Step 1: Load Backlog

Gather everything in one view:

1. **GitHub Issues**: `gh issue list --state open`
2. **Perry project items**: `state/todos.md` → "Developing Perry" section
3. **Recent session logs**: scan last 3 session logs for any `#dev` or system improvement mentions

Present a combined, deduplicated backlog table:

```markdown
| # | Item | Source | Effort | Impact |
|---|------|--------|--------|--------|
```

Effort: XS / S / M / L / XL. Impact: Low / Medium / High.

### Step 2: Prioritize

Ask: "What's your read on priorities?" before suggesting an order. Then offer a recommendation if the user wants one.

Prioritization heuristics:
- **Meta-investments first** — things that improve all future sessions (process, structure, loading)
- **Daily friction next** — things that slow down every work session
- **Nice-to-have last** — polish, edge cases, housekeeping

### Step 3: Pick and Work

For each item, follow the full cycle. **Do not skip phases.**

#### 3a. Create Feature Branch

Before making any changes, create an isolated branch:

```bash
git checkout -b dev/{issue-number}-{slug}
```

- **Branch naming**: `dev/{issue-number}-{short-description}` (e.g., `dev/20-feature-branches`)
- If no GitHub issue exists: `dev/{slug}` (e.g., `dev/fix-linking-rules`)
- All dev work happens on this branch — master stays clean

If a feature branch for this issue already exists, check it out instead of creating a new one.

#### 3b. Validate — Does This Still Hold?

Before anything else, re-read the issue's logged reasoning (Problem + Value):

- **Is the problem still real?** Has it been felt again since logging? Or did it fade?
- **Is the value still clear?** Does the reasoning hold with fresh eyes?
- **Has anything changed?** Did another change already address this? Did the context shift?

If the answer is "not anymore" — close the issue with a note. No shame in that; percolation worked.

#### 3c. Deliberate — What and Why

Before touching any files:

- **Restate the problem.** What's broken or missing? What triggers this?
- **Define success.** What does it look like when this works? How would the user experience the difference?
- **Explore the design.** What are the options? What are the trade-offs? Use `#think` structure if the problem is fuzzy.
- **Identify failure modes.** What does a bad implementation look like? What would be worse than the current state?
- **Discuss with the user.** This is a conversation, not a spec review. Push back, ask questions, refine together.

#### 3d. Assess Impact

Before implementing:

- **Map affected files.** Which skills, instructions, scripts, conventions does this touch?
- **Check downstream effects.** Does changing this break other skills? Does it conflict with existing conventions?
- **Scope the change.** What's the minimum viable implementation? What can wait for a follow-up?

#### 3e. Implement

Make the change:

1. Read relevant files before editing — understand the current state
2. Implement the change
3. Commit with conventional commit message to the feature branch

#### 3f. Review Gate — Mandatory Before Merge

**No dev branch merges to master without passing review.** This is the quality gate.

Run the following checks (in parallel where possible):

1. **Structural audit**: `powershell .github/scripts/run-audit.ps1`
   - Verifies README indices, bidirectional links, file integrity
   - Must pass with no errors (warnings acceptable)

2. **Code review agent**: Launch a `code-review` agent on the diff:
   ```
   Agent: code-review
   Prompt: Review the diff between master and the current branch.
           Focus on: skill frontmatter validity, instruction contradictions,
           broken links, convention violations. This is a Perry system repo
           (markdown skills + scripts), not application code.
   ```
   - Review must surface no blocking issues
   - Informational findings are logged but don't block

3. **Smoke test walkthrough**: For each modified skill, mentally trace through its smoke test scenarios. Flag any that would fail.

Present review results to the user:
```
## Review Gate: dev/{branch}
- Audit: ✅ passed / ❌ {N} errors
- Code review: ✅ clean / ⚠️ {findings}
- Smoke tests: ✅ traced / ❌ {failures}
```

**User decides**: merge, fix issues, or abandon.

#### 3g. Merge to Master

After review gate passes and user approves:

```bash
git checkout master
git merge dev/{branch} --no-ff -m "feat: #{issue} {description}"
git push origin master
git branch -d dev/{branch}
git push origin --delete dev/{branch}
```

- Use `--no-ff` to preserve branch history in the merge commit
- Close the GitHub Issue: `gh issue close {number} --comment "Merged from dev/{branch}"`
- Delete the feature branch (local + remote) after successful merge

**Between items:** Check remaining time and backlog. User decides whether to pick another or wrap up.

### Step 4: Wrap Up

At the end of a dev session:

1. Update relevant project files if new content was created
2. Note what was done and what's still open
3. If work is in progress on a branch: push the branch, note it for next session
4. Use `#checkpoint` or `#end` as normal — `#end` on a feature branch uses lightweight mode (commit + push, no state updates)

## Mid-Session Issue Logging (for Work Sessions)

When Perry detects system improvement discussion during a **non-dev** session (signals: "the skill should...", "can you update the instructions...", complaints about Perry behavior, "it would be better if..."):

1. Acknowledge the insight
2. Draft a GitHub Issue with structured reasoning:
   - **Title:** Clear, actionable description
   - **Problem:** What's broken or missing? What triggered this observation?
   - **Value:** What would be different if this were solved? Why does it matter?
   - **Context:** What were we doing when this came up? (link to session log)
3. Ask: "Want me to log this for a dev session?"
4. If yes: `gh issue create --title "..." --body "..."`
5. Resume the actual work

This logged reasoning becomes the maturity record. When the issue is picked up in a dev session, the first question is: "Does this still hold?"

**Do not implement system changes mid-work-session** unless the user explicitly says "do it now" or "override."

## Smoke Test

**Scenario 1: Full dev session**
- Trigger: User types `#dev`
- Expected: Loads open issues + Perry backlog items. Presents combined table. Asks for priority read. Creates feature branch for selected item. Implements. Runs review gate. Merges on approval.
- Verify: Feature branch created and deleted. Merge commit on master with `--no-ff`. Issues closed on GitHub. Files changed are in `.github/` or system paths. Audit passes. Commits use conventional format.

**Scenario 2: Mid-session detection**
- Trigger: During customer work, user says "Perry should handle this differently"
- Expected: Perry offers to log as issue. Does NOT start editing skills or instructions.
- Verify: Issue created on GitHub. No `.github/` files modified. Work session continues.

**Scenario 3: Explicit override**
- Trigger: During work session, user says "just fix the skill now"
- Expected: Perry implements the change despite not being in dev mode.
- Verify: Change made. No issue created (user chose direct action).

**Scenario 4: Review gate catches problems**
- Trigger: Dev changes break a README index or introduce a skill frontmatter error.
- Expected: Review gate reports the issue. User asked to fix before merge. Branch not merged until clean.
- Verify: Master remains clean. Fix committed on the branch. Second review pass succeeds.

**Scenario 5: Abandoned branch**
- Trigger: User starts dev work, decides mid-way to abandon.
- Expected: Branch deleted. Master untouched. Issue stays open for future attempt.
- Verify: `git branch` shows no leftover branch. Master has no partial changes.

---

*Skill created: 2026-03-23*
*Updated: 2026-03-30 — feature branches + mandatory review gate (#20)*

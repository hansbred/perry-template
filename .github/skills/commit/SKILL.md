---
name: commit
description: "Review changes and create clean git commits. Use when user types /commit or asks to commit changes. Creates well-structured commits with proper messages."
license: MIT
compatibility: perry
metadata:
  perry-category: work
  skill-type: workflow
  user-invocable: true
  slash-command: /commit
  model: default
  proactive: false
---

# Commit Skill

Review changes and create clean, well-structured git commits.

## When to Use

- User types `/commit`
- User asks to "commit changes" or "save to git"
- After completing a piece of work

## Process

### Step 1: Check Current Status
```bash
git status --short
git diff --stat
```

Review what's changed:
- New files
- Modified files
- Deleted files

### Step 2: Review Changes
```bash
git diff
```

Understand what changed and why. Group related changes.

### Step 3: Check Recent History
```bash
git log --oneline -5
```

Match the repository's commit style.

### Step 4: Create Logical Commits

Group files by type and create separate commits:

| Category | Files | Commit Type |
|----------|-------|-------------|
| Features | New functionality | `feat:` |
| Bug fixes | Fixes | `fix:` |
| Documentation | `*.md`, docs | `docs:` |
| Configuration | Config files | `chore:` |
| State/Sessions | `state/`, `sessions/` | `chore:` |

### Step 5: Stage and Commit

For each group:
```bash
git add <specific files>
git commit -m "$(cat <<'EOF'
<type>: <short description>

<optional longer description>

Co-Authored-By: Claude <noreply@anthropic.com>
EOF
)"
```

### Step 6: Push (if requested)

Check the current branch first:
```bash
git branch --show-current
```

**If on a feature branch** (e.g., `dev/*`):
```bash
git push -u origin {branch-name}
```

**If on master:**
```bash
git push origin master
```

## Commit Message Guidelines

**Format:**
```
<type>: <description>

[optional body]

Co-Authored-By: Claude <noreply@anthropic.com>
```

**Types:**
- `feat:` — New feature
- `fix:` — Bug fix
- `docs:` — Documentation
- `chore:` — Maintenance, config, state updates
- `refactor:` — Code restructuring
- `test:` — Tests

**Good examples:**
- `feat: add email notification system`
- `fix: resolve login timeout issue`
- `docs: update API documentation`
- `chore: session log and state update`

**Bad examples:**
- `update` (too vague)
- `fixed stuff` (not descriptive)
- `WIP` (don't commit work in progress)

## Output Format

```
**Changes:**
- {file 1}: {what changed}
- {file 2}: {what changed}

**Commits created:**
1. `<type>: <message>`
2. `<type>: <message>`

{Pushed to origin/main | Ready to push}
```

## Smoke Test

**Scenario 1: Multiple logical groups of changes**
- Trigger: User types `#commit` with changes spanning state files, a new knowledge note, and a session log.
- Expected: Groups changes into separate commits (e.g., `docs: add cross-workspace security note` + `chore: session log and state update`). Each commit has conventional type prefix and Co-authored-by trailer.
- Verify: Multiple commits. Each contains only related files. Conventional format. Trailer present.

**Scenario 2: Single logical change**
- Trigger: User types `#commit` after editing one file.
- Expected: One commit with descriptive message and appropriate type.
- Verify: Exactly one commit. Message is descriptive (not "update" or "changes").

---

*Skill created: 2026-01-22*

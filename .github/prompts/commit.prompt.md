---
description: Review changes and create clean git commits
agent: agent
model: Claude Sonnet 4.6 (copilot)
---

# Git Commit Workflow

Review uncommitted changes and create logical, well-organized commits.

## Instructions

### 1. Check Current State
Run `git status --short` and `git diff --stat` to see all changes.

### 2. Group Changes
Identify logical groupings:

| Group | Files | Commit Type |
|-------|-------|-------------|
| Features/Scripts | New functionality | `feat:` |
| Content | `knowledge/`, `reference/`, research docs | `content:` |
| Documentation | `*.md` (non-state) | `docs:` |
| Config/Maintenance | Config files | `chore:` |
| State/Sessions | `state/`, `sessions/` | `chore:` |

### 3. Create Commits
For each logical group, stage and commit:
```
git add <relevant-files>
git commit -m "<type>: <short description>"
```

### 4. Commit Order
1. Dependencies first (if B uses A, commit A first)
2. Features before docs
3. Content before state
4. **State/sessions always last**

### 5. Push (if requested)
After all commits: `git push`

### 6. Verify
Show `git log --oneline -5` to confirm.

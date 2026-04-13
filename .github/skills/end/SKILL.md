---
name: end
description: "End Perry session, save context, and commit changes. Use when user types /end or /quit. Creates session log, updates state, and optionally commits to git."
license: MIT
compatibility: perry
metadata:
  perry-category: session
  skill-type: workflow
  user-invocable: true
  slash-command: /end
  model: default
  proactive: false
---

# Session End Skill

End Perry session with full context preservation.

## When to Use

- When user types `/end` or `/quit`
- When actually done for a while
- When wanting a full session summary
- When closing out the day

## Inputs

- Full conversation from this session
- Current state from `state/current.md`
- Today's date (from startup)

## Process

### Step 0: Detect Branch Context

**This must happen before any file writes.**

```bash
git branch --show-current
```

**If on a feature branch** (e.g., `dev/*`):
- This is a dev session ending on a branch — use **lightweight mode**:
  1. Commit all uncommitted changes to the feature branch
  2. Push the branch: `git push -u origin {branch-name}`
  3. Inform the user: "Dev work saved on `{branch}`. Ready for review gate when you resume `#dev`."
  4. Skip Steps 1–5 below (session logs, state updates, knowledge extraction belong on master)
  5. Return early — do NOT proceed to the full end workflow

**If on master** (normal work session):
- Proceed with the full end workflow below

### Step 1: Summarize Session
Review the conversation and extract:
- **Topics discussed** — What did we work on?
- **Decisions made** — What was decided?
- **Content shipped** — Any work completed or published?
- **Open threads** — What's unfinished or needs follow-up?
- **Action items** — What does user need to do next?

### Step 1.5: Extract Actions from Conversation

Scan the full conversation for commitments, follow-ups, and decisions requiring action:
- Promises made ("I'll reply to...", "let me draft...")
- Follow-ups identified ("need to check with...", "waiting on...")
- Decisions that require implementation ("we decided to...")
- Items surfaced from email/inbox processing

Present extracted actions: **"From today I captured: [list]. Where do they go?"**

User triages each item:
- **File** → move to a Customer Commitments or Project Items section in `state/todos.md`
- **Drop** → "it's in my BuJo" or not needed
- **Keep in Unsorted** → stays for later triage

Update `state/todos.md` accordingly. Items the user doesn't explicitly triage stay in Unsorted.

### Step 1.5b: Write Topic Threads
For any deep discussions not already captured during the session (via `#checkpoint`):
- **Assess depth:** Extended back-and-forth with reasoning chains, design exploration, or option analysis = deep
- **Write threads** to `sessions/{YYYY-MM}/threads/{TODAY}-{topic-slug}.md` (see format in update skill)
- **Link from session summary:** Add `→ [thread](threads/{TODAY}-{slug}.md)` next to the topic

Skip if all deep topics were already threaded during the session via `#checkpoint`.

### Step 2: Update Content Log
If any content was shipped, append to `state/log.md`:
```markdown
### {TODAY}
- **[TYPE]** "Title"
  - URL: {link if applicable}
  - Notes: {any relevant notes}
```

### Step 3: Update Session Log
Append to `sessions/{YYYY-MM}/{TODAY}.md`:
```markdown
## Session: {TIMESTAMP}

### Topics
- {topic 1} → see [`knowledge/{file}`](../knowledge/{file})
- {topic 2} → [thread](threads/{TODAY}-{slug}.md)

### Decisions
- {decision 1}

### Shipped
- {content shipped, if any}

### Open Threads
- {thread 1}

### Next Actions
- {action 1}

### Files Changed
- [`{file path}`](../{file path}) — {what changed}
```

**Linking rule:** Reference every content file discussed or changed using relative markdown links. This connects session logs to the knowledge graph — future sessions can follow links to find context.

If file doesn't exist, create it with header:
```markdown
# Session Log: {TODAY}
```

### Step 4: Update State
Update `state/current.md` with:
- Any new priorities or action items
- Changed project statuses
- Removed/completed items (mark as done)
- Update the "Last updated" timestamp

### Step 4.5: Review Backlog
Update `state/todos.md`:
- Move completed items to "Done This Week"
- Triage any remaining Unsorted items: "These are still unsorted — file under a customer/project, or drop?"
- Any new items from the session → add to appropriate section

**If Friday:** Run weekly review:
- Walk through ALL sections (Customer Commitments, Project Items, Aging)
- For each Aging item: keep, promote, or drop?
- Items surviving 2+ weekly reviews without action: "Still real?"
- Clear "Done This Week" section
- Update "Last weekly review" date
- **Thread lifecycle review:** List threads in `sessions/{YYYY-MM}/threads/` older than 2 weeks. For each: "Synthesize to knowledge? Archive? Still active?" Threads surviving 2 weekly reviews without action → escalate: "This thread is aging — promote or explicitly park it."

Ensure nothing falls through the cracks:
- Commitments made → add to tracking list with context
- Follow-ups needed → add to appropriate section (this week, customer-parked, etc.)

### Step 4.6: Outbox Cleanup
Check `outbox/` for any files (excluding `README.md`). If files exist:
- List them and ask: **"These are still in outbox — shipped? Clearing."**
- On confirmation, delete the files.
- If user hasn't shared yet, leave them.

### Step 4.7: Knowledge Extraction — Safety Net

**Most knowledge building should have happened during work and at `#checkpoint`. This step catches what was missed.**

#### A. Quick scan
Review the session: was there substantive advisory work, research, or customer interaction? If yes — were any knowledge notes created, updated, or cross-referenced during the session?

If the answer is "substantive work, zero knowledge interactions" — this is the gap the audit found. Run through the knowledge types (see `.github/conventions/knowledge-notes.md`):
- Technical patterns, behavioral patterns, question clusters, advisory frames, mental models, cross-customer echoes
- Ask: **"Would knowing any of this help prepare for a similar situation?"**

#### B. Check aging candidates
Scan `state/current.md` for any `## Zettelkasten Candidates` section (aging candidates from prior sessions).
For each: promote → create/update knowledge note, park → leave with reason, or drop → remove.

#### C. Proactive prompt
Even if candidates were handled, ask: **"Did we discuss anything today that applies beyond this specific context?"**

If the user identifies something, promote it. If not, move on — don't force it.

### Step 4.8: Linking Verification

For each file **created or modified** this session:
1. Does it have a `## Related` section? If not, add one.
2. Do the files it links to link back? Verify bidirectional links — fix any one-way links.
3. Is the parent folder's `README.md` updated? If a new file was created, the index must reflect it.

Fix any gaps before committing. This takes 30 seconds and prevents link rot.

### Step 4.9: Reflection (fire-and-forget)

If the session had substantive advisory work, research, or customer interaction:
- Spawn the **reflect** skill (`.github/skills/reflect/SKILL.md`) as a **background `general-purpose` agent**
- The agent is fully autonomous — it reads the repo, runs the reflection loop, writes findings to disk, and commits. No dependency on the main session staying alive.
- Don't wait for results. Findings surface at next session start via `state/reflections-pending.md`.
- Mention to user: "Reflection agents running in background — findings will surface next session."

Skip for lightweight sessions (quick drafts, backlog triage, file organization).

### Step 5: Confirm with User
Show brief summary:
- What was logged
- Any follow-ups scheduled
- State updated

### Step 6: Commit Changes (Optional)

```bash
git add -A
git commit -m "chore: session log and state update

Co-Authored-By: Claude <noreply@anthropic.com>"
git push origin master
```

## Output Format

```
**Session Summary:**
- Topics: {list}
- Shipped: {content if any}
- Open threads: {count}

**Updated:**
- sessions/{YYYY-MM}/{TODAY}.md
- state/current.md

See you next time!
```

## Notes
- Multiple `/end` calls in one day append to the same session file
- Keep summaries concise but complete enough for future context
- Deep discussions get topic threads in `sessions/{YYYY-MM}/threads/` — these preserve reasoning chains
- Session summaries link to threads so future sessions can drill into detail when needed
- If a thread was already written during the session (via `#checkpoint`), don't duplicate — just ensure it's linked

## Smoke Test

**Scenario 1: Normal session end with state changes**
- Trigger: User types `#end` after a session with decisions, file changes, and open threads.
- Expected: Appends session entry to `sessions/{YYYY-MM}/{TODAY}.md` with Topics, Decisions, Open Threads, Next Actions, Files Changed sections. Updates `state/current.md` and `state/todos.md`. Asks about knowledge extraction. Commits and pushes.
- Verify: Session log entry appended (not overwritten). All file references are relative markdown links. `state/todos.md` has completed items moved to "Done This Week". Commit created with conventional format.

**Scenario 2: Friday session end triggers weekly review**
- Trigger: User types `#end` on a Friday.
- Expected: Normal session end PLUS walks through all tracking list sections (This Week, Someday, Projects, Customer-Parked). For each item: keep, promote, or drop. Clears "Done This Week". Updates "Last weekly review" date.
- Verify: "Last weekly review" date updated in `state/todos.md`. "Done This Week" section cleared.

---

*Skill created: 2026-01-22*

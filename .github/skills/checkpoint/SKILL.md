---
name: checkpoint
description: "Quick context checkpoint without ending session. Use when user types #checkpoint. Saves progress to session log and updates state if needed."
license: MIT
compatibility: perry
metadata:
  perry-category: session
  skill-type: workflow
  user-invocable: true
  slash-command: "#checkpoint"
  model: default
  proactive: false
---

# Checkpoint Skill

Lightweight save without ending the session. Use frequently to preserve context.

## When to Use

- User types `#checkpoint`
- After finishing a chunk of work
- Before switching contexts
- Every hour or so during long sessions
- When context is running low

## Process

### Step 0: Detect Branch Context

Check the current branch before any file writes:
```bash
git branch --show-current
```

**If on a feature branch** (e.g., `dev/*`):
- Use **lightweight mode**: only extract signal to the session log (Steps 1-3) and commit+push (Step 8)
- **Skip Steps 4-6** (state updates, action extraction) — state files belong on master
- Skip Step 5 (pattern candidate check) — knowledge promotion happens at `#end` on master

**If on master**: proceed with all steps normally.

### Step 1: Extract Signal
Scan the recent conversation and actively extract:
- **Decisions made** — what was decided and why (brief rationale)
- **Findings** — new information learned, conclusions reached
- **Open questions** — unresolved issues surfaced during discussion
- **Files created/modified** — what changed in the workspace
- **Topics worked on** — as context for the above

Don't just list topic names. Pull out the *substance*.

### Step 2: Assess Topic Depth
For each topic discussed since last checkpoint, assess depth:
- **Shallow** (< 5 exchanges, informational) → session summary only
- **Deep** (extended back-and-forth, design exploration, reasoning chain) → write a **topic thread**
- **Decision made** → ensure captured in session summary + relevant content area

If a deep discussion occurred, proactively say: *"That was a substantive discussion — I'll log a detailed thread."*

### Step 3: Write Topic Threads (if applicable)
For deep discussions, create `sessions/{YYYY-MM}/threads/{TODAY}-{topic-slug}.md`:
```markdown
# Thread: {Topic Title}
**Date:** {TODAY} | **Participants:** [user], [assistant]

## Starting Point
{What prompted this discussion — the question or trigger}

## Discussion
{Reasoning chain — not verbatim, but preserving the logic flow}
{Options considered, with why each was accepted/rejected}
{User's pushbacks and how they shaped the thinking}
{Key quotes or framings worth preserving}

## Conclusions
{What was decided or designed}

## Open Questions
{What remains unresolved}
```

### Step 4: Append to Session Log
Get today's date: `Get-Date -Format yyyy-MM-dd` and current time: `Get-Date -Format HH:mm`.

Append to `sessions/{YYYY-MM}/{TODAY}.md`:
```markdown
## Update: {HH:mm}
### Topics
- {topic} → see [`knowledge/{file}`](../knowledge/{file})
### Decisions
- {decision — rationale in ≤10 words}
### Findings
- {finding}
### Open Questions
- {question}
### Files Changed
- [`{file path}`](../{file path}) — {what changed}
```
If threads were written, add: `→ Thread: [topic](threads/{TODAY}-{slug}.md)`

**Linking rule:** Reference every content file discussed or changed using relative markdown links. This connects session logs to the knowledge graph.

If file doesn't exist, create with header: `# Session Log: {TODAY}`

### Step 5: Knowledge Extraction

**This is where the knowledge layer grows. Don't skip it.**

After extracting findings, check for knowledge to build. See `.github/conventions/knowledge-notes.md` for the full knowledge types (technical patterns, behavioral patterns, question clusters, advisory frames, mental models, cross-customer echoes).

#### A. Check existing knowledge notes
Read `knowledge/README.md`. Does anything from this session connect to an existing note?
- **Yes → update it**: add a Customer Application, new evidence, expanded insight, or cross-reference. This counts as a knowledge interaction.
- **No → continue to B.**

#### B. Recognize new knowledge
Ask: **"Would knowing this help me prepare for a similar situation?"**

Signals:
- Same problem surfaced with a different customer before
- A reframe or mental model that changed the conversation
- A technical limitation or workaround that others will hit
- A cluster of questions that appeared together (prep material)
- A behavioral cue — how a stakeholder reacted, what triggered a concern
- Advice given that could be reused in a different context

If yes: **create the knowledge note now** while context is fresh. Follow the knowledge-notes convention (atomic, generalizable, Customer Applications + Related sections). Update `knowledge/README.md`.

If the insight is still forming (not enough evidence yet), append a `### Zettelkasten Candidates` section to the session log instead:
```markdown
### Zettelkasten Candidates
- "{one-line pattern description}" — from {topic context}
```

#### C. Touch target
Aim for 2-3 knowledge interactions per substantive session (create, update, or cross-reference). If a session had real advisory work and zero knowledge interactions, something was missed.

### Step 5.5: Extract Actions from Discussion

Scan recent conversation for commitments, follow-ups, or action items:
- Promises made, follow-ups identified, decisions requiring action
- Items surfaced from email/inbox processing

If actions found, add to the **Unsorted** section of `state/todos.md` and mention:
"Added to backlog: {item}"

Keep it lightweight — no triage prompt at checkpoint. Triage happens at `#end`.

### Step 6: Update State (if needed)
Only update `state/current.md` if something actually changed:
- New priority or changed status
- Completed item

Update `state/todos.md` if:
- New trackable item surfaced
- Item completed or no longer relevant
- Item needs to move between sections

Skip if nothing material changed.

### Step 7: Confirm (minimal)
One line: "Checkpointed: {brief description}"
If threads were written, add: "Thread logged: {topic}"

No full summary. No "next actions" list. Just confirm the save.

### Step 8: Commit and Push

Commit the checkpoint to the current branch:

```bash
git add -A
git commit -m "chore: checkpoint — {brief description}"
```

If on a feature branch (not master): push to the branch to preserve work:
```bash
git push -u origin {branch-name}
```

If on master: push is optional (user decides at `#end`).

## Output Format

```
Checkpointed: {2-5 word description of what was saved}
Thread logged: {topic name} (if applicable)
```

## Notes
- This is intentionally lightweight
- Don't use for full session wrap-up (use `#end` for that)
- Multiple updates per day append to the same session file
- Topic threads preserve reasoning chains that session summaries compress away
- Threads go in `sessions/{YYYY-MM}/threads/` — named `{YYYY-MM-DD}-{topic-slug}.md`
- When in doubt about whether something is "deep enough" for a thread, err toward writing one — context is cheap, lost reasoning is expensive

## Smoke Test

**Scenario 1: Mid-session checkpoint with deep discussion**
- Trigger: User types `#checkpoint` after an extended technical discussion (10+ exchanges).
- Expected: Extracts decisions, findings, and open questions. Creates topic thread in `sessions/{YYYY-MM}/threads/`. Appends `## Update: {HH:mm}` entry to `sessions/{YYYY-MM}/{TODAY}.md`. Links to thread. Confirms with one line.
- Verify: Session log has update entry with all sections. Thread file exists in `sessions/{YYYY-MM}/threads/`. File references use relative markdown links. Confirmation is one line.

**Scenario 2: Lightweight checkpoint — no deep topics**
- Trigger: User types `#checkpoint` after minor file edits and a quick question.
- Expected: Appends brief update to session log. No thread created. State files only updated if something material changed.
- Verify: Session log entry concise. No thread file created. State files unchanged if nothing material happened.

---

*Skill created: 2026-01-22*

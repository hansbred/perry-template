---
description: Quick checkpoint — save progress without ending session
---

# Context Checkpoint

Save progress without ending the session. Extracts signal aggressively — decisions, findings, open questions — not just topic names.

## Instructions

### 1. Extract Signal
Scan the recent conversation and actively extract:
- **Decisions made** — what was decided and why (brief rationale)
- **Findings** — new information learned, conclusions reached
- **Open questions** — unresolved issues surfaced during discussion
- **Files created/modified** — what changed in the workspace
- **Topics worked on** — as context for the above

Don't just list topic names. Pull out the *substance*.

### 2. Assess Depth
For each topic since last checkpoint:
- **Shallow** (< 5 exchanges, informational) → session log bullets are enough
- **Deep** (extended back-and-forth, design exploration, reasoning chain) → write a topic thread

If a deep discussion occurred, proactively say: *"That was a substantive discussion — I'll log a detailed thread."*

### 3. Write Topic Threads (if applicable)
For deep discussions, create `sessions/threads/{TODAY}-{topic-slug}.md`:
```markdown
# Thread: {Topic Title}
**Date:** {TODAY} | **Participants:** [user], [assistant]

## Starting Point
{What prompted this discussion}

## Discussion
{Reasoning chain — not verbatim, but preserving logic flow}
{Options considered, why each was accepted/rejected}
{Key framings worth preserving}

## Conclusions
{What was decided or designed}

## Open Questions
{What remains unresolved}
```

### 4. Append to Session Log
Run `Get-Date -Format yyyy-MM-dd` to get today's date and `Get-Date -Format HH:mm` to get the current time.

Append to `sessions/{TODAY}.md` (create if missing with `# Session Log: {TODAY}` header):
```markdown
## Update: {HH:mm}
### Topics
- {topic}
### Decisions
- {decision — rationale in ≤10 words}
### Findings
- {finding}
### Open Questions
- {question}
### Files Changed
- {file path — what changed}
```
If threads were written, add: `→ Thread: [topic](sessions/threads/{TODAY}-{slug}.md)`

### 5. Knowledge Extraction
Check for knowledge to build (see `.github/conventions/knowledge-notes.md` for types):
1. Read `knowledge/README.md` — does anything from this session connect to an existing note? If yes, update it.
2. Ask: "Would knowing this help prepare for a similar situation?" — if yes, create a knowledge note now.
3. If the insight is still forming, flag as Zettelkasten Candidate in the session log.
4. Aim for 2-3 knowledge interactions per substantive session.

### 6. Update State (if needed)
Only update `state/current.md` if something materially changed (new thread, completed item, changed priority). Skip if nothing shifted.

### 7. Confirm (minimal)
One line: "Checkpointed: {2-5 word description}"
If threads were written, add: "Thread logged: {topic}"
If synthesized, add: "Synthesized: {topic} → {path}"

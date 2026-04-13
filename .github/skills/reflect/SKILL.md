---
name: reflect
description: "Spawn background reflection agents after substantive work. Two agents with independent context windows re-examine the session: one finds missed connections, one identifies knowledge gaps. Findings are appended to the session log. Use at #checkpoint (optional), at #end (always for substantive sessions), or manually via #reflect."
license: MIT
compatibility: perry
metadata:
  perry-category: research
  skill-type: workflow
  user-invocable: true
  slash-command: null
  model: default
  proactive: true
---

# Reflect — Post-Interaction Reflection Agents

Spawn background agents that re-examine the session with fresh context. Each agent gets its own context window and approaches the work from a different angle — the whole point is to see what a different frame surfaces.

## When to Use

- **At `#end`:** Always for sessions with substantive advisory work, research, or customer interaction
- **At `#checkpoint`:** Optional — after deep work chunks where reflection would add value
- **Manual:** User says `#reflect` or "what did we miss?"
- **Proactive:** After extended customer advisory exchanges (10+ substantive turns), consider triggering without being asked

## Design Principles

- **Independent context.** Each agent loads the repo indices fresh — they see what the session didn't.
- **Autonomous.** Agents don't ask for permission. They think, then report findings.
- **Lightweight output.** Findings are brief — a list of connections or gaps, not essays.
- **Additive, not corrective.** These agents aren't second-guessing. They're widening the lens.

## Process

### Step 1: Build Session Summary

Before spawning agents, compile a brief session summary (reuse from checkpoint/end if available):
- Topics discussed (one line each)
- Decisions made
- Findings / conclusions reached
- Open questions
- Files loaded during the session
- Knowledge notes touched (if any)

This summary is the input for both agents.

### Step 2: Reflection Loop — Run Until Saturated

Reflection runs in rounds. Each round spawns agents in parallel. The loop continues until a round produces **no new findings** — that's saturation. A hard ceiling of **5 rounds** prevents runaway costs.

#### Round 1: Broad Sweep

Launch two agents in parallel using `explore` agent type (lightweight, file access, fast).

**Agent: Connector**

Purpose: Find knowledge relevant to the session but not surfaced.

```
You are a reflection agent for a knowledge management system called Perry. Your job is to find connections that the session missed.

## Session Summary
{session_summary}

## Files Loaded During Session
{files_loaded}

## Your Task

1. Read `knowledge/README.md` — scan every note title, description, and tags
2. Read `reference/README.md`
3. Read `reference/customers/README.md`
4. For each knowledge note or reference file relevant to the session but NOT loaded:
   - State which note and why it's relevant
   - What it could have added (one sentence)
5. Check: do any session findings UPDATE or CONTRADICT existing knowledge notes? Flag which and what changed.

## Output Format

### Missed Connections
- **[note-name.md]** — {why relevant, what it would have added}

### Knowledge Updates Needed
- **[note-name.md]** — {what finding changes or extends this note}

If no connections found, say "NO_NEW_FINDINGS". Be selective — only flag genuinely useful connections, not tenuous links.
```

**Agent: Scout**

Purpose: Identify knowledge gaps — questions without corresponding knowledge.

```
You are a reflection agent for a knowledge management system called Perry. Your job is to identify gaps in the knowledge base based on what was discussed.

## Session Summary
{session_summary}

## Current Knowledge Index
{paste knowledge/README.md content}

## Your Task

1. Compare session topics, findings, and open questions against the knowledge index
2. Identify:
   a. Topics with NO corresponding knowledge note that SHOULD have one (reusable, likely to recur)
   b. Existing notes that are THIN or MISSING NUANCE based on this session
   c. Research directions that would fill gaps between existing notes
3. For each gap: how likely to come up again? (high/medium/low)

## Output Format

### New Knowledge Candidates
- **{proposed title}** — {what it captures, why it matters} [likelihood: high/medium/low]

### Enrichment Opportunities
- **[existing-note.md]** — {what's missing, what would improve it}

### Research Directions
- **{topic}** — {what to investigate, suggested approach}

If no gaps found, say "NO_NEW_FINDINGS". Be selective — not every topic needs a note.
```

#### Round 2+: Follow the Threads

After each round, check: did agents produce new findings?

- **If NO_NEW_FINDINGS from all agents → stop.** Saturation reached.
- **If findings exist → spawn follow-up agents** that go deeper on the most substantive findings.

For each substantive finding from the previous round, spawn a **Deepener** agent:

```
You are a follow-up reflection agent. A previous reflection round identified this connection/gap:

## Finding
{specific finding from previous round}

## Accumulated Findings So Far
{all findings from all previous rounds — so you don't repeat them}

## Your Task

1. Read the specific knowledge note(s) mentioned in the finding
2. Follow THEIR Related links — check those connected notes too
3. Look for second-order connections: does this finding chain to other topics?
4. Check: does this finding suggest a PATTERN across multiple notes?

Report ONLY findings that are NEW — not already in the accumulated list.
If nothing new, say "NO_NEW_FINDINGS".
```

**Saturation rule:** A round where ALL agents return NO_NEW_FINDINGS ends the loop.

**Hard ceiling:** Maximum 5 rounds. If still finding new things at round 5, log remaining threads as research candidates rather than continuing.

#### Typical behavior

- Shallow session (drafting, quick questions): Round 1 finds little → stops at round 1
- Normal advisory session: Round 1 finds 3-5 items → Round 2 deepens 1-2 → Round 3 saturates
- Deep cross-cutting session: May reach rounds 3-4 before saturation

### Step 3: Persist Findings Autonomously

**Critical: The reflection loop must be self-contained.** The main session may have ended. The user may have closed the laptop. The agents must write their own findings to disk without any human in the loop.

After saturation, the orchestrating agent:

1. **Append to session log** (`sessions/{YYYY-MM}/{TODAY}.md`):
```markdown
### Reflections (automated — {N} rounds, {timestamp})

**Connections found:**
- {list of missed connections and knowledge updates needed}

**Knowledge gaps:**
- {list of new note candidates, enrichment opportunities, research directions}
```

2. **Write actionable items to `state/reflections-pending.md`** (create if missing):
```markdown
# Pending Reflections

Items surfaced by reflection agents. Processed at next session start via daily-briefing.

## {DATE} — {session topic summary}
- [ ] Update [note-name.md] — {what to change}
- [ ] Research: {topic} — {why, suggested approach}
- [ ] Create note: {proposed title} — {what it captures}
```

3. **Execute safe updates immediately** — if a finding is a simple additive update (adding a Customer Application to an existing note, adding a cross-reference), do it now. Only queue items that need human judgment (new notes, structural changes, research directions).

4. **Commit and push:**
```bash
git add -A
git commit -m "chore: reflection findings from {TODAY}

Co-authored-by: Copilot <223556219+Copilot@users.noreply.github.com>"
git push origin master
```

### Step 4: Surface at Next Session

The daily-briefing skill checks `state/reflections-pending.md`:
- If it exists and has unchecked items → surface as nudges: "Reflection from {date} found: {summary}. Process now?"
- When the user addresses an item, check it off or remove it
- Items older than 14 days without action → flag as stale

## Configuration

Tunable parameters (adjust based on experience):
- **Initial agents:** 2 (Connector + Scout) — add a Challenger ("what might we be wrong about?") if sessions tend toward confirmation bias
- **Max rounds:** 5 (increase if saturation consistently takes 4+)
- **Deepener threshold:** Only follow up findings that are genuinely substantive — don't spawn a deepener for a minor cross-reference
- **Trigger threshold:** Consider auto-triggering after 10+ substantive turns without explicit #reflect
- **Customer scoping:** For customer-heavy sessions, give the Connector agent the specific customer README too

## Notes

- Agents use `explore` type — fast, file-access only, no side effects
- Round 1 agents run in parallel — ~30 seconds. Full loop typically 1-3 minutes.
- Findings may overlap across rounds — that's fine, convergent findings are stronger signal
- Don't suppress "no findings" results — saturation at round 1 means the session was well-connected
- The session summary should be honest about what was discussed, not just what was decided — agents need the messy parts too
- Each round's agents get the accumulated findings from all prior rounds — prevents repetition

## Smoke Test

**Scenario 1: Post-end reflection on customer advisory session**
- Trigger: #end after a [customer] capacity discussion. 3 knowledge notes were loaded, 15 exist.
- Expected: Connector identifies 2-3 relevant notes not loaded (e.g., scaling strategies, copilot isolation). Scout identifies 1 gap (e.g., no note on customer-specific capacity patterns). Both complete in <60 seconds.
- Verify: Session log has `### Reflections` section. Actionable items listed. Research candidates added to state/current.md.

**Scenario 2: Reflection finds nothing**
- Trigger: #reflect after a simple drafting session (no advisory work).
- Expected: Both agents report minimal or no findings. Session log gets a brief "No significant findings" reflection entry.
- Verify: No false positives. No noise.

**Scenario 3: Reflection finds a contradiction**
- Trigger: Session discussed a Fabric feature that contradicts an existing knowledge note.
- Expected: Connector flags the contradiction. The note gets updated immediately (not just logged).
- Verify: Knowledge note updated. Session log records the correction.

---

*Skill created: 2026-04-10*

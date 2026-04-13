---
name: synthesize
description: "Compress a topic into a permanent reference file. Pulls from conversation + existing files, writes a compressed summary to the appropriate content location (knowledge/, reference/customers/, reference/projects/), and updates all relevant README indices. Use when a discussion has produced insights worth preserving beyond session logs, when a topic thread has matured into permanent reference material, or when user says 'synthesize this', 'write this up', 'persist this', or 'save this to knowledge'."
license: MIT
compatibility: perry
metadata:
  perry-category: content
  skill-type: transform
  user-invocable: true
  slash-command: null
  model: default
  proactive: false
---

# Synthesize— Compress & Persist Knowledge

Takes a topic discussed in conversation, distills it into a permanent reference file, and updates all relevant indices. This is the "compress and persist" step that frees context — once synthesized, the main chat can safely forget the details.

## When to Use

- Extended discussion produced insights worth preserving beyond session logs
- A topic thread has matured enough to become permanent reference material
- User says "synthesize this", "write this up", or "persist this"
- Proactively when a conversation has generated enough signal on a topic

## Process

### Step 1: Identify Topic & Scope
1. Confirm the topic name and scope with the user (or infer from context)
2. Determine the target location:
   - Customer-related → `reference/customers/{customer}/`
   - Reusable knowledge → `knowledge/` (flat, check README for thematic grouping)
   - Project-related → `reference/projects/`
   - General → `reference/`
3. Check if a file already exists for this topic (read the relevant `README.md` index)

### Step 2: Gather Sources
Pull from all available sources, in priority order:
1. **Current conversation** — the primary source of new insight
2. **Existing topic threads** — `sessions/{YYYY-MM}/threads/` files on this topic
3. **Existing content files** — any prior work on this topic
4. **Session logs** — mentions in `sessions/{YYYY-MM}/` files

Use the lazy-load protocol: read indices first, then only load specific files that are relevant.

### Step 3: Compress & Write
Write a compressed, permanent reference file:

```markdown
# {Topic Title}

{2-3 sentence summary — what this is and why it matters}

## Context
{Brief background — what prompted this, who's involved}

## Key Points
- {point 1}
- {point 2}
- {point 3}

## Decisions
{Any decisions made, with rationale}
- **Decision:** {what was decided}
- **Rationale:** {why}
- **Alternatives considered:** {what was rejected and why}

## Open Questions
- {unresolved question 1}
- {unresolved question 2}

## References
- {link to session log or thread where this was discussed}
- {link to external resources if any}

---
*Synthesized: {TODAY} | Source: session {date(s)}*
```

Adapt the template to the topic. Skip sections that don't apply. Add sections that do (e.g., Architecture, Recommendations, Risks).

### Step 4: Update Indices
Update the `README.md` in the target folder:
- Add a one-line entry for the new/updated file
- Keep entries alphabetically sorted

If the topic touches `state/current.md` (active work), update references there too.

### Step 5: Clean Up (optional)
If the synthesis replaces or absorbs a topic thread:
- Don't delete the thread — it preserves the reasoning chain
- Add a note at the top of the thread: `> Synthesized to [{target file}]({path})`

### Step 6: Confirm
Report:
- What was written and where
- What indices were updated
- What can now be safely forgotten from active context

## Output Format

```
Synthesized: {topic} → {file path}
Updated: {index path(s)}
Context freed: {brief description of what can be dropped from working memory}
```

## Notes
- Synthesis should be **opinionated** — not just a dump. Highlight what matters, compress what doesn't.
- Target length: 100-300 words for most topics. Only exceed for genuinely complex topics.
- This skill pairs with `#checkpoint` — checkpoint logs what happened, synthesize persists what matters.
- If synthesis reveals gaps in understanding, note them as open questions rather than guessing.

## Smoke Test

**Scenario 1: Synthesize a discussed pattern into knowledge/**
- Trigger: After discussing a cross-workspace security pattern across 10+ exchanges, user says "synthesize this."
- Expected: Creates a file in `knowledge/` (not customer-specific). File has: summary, context, key points, decisions (if any), open questions, references to session log. `knowledge/README.md` updated with one-line entry.
- Verify: File exists in `knowledge/`. README.md has new entry. File has Related section. Output reports "Context freed: {what can be dropped}".

**Scenario 2: Synthesize customer-specific findings**
- Trigger: User says "write up the [customer] nested views findings."
- Expected: Creates or updates file in `reference/customers/{customer}/`. Customer README updated. Content is opinionated (highlights what matters, not just a dump). Length 100-300 words.
- Verify: File in correct customer directory. README updated. Related section links back to session log.

---

*Skill created: 2026-02-19*

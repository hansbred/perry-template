---
name: provoke
description: "Enrich articles with inline provocations that challenge the reader to think deeper. Creates per-article folders with numbered provocation notes linked via Obsidian wikilinks. Use when the user wants to actively engage with content rather than passively consume AI summaries."
license: MIT
compatibility: perry
metadata:
  perry-category: work
  skill-type: transform
  user-invocable: true
  slash-command: null
  model: default
  proactive: false
---

# Provoke

Enriches articles with inline provocations that challenge the reader to connect new information to existing knowledge, spot contradictions, and surface blind spots. The goal is **not** to summarize or explain — it's to make the reader think deeper and interact more appropriately with the content.

This is a tool-for-thought, not a tool-for-doing. See `knowledge/ai-as-tool-for-thought.md` for the research backing.

## When to Use

- User wants to deeply engage with an article, blog post, or technical document
- User says "provoke me on this", "annotate this article", "I want to read this properly"
- Processing content where learning matters more than speed (contrast with inbox processing where routing is the goal)

## Key Principles

1. **Preserve material engagement.** The human reads the article. Provocations augment strategic points, not every point.
2. **Short wikilinks, depth in notes.** The inline provocation is just a title — engaging enough to click, or ignorable. No paragraphs, no summaries inline.
3. **Specific, not generic.** Every provocation must be grounded in a concrete file, decision, thread, or fact from the knowledge graph. "Have you considered the implications?" is banned.
4. **Perspective-driven.** Provocations are shaped by the lens the user sets (knowledge building, customer-specific, presentation prep).

## Process

### Step 0: Accept input

Required:
- **Article source** — URL or file path. If URL, fetch and convert to markdown.
- **Perspective** — the lens for provocations. **Always ask.** Never assume a default. The user decides the angle.

Perspective examples (user-defined, these are just common patterns):
- "From [customer]'s security posture" — loads that customer's context
- "For my [conference] talk" — loads that project's context
- "General knowledge building" — broad cross-reference
- "From the standpoint of a data engineer learning Fabric" — custom angle

**General context is always active.** Whatever specific perspective the user chooses, Perry also cross-references the full knowledge graph (`knowledge/README.md`). A customer-perspective article still surfaces connections from other customers or general patterns. The user's chosen perspective adds focus, it doesn't limit scope.

### Step 1: Set up the article folder

Create the per-article folder in `reference/articles/`:

```
reference/articles/{slug}/
  README.md           # Metadata: perspective, source, date, status
  00 - Article.md     # The source article in markdown
```

**Slug:** lowercase, hyphenated, descriptive. E.g., `fabric-march-2026-announcements`, `arun-hero-blog`.

**README.md format:**
```markdown
# {Article Title}

**Source:** {URL or "provided by user"}
**Date added:** {YYYY-MM-DD}
**Perspective:** {the lens}
**Status:** provoked

## Perspective Context
{1-2 sentences: why this perspective, what goal this reading serves.}

## Provocations
| # | Title |
|---|-------|
| 01 | [[01 - {Title}]] |
| 02 | [[02 - {Title}]] |
| ... | ... |
```

### Step 2: Load context based on perspective

This step determines provocation quality. Load deliberately — don't dump everything.

**Always load (regardless of perspective):**
- `knowledge/README.md` — scan for relevant knowledge notes
- Load the 3-5 most relevant knowledge notes based on article topic
- Recent session logs (last 2-3 days) for what's fresh in the user's mind

**For knowledge building perspective:**
- Scan `reference/customers/README.md` for cross-customer parallels

**For customer-specific perspective:**
- Load that customer's `README.md`
- Load must-read files and the relevant map(s)
- Load active threads from `*-threads.md`
- Scan `knowledge/README.md` for patterns that connect

**For presentation/project perspective:**
- Load the project file from `reference/projects/`
- Load knowledge notes it references
- Focus provocations on narrative gaps and audience questions

### Step 3: Research (optional but encouraged)

If the article discusses features, announcements, or technical claims:
- Use web search or MS Learn to verify claims against current documentation
- Check if anything mentioned has changed since the article was published
- Look for counterarguments or alternative perspectives

This feeds provocations grounded in external evidence rather than the user's own knowledge graph.

### Step 4: Identify provocation points

Read the article carefully. Identify 5-10 points where a provocation adds value. For each point, determine:

1. **Where in the text** — the specific sentence or paragraph
2. **What to provoke** — the challenge, connection, or blind spot
3. **Trail** — which knowledge/reference files ground this provocation

**Where to look for provocations (internal sourcing — not exposed to user):**

Source provocations from three directions to ensure variety:
- **User's history** — session logs, threads, decisions, relationship context. "You discussed exactly this with Robin last week."
- **Knowledge graph** — permanent notes, cross-customer patterns, general principles. "This contradicts the governance boundary pattern."
- **External sources** — research, documentation, known facts. "The docs say this changed in March."

Aim for a mix. Don't let all provocations come from one direction.

**Quality filter — ask for each provocation:**
- Is this grounded in something specific? (If not, drop it)
- Would the wikilink title alone make the reader curious? (If not, rewrite)
- Does this further understanding, or just restate the article? (If restate, drop it)

Aim for 5-10 provocations. Fewer if the article is short. More is noise.

### Step 5: Create provocation notes

For each provocation, create a numbered file in the article folder:

**Filename:** `{NN} - {Readable Title}.md` where NN is the sequence number (01, 02, ...).

Use spaces and a readable title. Obsidian renders wikilinks as-is, so `[[02 - Cold starts just became optional]]` shows as a clickable sentence.

**Format:**
```markdown
# {Short provocative title}

> {Core provocation — 1-2 sentences. A question or challenge, not a statement.}

**Perspective:** {the perspective used}

{2-4 sentences grounding the provocation in existing knowledge. What's the connection, contradiction, or blind spot? Be specific — reference concrete decisions, threads, or patterns.}

## Trail
- [[knowledge-note]] — {why this connects}
- [[customer-reference]] — {where this played out}
```

**Title rules:**
- Provocative, not descriptive. "But does [customer] actually need this?" not "[customer] relevance analysis"
- Short enough to scan in Obsidian's file list
- A question or challenge, not a summary

### Step 6: Insert wikilinks in the article

Edit `00 - Article.md` to insert wikilinks at each provocation point:

```markdown
...the new real-time features [[03 - But does [customer] need this]] enable streaming analytics...
```

**Placement rules:**
- Insert immediately after the relevant sentence or phrase
- Don't break the reading flow — the wikilink should feel like a margin note
- Don't cluster — spread provocations through the article

### Step 7: Update the article README

Fill in the provocations table in the article's `README.md`.

### Step 8: Update parent index

Add the article to `reference/articles/README.md`:

```markdown
| [{slug}]({slug}/) | {perspective} | {date} | {status} |
```

### Step 9: Present summary

Tell the user:
- How many provocations were created
- 2-3 highlights: "The most interesting connections I found were..."
- Where to find the article: `reference/articles/{slug}/00 - Article.md`

Do NOT summarize the article itself. The user will read it.

## Re-Provoking

An article can be provoked again from a different perspective. When this happens:
- Continue numbering from where the first batch left off
- Add a new row to the README for the new perspective
- Insert new wikilinks in the article (existing ones stay)
- Update the README's perspective field to list both perspectives

## Smoke Test

**Scenario 1: Blog post, knowledge building perspective**
- Trigger: User provides a Fabric blog post URL
- Expected: Article parsed to MD, 5-10 provocations created linking to knowledge notes, wikilinks inserted, README with metadata
- Verify: Wikilinks resolve in Obsidian, provocations are specific (not generic), each has a Trail section with real file references

**Scenario 2: FabCon announcements, customer perspective**
- Trigger: User says "provoke me on the FabCon announcements from [customer]'s perspective"
- Expected: Provocations reference customer threads, decisions, and active issues.
- Verify: At least 2 provocations reference specific customer files. Titles are engaging.

**Scenario 3: Re-provoke from different perspective**
- Trigger: User asks to re-provoke an already-annotated article from a different angle
- Expected: New provocations added without disturbing existing ones. Numbering continues.
- Verify: Both perspectives listed in README. No duplicate provocations.

---

*Skill created: 2026-03-26. Designed as conversation material for Advait Sarkar meeting (MS Research Tools for Thought).*

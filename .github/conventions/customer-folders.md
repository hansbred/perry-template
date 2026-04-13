# Customer Folder Convention — Flat, Mapped, Auditable

How customer content is organized in `reference/customers/`. The design prioritizes flat navigation, consistent structure, and periodic auditability over hierarchical organization.

## Core Principles

1. **One flat folder per customer.** No subfolders. All content files at the same level.
2. **Timestamp-prefixed filenames.** Format: `YYYY-MM-DD-descriptive-name.md`. Timestamp = creation date. Files evolve after creation — the timestamp marks when the note was born, not when it's relevant.
3. **README = entry point.** Points to must-reads and maps. First thing Perry loads for any customer.
4. **Maps = navigation layer.** Structure notes that group related files by topic. Replace the role that folders used to play. Files can appear in multiple maps.
5. **Everything mapped.** Every file appears in at least one map. Unmapped files are visible in the README and flagged by the auditor.

## File Types

### Must-Reads (context layer)

Small set of files that orient Perry for *any* conversation about this customer. Loaded whenever the customer is mentioned.

- **`YYYY-MM-DD-context.md`** — Who is the customer, what's the engagement, who's involved (MS and customer side), current phase, key constraints. Lean: ~1-2KB. Updated as the engagement evolves.
- **Other standing documents** — Governance principles, active decisions log, anything that applies regardless of topic.

Budget: context layer should be **under 5KB total** when loaded. If it grows beyond that, split or summarize.

### Maps of Content

Structure notes that group related atomic files into topic clusters. A map contains:
- Brief narrative context (what is this topic, why does it matter)
- Links to all related files with one-line descriptions
- Current status / open questions for the topic

Maps serve as **entry points for specific topics**. When Perry needs to work on "[customer] capacity," it loads the capacity map, which tells it which files are relevant.

Files can appear in multiple maps. That's the point — maps replace rigid folder hierarchies with flexible, overlapping groupings.

### Content Files

Atomic notes about specific things: analysis, research, meeting notes, technical deep-dives. Each file:
- Covers one topic or artifact
- Has a `Related` section linking to other files
- Appears in at least one map

## README Structure

```markdown
# Customer Name

One-line description.

## Must-Reads

| File | Description |
|------|-------------|
| `YYYY-MM-DD-context.md` | Engagement overview, stakeholders, current state |

## Maps

| Map | What it covers |
|-----|----------------|
| `YYYY-MM-DD-map-topic.md` | Brief description of the topic cluster |

## Unmapped

| File | Description |
|------|-------------|
| `YYYY-MM-DD-orphan.md` | Not yet assigned to a map — auditor flags these |
```

The **Unmapped** section solves the "one-off unrelated note" problem: the file is visible and tracked, but explicitly marked as not yet connected. The auditor flags unmapped files; over time they either get mapped or deleted.

## Naming Convention

- **Format:** `YYYY-MM-DD-descriptive-name.md`
- **Timestamp:** Creation date (not last-modified)
- **Descriptive name:** Lowercase, hyphenated, concise. Enough to recognize the content without loading the file.
- **README.md:** No timestamp (special file, always exists)
- **Maps:** `YYYY-MM-DD-map-{topic}.md` — the `map-` prefix identifies structure notes

## Perry Loading Behavior

When a customer topic comes up:

1. Load the customer's `README.md` (always — this is the existing lazy-load protocol)
2. Load all **must-read** files listed in the README (~context layer, <5KB)
3. If the topic matches a map, load that map to discover relevant files
4. Load specific content files as needed

This replaces flat "load the README, then pick files" with a structured two-step: README → must-reads + relevant map → specific files.

## Auditor Checks

Periodic agent validates:
- Every file in the folder appears in the README (must-reads, maps, or unmapped)
- Every file appears in at least one map (or is explicitly in Unmapped)
- Must-read files exist and are under the size budget
- Links between files are not broken
- Maps are up to date (no references to deleted files)

The auditor covers the entire repo, not just customers. Customer folders are one scope.

## Customer Applications

*This section will grow as you onboard customers. The first customer folder you create becomes the proof of concept for this convention.*

## Related

- [`../../knowledge/zettelkasten-knowledge-lifecycle.md`](../../knowledge/zettelkasten-knowledge-lifecycle.md) — knowledge progression model this convention supports
- [`../../knowledge/context-window-as-bottleneck.md`](../../knowledge/context-window-as-bottleneck.md) — why lazy loading and size budgets matter
- [`../../knowledge/habits-over-architecture.md`](../../knowledge/habits-over-architecture.md) — convention + auditor > rigid enforcement

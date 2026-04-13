# Knowledge Note Standards

How to write atomic permanent notes in `knowledge/`. These standards ensure notes are reusable across customer contexts and accumulate value over time.

## Knowledge Types

Knowledge isn't limited to technical patterns. Six types, all equally valid:

| Type | What it captures | Example |
|------|-----------------|---------|
| **Technical pattern** | Reusable solution, architecture insight, platform behavior | Capacity smoothing mechanics, nested views anti-pattern |
| **Behavioral pattern** | How customers/stakeholders react, what signals they give | "When security teams evaluate Fabric, they ask about X before Y" |
| **Question cluster** | Questions that travel together — prep material for similar sessions | Enterprise Copilot evaluation triggers governance + security + DLP + licensing as a bundle |
| **Advisory frame** | Reframes that shift conversations, language that lands, approaches that work | "Lead with why" pattern, escalation angle split |
| **Mental model** | Thinking tools that change how you reason about a class of problems | PaaS/SaaS mismatch, feature composition blindness |
| **Cross-customer echo** | Same concern seen at multiple customers — signals a broader trend | CA + dynamic IP friction ([Customer A] project, then [Customer A] migration, then [Customer B]) |

The test isn't "is this a technical pattern?" — it's **"would knowing this help me prepare for a similar situation?"**

## Active Knowledge Building

Knowledge building is continuous, not reserved for dedicated sessions or explicit `#synthesize` invocations.

### During work

Knowledge building happens at natural transition points — not at explicit invocations. When giving advice, completing research, recognizing a pattern, or switching topics:

1. **Check existing notes first.** Read `knowledge/README.md` — does this connect to something we already have? If yes, update it (add Customer Application, new evidence, cross-reference).
2. **Recognize new knowledge.** If the insight is new and reusable, create a note. Don't wait for `#checkpoint` or `#end`.
3. **Don't ask permission.** Small updates (adding a Customer Application, cross-reference) happen silently or with a brief mention. New notes get a one-liner: "Created [note] — [why]."
4. **Touch target:** 2-3 knowledge interactions per substantive session (create, update, or cross-reference). Not every session generates new notes — but every substantive session should at least CHECK.

`#checkpoint` and `#end` are safety nets that catch missed extractions — not the primary mechanism for knowledge building.

### What counts as a knowledge interaction

- Creating a new knowledge note
- Adding a Customer Application to an existing note (new evidence)
- Adding a cross-reference between two notes that turned out to be related
- Updating a note with new nuance, correction, or expanded insight

### What doesn't count

- Loading a note to answer a question (that's retrieval, not building)
- Copying from MS Learn or docs without synthesis (that's hoarding, not knowledge)

### The "MS Learn" test

Technical reference is worth capturing as knowledge when it's **synthesized with context**: connected to customer applications, combined with other insights, or reframed as an advisory pattern. A note that says "UPDATE...FROM is supported in Fabric DW" is MS Learn. A note that says "Teradata migration teams assume UPDATE...FROM isn't available — surface it early to unblock stored procedure conversion" is knowledge.

## Atomicity Rules

1. **One concept per file.** If a note covers two separable ideas, split it. Test: "Could I link this to two different customer contexts without it feeling forced?" If yes — atomic enough.
2. **Self-contained.** A reader must understand the core idea without loading other files. Related links provide depth, not required context.
3. **Customer Applications section.** Every knowledge note links to where the pattern was applied. This bridges general → specific and keeps abstract knowledge grounded.
4. **Generalizable.** Strip customer names, project specifics, and timeline details from the core insight. Customer context goes in the Customer Applications section, not the body.

## File Structure

```markdown
# {Concept Name}

{Core insight — 2-5 paragraphs. No customer names, no project specifics.}

## Customer Applications

- [{Customer} — {how this pattern applied}]({relative-link})

## Related

- [{related-note.md}]({relative-link}) — {one-line why it's related}
```

## Quality Test

Before saving a knowledge note, ask:
- Would this make sense to someone who doesn't know the customer?
- Does it contain exactly one idea?
- Is the Customer Applications section linking to real files?
- Are Related links bidirectional (the linked file links back)?

## Related

- [`customer-folders.md`](customer-folders.md) — how customer reference files are organized
- [`content-production.md`](content-production.md) — how knowledge notes feed content output

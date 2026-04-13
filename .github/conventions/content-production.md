# Content Production

Knowledge notes are the **source material** for content output (presentations, articles, posts). Building content is a **linking exercise**, not a writing exercise.

## Principles

- **Presentations are structure notes.** The presentation file defines narrative sequence and connective tissue; the actual ideas live as atomic notes in `knowledge/`. Each section links to the knowledge it draws from.
- **Building a presentation** = identify which knowledge notes cover the topic → arrange into a narrative arc → write only the transitions and framing that connect them.
- When producing any content, reference which `knowledge/` files informed it (in a Sources or Related section).
- After shipping, log in `state/log.md` with backlinks to the source knowledge notes.

## The Zettelkasten Loop

```
fleeting (sessions) → reference (customers/projects) → permanent (knowledge) → content (presentations, output)
```

This closes the loop: observations from work become reference material, reference material becomes permanent knowledge, and permanent knowledge feeds content production.

## Reference Implementation

As you build presentations and content, link your structure notes to their source knowledge notes. This closes the Zettelkasten loop.

## Outbox

The `outbox/` folder is for transient drafts and shareable artifacts. Perry produces content here, the user copies it out, and it gets cleaned up at `#end`. Shipped content metadata lives in `state/log.md`.

## Related

- [`knowledge-notes.md`](knowledge-notes.md) — standards for the atomic notes that feed content
- [`customer-folders.md`](customer-folders.md) — where customer-specific reference material lives

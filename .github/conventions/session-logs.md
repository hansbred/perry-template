# Session Log Format

Session logs live in `sessions/{YYYY-MM}/{YYYY-MM-DD}.md`. One file per day, organized by month. Threads go in `sessions/{YYYY-MM}/threads/`.

## Creating a Session Log

Create if missing with `# Session Log: {date}` header. Ensure month folder exists first.

## Entry Types

### Checkpoint (via `#checkpoint`)

```markdown
## Update: {description}
### Topics
- {topic} → see [`knowledge/file.md`](../../knowledge/file.md) or [`reference/customers/x/file.md`](../../reference/customers/x/file.md)
### Decisions
- {decision}
### Open Threads
- {thread}
### Next Actions
- {action}
### Files Changed
- [`{path}`](../../{path}) — {what changed}
```

### Full Session Entry (via `#end`)

```markdown
## Session: {time}
### Topics
- {topic} → see [`knowledge/file.md`](../../knowledge/file.md)
### Decisions
- {decision}
### Open Threads
- {thread}
### Next Actions
- {action}
### Files Changed
- [`{path}`](../../{path}) — {what changed}
```

## Linking Rules

**Every file referenced in a session log must be a relative markdown link.** This connects the chronological record to the knowledge graph. Use `../../` prefix to navigate from `sessions/YYYY-MM/` to repo root.

## Related

- [`knowledge-notes.md`](knowledge-notes.md) — atomic notes referenced from session logs
- [`customer-folders.md`](customer-folders.md) — customer files referenced from session logs
